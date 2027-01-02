package com.agstech.rent.service;

import com.agstech.rent.dto.BookingPreviewRequest;
import com.agstech.rent.dto.BookingRequest;
import com.agstech.rent.event.BookingCancelledEvent;
import com.agstech.rent.event.BookingCreatedEvent;
import com.agstech.rent.exception.BookingNotFoundException;
import com.agstech.rent.exception.ForbiddenBookingException;
import com.agstech.rent.exception.InvalidBookingStateException;
import com.agstech.rent.model.Booking;
import com.agstech.rent.model.Customer;
import com.agstech.rent.model.Vehicle;
import com.agstech.rent.repository.BookingRepository;
import com.agstech.rent.repository.VehicleRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.concurrent.TimeUnit;

@Service
public class BookingService {
    private final BookingRepository bookingRepository;
    private final VehicleRepository vehicleRepository;
    private final ApplicationEventPublisher eventPublisher;

    public BookingService(BookingRepository bookingRepository, VehicleRepository vehicleRepository,
                          ApplicationEventPublisher eventPublisher) {
        this.bookingRepository = bookingRepository;
        this.vehicleRepository = vehicleRepository;
        this.eventPublisher = eventPublisher;
    }

    @Transactional
    public Booking bookCar(Customer customer, BookingRequest bookingRequest) {
        Booking newBooking = buildBooking(customer, bookingRequest.vin(), bookingRequest.pickupLocationId(), bookingRequest.returnLocationId(), bookingRequest.pickupTime(), bookingRequest.returnTime());
        if (bookingRequest.expectedPrice() != null
                && newBooking.getTotalPrice().compareTo(bookingRequest.expectedPrice()) != 0) {
            throw new InvalidBookingStateException("Der Preis für die Buchung hat sich geändert. Bitte erneut buchen");
        }
        Booking saved = bookingRepository.save(newBooking);
        eventPublisher.publishEvent(new BookingCreatedEvent(saved.getBookingId()));
        return saved;
    }

    public Booking preview(Customer customer, BookingPreviewRequest bookingRequest) {
        Booking newBooking = buildBooking(customer, bookingRequest.vin(), bookingRequest.pickupLocationId(), bookingRequest.returnLocationId(), bookingRequest.pickupTime(), bookingRequest.returnTime());
        return newBooking;
    }

    public Booking buildBooking(Customer customer,
                             String vin,
                             Long pickupLocationId,
                             Long returnLocationId,
                             OffsetDateTime pickupTime,
                             OffsetDateTime returnTime){

        //Prüfen, ob VIN in Request vorhanden
        if (vin == null || vin.isBlank()) {
            throw new RuntimeException("VIN darf nicht leer sein.");
        }
        //Prüfen, ob Abhol- und Rückgabezeit angegeben
        if (pickupTime == null || returnTime == null) {
            throw new RuntimeException("Abhol- und Rückgabezeit müssen angegeben werden.");
        }
        //Checken, ob Buchung in einem 30Minuten Takt liegt
        if (!isValidThirtyMinuteStep(pickupTime)
                || !isValidThirtyMinuteStep(returnTime)) {
            throw new RuntimeException("Abhol- und Rückgabezeit müssen im 30-Minuten Takt sein");
        }
        //Prüfen, ob Rückgabezeit mindestens einen Tag nach der Abholzeit ist -> kürzere Mietzeiten nicht erlaubt!
        if (returnTime.isBefore(pickupTime.plusDays(1))) {
            throw new RuntimeException("Die Rückgabezeit muss mindestens einen Tag nach der Abholzeit liegen.");
        }
        //Booking darf nicht in der Vergangenheit starten -> 5Minuten Puffer für etwaige Latenzprobleme
        if (pickupTime.isBefore(OffsetDateTime.now().minusMinutes(5))) {
            throw new RuntimeException("Die Abholzeit darf nicht in der Vergangenheit liegen.");
        }

        //Vehicle holen
        Vehicle vehicle = vehicleRepository.findById(vin)
                .orElseThrow(() -> new RuntimeException("Fahrzeug wurde nicht gefunden."));

        //Checken, ob Fahrzeug wegen Wartung oder Sperrung nicht buchbar ist
        if ("MAINTENANCE".equals(vehicle.getStatus()) || "BLOCKED".equals(vehicle.getStatus())) {
            throw new RuntimeException("Das Fahrzeug steht aktuell nicht zur Verfügung.");
        }

        //Checken, ob eine Buchung existiert, die während des neuen Buchungszeitraumes ist
        boolean alreadyBooked = bookingRepository.existsOverlappingBooking(
                vehicle.getVin(),
                pickupTime,
                returnTime
        );
        if (alreadyBooked) {
            throw new RuntimeException("Das Fahrzeug ist in diesem Zeitraum bereits gebucht.");
        }

        long totalMinutes = Duration.between(pickupTime, returnTime).toMinutes();
        //RentalDays als Integer für die DB -> ungenau
        int rentalDays = (int) Math.ceil(totalMinutes / 1440.0);
        //ExactDays als BigDecimal, damit wir auch mit Nachkommastellen rechnen können und so einen exakten Preis bekommen für z.B. 1,42Tage
        BigDecimal exactDays = BigDecimal.valueOf(totalMinutes)
                .divide(BigDecimal.valueOf(1440), 2, RoundingMode.DOWN);

        BigDecimal dailyPrice = vehicle.getDailyPrice();
        //Runden des Base Prices ab .5 nach oben und sonst nach unten
        BigDecimal basePrice = dailyPrice.multiply(exactDays).setScale(2, RoundingMode.HALF_UP);
        //Discount erstmal generisch auf 0 setzen
        BigDecimal discountAmount = BigDecimal.ZERO;
        BigDecimal totalPrice = basePrice.subtract(discountAmount);

        Booking newBooking = new Booking();
        newBooking.setCustomerId(customer.getCustomerId());
        newBooking.setVin(vehicle.getVin());
        newBooking.setPickupLocationId(
                pickupLocationId != null ? pickupLocationId : vehicle.getLocationId()
        );
        newBooking.setReturnLocationId(
                returnLocationId != null ? returnLocationId : vehicle.getLocationId()
        );
        newBooking.setPickupTime(pickupTime);
        newBooking.setReturnTime(returnTime);
        newBooking.setDailyPrice(dailyPrice);
        newBooking.setRentalDays(rentalDays);
        newBooking.setBasePrice(basePrice);
        newBooking.setDiscountAmount(discountAmount);
        newBooking.setTotalPrice(totalPrice);

        return newBooking;
    }

