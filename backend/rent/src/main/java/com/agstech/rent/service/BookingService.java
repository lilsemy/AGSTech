package com.agstech.rent.service;

import com.agstech.rent.dto.BookingRequest;
import com.agstech.rent.model.Booking;
import com.agstech.rent.model.Customer;
import com.agstech.rent.model.Vehicle;
import com.agstech.rent.repository.BookingRepository;
import com.agstech.rent.repository.VehicleRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Duration;
import java.time.OffsetDateTime;

@Service
public class BookingService {
    private final BookingRepository bookingRepository;
    private final VehicleRepository vehicleRepository;

    public BookingService(BookingRepository bookingRepository, VehicleRepository vehicleRepository) {
        this.bookingRepository = bookingRepository;
        this.vehicleRepository = vehicleRepository;
    }

    @Transactional
    public Booking bookCar(Customer customer, BookingRequest bookingRequest) {
        //Prüfen, ob VIN in Request vorhanden
        if (bookingRequest.vin() == null || bookingRequest.vin().isBlank()) {
            throw new RuntimeException("VIN darf nicht leer sein.");
        }
        //Prüfen, ob Abhol- und Rückgabezeit angegeben
        if (bookingRequest.pickupTime() == null || bookingRequest.returnTime() == null) {
            throw new RuntimeException("Abhol- und Rückgabezeit müssen angegeben werden.");
        }

        //Checken, ob Buchung in einem 30Minuten Takt liegt?
        if (!isValidThirtyMinuteStep(bookingRequest.pickupTime())
                || !isValidThirtyMinuteStep(bookingRequest.returnTime())) {
            throw new RuntimeException("Abhol- und Rückgabezeit müssen im 30-Minuten Takt sein");
        }
        //Prüfen, ob Rückgabezeit nach der Abholzeit ist -> eventuell verfeinern und mindest Miete von einem Tag definieren?
        if (!bookingRequest.pickupTime().isBefore(bookingRequest.returnTime())) {
            throw new RuntimeException("Die Rückgabezeit muss nach der Abholzeit liegen.");
        }
        //5Minuten Puffer für etwaige Latenzprobleme
        if (bookingRequest.pickupTime().isBefore(OffsetDateTime.now().minusMinutes(5))) {
            throw new RuntimeException("Die Abholzeit darf nicht in der Vergangenheit liegen.");
        }

        Vehicle vehicle = vehicleRepository.findById(bookingRequest.vin())
                .orElseThrow(() -> new RuntimeException("Fahrzeug wurde nicht gefunden."));

        //Checken, ob eine Buchung existiert, die während des neuen Buchungszeitraumes ist
        boolean alreadyBooked = bookingRepository.existsOverlappingBooking(
                vehicle.getVin(),
                bookingRequest.pickupTime(),
                bookingRequest.returnTime()
        );
        if (alreadyBooked) {
            throw new RuntimeException("Das Fahrzeug ist in diesem Zeitraum bereits gebucht.");
        }

        long totalMinutes = Duration.between(bookingRequest.pickupTime(), bookingRequest.returnTime()).toMinutes();
        long halfHours = totalMinutes / 30;
        int rentalDays = (int) Math.max(1, Math.ceil(halfHours / 48.0));

        BigDecimal dailyPrice = vehicle.getDailyPrice();
        BigDecimal basePrice = dailyPrice.multiply(BigDecimal.valueOf(rentalDays));
        BigDecimal discountAmount = BigDecimal.ZERO;
        BigDecimal totalPrice = basePrice.subtract(discountAmount);

        Booking newBooking = new Booking();
        newBooking.setCustomerId(customer.getCustomerId());
        newBooking.setVin(vehicle.getVin());
        newBooking.setPickupLocationId(
                bookingRequest.pickupLocationId() != null ? bookingRequest.pickupLocationId() : vehicle.getLocationId()
        );
        newBooking.setReturnLocationId(
                bookingRequest.returnLocationId() != null ? bookingRequest.returnLocationId() : vehicle.getLocationId()
        );
        newBooking.setPickupTime(bookingRequest.pickupTime());
        newBooking.setReturnTime(bookingRequest.returnTime());
        newBooking.setDailyPrice(dailyPrice);
        newBooking.setRentalDays(rentalDays);
        newBooking.setBasePrice(basePrice);
        newBooking.setDiscountAmount(discountAmount);
        newBooking.setTotalPrice(totalPrice);

        return bookingRepository.save(newBooking);
    }

    private boolean isValidThirtyMinuteStep(OffsetDateTime time) {
        return time.getMinute() % 30 == 0
                && time.getSecond() == 0
                && time.getNano() == 0;
    }

}