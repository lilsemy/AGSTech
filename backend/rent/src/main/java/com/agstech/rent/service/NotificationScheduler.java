package com.agstech.rent.service;

import com.agstech.rent.model.Booking;
import com.agstech.rent.model.NotificationType;
import com.agstech.rent.repository.NotificationRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.time.OffsetDateTime;
import java.util.concurrent.TimeUnit;

/**
 * Time-based notifications (reminders). Event-based ones come from NotificationEventListener.
 */
@Component
public class NotificationScheduler {

    private static final Logger log = LoggerFactory.getLogger(NotificationScheduler.class);

    static final Duration PICKUP_REMINDER_BEFORE = Duration.ofHours(24);

    private final NotificationRepository notificationRepository;
    private final NotificationService notificationService;

    public NotificationScheduler(NotificationRepository notificationRepository,
                                 NotificationService notificationService) {
        this.notificationRepository = notificationRepository;
        this.notificationService = notificationService;
    }

    /**
     * Sends a pickup reminder for every reserved booking whose pickup is within the next 24 h.
     * A window instead of an exact time, so a restart or a missed run still sends it.
     * Never twice: the query skips bookings that already have one, and the unique index blocks duplicates.
     * Skipped: bookings made less than 24 h before pickup (they just got their confirmation).
     */
    @Scheduled(fixedRate = 5, timeUnit = TimeUnit.MINUTES)
    public void sendPickupReminders() {
        OffsetDateTime now = OffsetDateTime.now();
        var bookings = notificationRepository.findReservedBookingsWithoutNotification(
                NotificationType.PICKUP_REMINDER, now, now.plus(PICKUP_REMINDER_BEFORE));

        for (Booking booking : bookings) {
            if (bookedShortlyBeforePickup(booking)) {
                continue;
            }
            try {
                notificationService.notifyAboutBooking(NotificationType.PICKUP_REMINDER, booking.getBookingId());
            } catch (Exception e) {
                // one broken booking must not stop the reminders for the others
                log.warn("Could not create pickup reminder for booking {}", booking.getBookingId(), e);
            }
        }
    }

    /** true if the booking was made less than 24 h before its pickup. Unknown booking date counts as "made early". */
    static boolean bookedShortlyBeforePickup(Booking booking) {
        if (booking.getBookingDate() == null) {
            return false;
        }
        return booking.getBookingDate().isAfter(booking.getPickupTime().minus(PICKUP_REMINDER_BEFORE));
    }
}