    /**
     * Automatic Method to set Booking and Vehicle Status accordingly, if a Booking started -> Runs every Minute
     * !!For now, all Bookings are marked "COMPLETED" automatically after returnDate -> has to be updated, as soon as we have an Employee Overlay!!
     */
    @Scheduled(fixedRate = 1, timeUnit = TimeUnit.MINUTES)
    @Transactional
    public void updateBookingAndVehicleStatuses() {
        OffsetDateTime now = OffsetDateTime.now();

        //Fürs erste alle Buchungen, die in der Vergangenheit liegen abschließen --> UNBEDINGT ANPASSEN, sobald Overlay für Employee da ist (verspätete Abgabe etc. werden hier ignoriert)
        List<Booking> endingBookings = bookingRepository.findBookingsToComplete(now);
        for (Booking booking : endingBookings) {
            booking.setStatus("COMPLETED");
            bookingRepository.save(booking);

            vehicleRepository.findById(booking.getVin()).ifPresent(vehicle -> {
                if ("RENTED".equals(vehicle.getStatus())) {
                    vehicle.setStatus("AVAILABLE");
                    vehicleRepository.save(vehicle);
                }
            });
        }

        //Schon gestartete Buchungen auf ACTIVE schalten und Car auf RENTED
        List<Booking> startingBookings = bookingRepository.findBookingsToActivate(now);
        for (Booking booking : startingBookings) {
            booking.setStatus("ACTIVE");
            bookingRepository.save(booking);

            vehicleRepository.findById(booking.getVin()).ifPresent(vehicle -> {
                if ("AVAILABLE".equals(vehicle.getStatus())) {
                    vehicle.setStatus("RENTED");
                    vehicleRepository.save(vehicle);
                }
            });
        }
    }

    /**
     * Checks if Pickup and Return Time are both in a 30minute Interval
     * @param time
     * @return true or false
     */
    private boolean isValidThirtyMinuteStep(OffsetDateTime time) {
        return time.getMinute() % 30 == 0
                && time.getSecond() == 0
                && time.getNano() == 0;
    }


    @Transactional
    public Booking cancelBookingAsCustomer(Customer customer, Long bookingId) {
        if (customer == null) {
            throw new IllegalStateException("Nicht authentifiziert.");
        }

        Booking booking = findBookingOrThrow(bookingId);

        if (booking.getCustomerId() == null || !booking.getCustomerId().equals(customer.getCustomerId())) {
            throw new ForbiddenBookingException("Du kannst nur deine eigenen Buchungen stornieren.");
        }

        // can only cancel 24 hours before pickup time --> wollen wir diese policy?
        OffsetDateTime pickupTime = booking.getPickupTime();

        if (booking.getPickupTime() != null) {
            OffsetDateTime cutoff = pickupTime.minusHours(24);
            if (!OffsetDateTime.now().isBefore(cutoff)) {
                throw new InvalidBookingStateException("Eine Stornierung ist nur bis spätestens 24 Stunden vor der Abholzeit möglich.");
            }
        }

        return applyCancellation(booking, false);
    }

    @Transactional
    public Booking cancelBookingAsEmployee(Long bookingId) {
        Booking booking = findBookingOrThrow(bookingId);
        return applyCancellation(booking, true);
    }

    private Booking findBookingOrThrow(Long bookingId) {
        return bookingRepository.findByBookingId(bookingId)
                .orElseThrow(() -> new BookingNotFoundException("Buchung wurde nicht gefunden."));
    }
    private Booking applyCancellation(Booking booking, boolean allowActive) {
        String currentStatus = booking.getStatus();
        boolean isAllowedStatus = "RESERVED".equals(currentStatus) || (allowActive && "ACTIVE".equals(currentStatus));

        if ("CANCELLED".equals(currentStatus)) {
            throw new InvalidBookingStateException("Die Buchung ist bereits storniert.");
        }

        if (!isAllowedStatus) {
            throw new InvalidBookingStateException("Buchung kann im Status " + currentStatus +  " nicht storniert werden.");
        }

        if ("ACTIVE".equals(currentStatus)) {
            vehicleRepository.findById(booking.getVin()).ifPresent(vehicle -> {
                if ("RENTED".equals(vehicle.getStatus())) {
                    vehicle.setStatus("AVAILABLE");
                    vehicleRepository.save(vehicle);
                }
            });
        }

        booking.setStatus("CANCELLED");
        Booking cancelled = bookingRepository.save(booking);
        // allowActive is true only for the employee path, so it doubles as "cancelled by employee"
        eventPublisher.publishEvent(new BookingCancelledEvent(cancelled.getBookingId(), allowActive));
        return cancelled;
    }

    public List<Booking> getBookingsForCustomer(Customer customer) {
        return bookingRepository.findByCustomerIdOrderByBookingDateDesc(customer.getCustomerId());
    }
}