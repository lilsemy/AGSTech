package com.agstech.rent.service;

import com.agstech.rent.model.Booking;
import com.agstech.rent.model.Notification;
import com.agstech.rent.model.NotificationType;
import com.agstech.rent.repository.BookingRepository;
import com.agstech.rent.repository.NotificationRepository;
import com.agstech.rent.repository.VehicleRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;

/**
 * The single entry point for creating notifications, and the only place where their texts are written.
 */
@Service
public class NotificationService {

    private static final ZoneId DISPLAY_ZONE = ZoneId.of("Europe/Berlin");
    private static final DateTimeFormatter DATE_TIME = DateTimeFormatter.ofPattern("dd.MM.yyyy 'um' HH:mm 'Uhr'");

    private final NotificationRepository notificationRepository;
    private final BookingRepository bookingRepository;
    private final VehicleRepository vehicleRepository;

    public NotificationService(NotificationRepository notificationRepository,
                               BookingRepository bookingRepository,
                               VehicleRepository vehicleRepository) {
        this.notificationRepository = notificationRepository;
        this.bookingRepository = bookingRepository;
        this.vehicleRepository = vehicleRepository;
    }

    /**
     * Notifies the customer of a booking about an event. Does nothing if this event was already sent for the booking.
     * Runs in its own transaction, so it can never roll back the booking itself.
     */
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void notifyAboutBooking(NotificationType type, Long bookingId) {
        if (notificationRepository.existsByBookingIdAndEventType(bookingId, type)) {
            return;
        }
        Booking booking = bookingRepository.findByBookingId(bookingId)
                .orElseThrow(() -> new IllegalArgumentException("Buchung " + bookingId + " nicht gefunden."));

        Notification notification = new Notification();
        notification.setCustomerId(booking.getCustomerId());
        notification.setBookingId(bookingId);
        notification.setEventType(type);
        notification.setTitle(titleFor(type));
        notification.setMessage(messageFor(type, booking));
        notification.setSentAt(OffsetDateTime.now());
        notification.setStatus(Notification.Status.SENT);
        notificationRepository.save(notification);
    }

    // ---------- Texts: all wording lives here ----------

    private String titleFor(NotificationType type) {
        return switch (type) {
            case BOOKING_CONFIRMED -> "Buchung bestätigt";
            case BOOKING_CANCELLED_BY_CUSTOMER -> "Buchung storniert";
            case BOOKING_CANCELLED_BY_EMPLOYEE -> "Buchung von uns storniert";
            case PICKUP_REMINDER -> "Erinnerung an deine Abholung";
        };
    }

    private String messageFor(NotificationType type, Booking booking) {
        String vehicle = vehicleName(booking.getVin());
        String pickup = format(booking.getPickupTime());
        return switch (type) {
            case BOOKING_CONFIRMED ->
                    "Deine Buchung #" + booking.getBookingId() + " für " + vehicle + " ist bestätigt. Abholung am " + pickup + ".";
            case BOOKING_CANCELLED_BY_CUSTOMER ->
                    "Du hast deine Buchung #" + booking.getBookingId() + " für " + vehicle + " (Abholung am " + pickup + ") storniert.";
            case BOOKING_CANCELLED_BY_EMPLOYEE ->
                    "Deine Buchung #" + booking.getBookingId() + " für " + vehicle + " (Abholung am " + pickup + ") wurde von unserem Team storniert. Bei Fragen melde dich gerne bei uns.";
            case PICKUP_REMINDER ->
                    "Deine Buchung #" + booking.getBookingId() + " für " + vehicle + " beginnt bald: Abholung am " + pickup + ". Bitte denk an deinen Führerschein.";
        };
    }

    private String vehicleName(String vin) {
        return vehicleRepository.findById(vin)
                .map(v -> v.getBrand() + " " + v.getModel())
                .orElse("dein Fahrzeug");
    }

    private String format(OffsetDateTime time) {
        return time == null ? "-" : time.atZoneSameInstant(DISPLAY_ZONE).format(DATE_TIME);
    }

    // ---------- Reading (always scoped to one customer) ----------

    @Transactional(readOnly = true)
    public List<Notification> getNotifications(Long customerId) {
        return notificationRepository.findByCustomerIdOrderBySentAtDesc(customerId);
    }

    @Transactional(readOnly = true)
    public long countUnread(Long customerId) {
        return notificationRepository.countByCustomerIdAndReadAtIsNull(customerId);
    }

    /** Empty if the notification does not exist or belongs to someone else. */
    @Transactional
    public Optional<Notification> markAsRead(Long customerId, Long notificationId) {
        return notificationRepository.findByNotificationIdAndCustomerId(notificationId, customerId)
                .map(n -> {
                    if (n.getReadAt() == null) {
                        n.setReadAt(OffsetDateTime.now());
                    }
                    return n;
                });
    }

    @Transactional
    public int markAllAsRead(Long customerId) {
        return notificationRepository.markAllAsRead(customerId, OffsetDateTime.now());
    }
}
