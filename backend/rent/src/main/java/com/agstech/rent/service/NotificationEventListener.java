package com.agstech.rent.service;

import com.agstech.rent.event.BookingCancelledEvent;
import com.agstech.rent.event.BookingCreatedEvent;
import com.agstech.rent.model.NotificationType;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;

/**
 * Turns booking events into notifications.
 * AFTER_COMMIT (the default phase): runs only once the booking is really saved.
 * Every error is caught and logged, so a notification problem never makes a booking request fail.
 */
@Component
public class NotificationEventListener {

    private static final Logger log = LoggerFactory.getLogger(NotificationEventListener.class);

    private final NotificationService notificationService;

    public NotificationEventListener(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    @TransactionalEventListener
    public void onBookingCreated(BookingCreatedEvent event) {
        notifySafely(NotificationType.BOOKING_CONFIRMED, event.bookingId());
    }

    @TransactionalEventListener
    public void onBookingCancelled(BookingCancelledEvent event) {
        NotificationType type = event.cancelledByEmployee()
                ? NotificationType.BOOKING_CANCELLED_BY_EMPLOYEE
                : NotificationType.BOOKING_CANCELLED_BY_CUSTOMER;
        notifySafely(type, event.bookingId());
    }

    private void notifySafely(NotificationType type, Long bookingId) {
        try {
            notificationService.notifyAboutBooking(type, bookingId);
        } catch (Exception e) {
            log.warn("Could not create notification {} for booking {}", type, bookingId, e);
        }
    }
}
