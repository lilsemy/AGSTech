package com.agstech.rent.dto;

import com.agstech.rent.model.Notification;

import java.time.OffsetDateTime;

public record NotificationResponse(
        Long notificationId,
        String eventType,
        String title,
        String message,
        Long bookingId,
        OffsetDateTime sentAt,
        OffsetDateTime readAt
) {
    public static NotificationResponse from(Notification n) {
        return new NotificationResponse(
                n.getNotificationId(),
                n.getEventType().name(),
                n.getTitle(),
                n.getMessage(),
                n.getBookingId(),
                n.getSentAt(),
                n.getReadAt()
        );
    }
}
