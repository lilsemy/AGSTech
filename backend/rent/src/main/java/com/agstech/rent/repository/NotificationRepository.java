package com.agstech.rent.repository;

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

    @Modifying
    @Query("update Notification n set n.readAt = :now where n.customerId = :customerId and n.readAt is null")
    int markAllAsRead(@Param("customerId") Long customerId, @Param("now") OffsetDateTime now);
}
