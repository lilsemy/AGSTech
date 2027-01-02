package com.agstech.rent.repository;

import com.agstech.rent.model.Booking;
import com.agstech.rent.model.Notification;
import com.agstech.rent.model.NotificationType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;

public interface NotificationRepository extends JpaRepository<Notification, Long> {

    List<Notification> findByCustomerIdOrderBySentAtDesc(Long customerId);

    long countByCustomerIdAndReadAtIsNull(Long customerId);

    // Only finds the notification if it belongs to this customer
    Optional<Notification> findByNotificationIdAndCustomerId(Long notificationId, Long customerId);

    // Used to never send the same event twice for one booking
    boolean existsByBookingIdAndEventType(Long bookingId, NotificationType eventType);

    // Reserved bookings with pickup in (from, until] that don't have a notification of this type yet
    @Query("""
            select b from Booking b
            where b.status = 'RESERVED'
              and b.pickupTime > :from
              and b.pickupTime <= :until
              and not exists (select n from Notification n
                              where n.bookingId = b.bookingId and n.eventType = :type)
            """)
    List<Booking> findReservedBookingsWithoutNotification(@Param("type") NotificationType type,
                                                          @Param("from") OffsetDateTime from,
                                                          @Param("until") OffsetDateTime until);

    @Modifying
    @Query("update Notification n set n.readAt = :now where n.customerId = :customerId and n.readAt is null")
    int markAllAsRead(@Param("customerId") Long customerId, @Param("now") OffsetDateTime now);
}
