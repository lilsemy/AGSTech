package com.agstech.rent.model;

import jakarta.persistence.*;
import org.hibernate.annotations.ColumnTransformer;

import java.time.OffsetDateTime;

@Entity
@Table(name = "notification")
public class Notification {

    /** Delivery state (Postgres enum notification_status). In-app notifications are always SENT. */
    public enum Status {
        SENT,
        FAILED
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "notificationid")
    private Long notificationId;

    @Column(name = "customerid")
    private Long customerId;

    @Enumerated(EnumType.STRING)
    @Column(name = "eventtype", nullable = false)
    private NotificationType eventType;

    @Column(name = "title", nullable = false)
    private String title;

    @Column(name = "message", nullable = false)
    private String message;

    @Column(name = "bookingid")
    private Long bookingId;

    @Column(name = "sentat")
    private OffsetDateTime sentAt;

    @Enumerated(EnumType.STRING)
    @Column(name = "status")
    @ColumnTransformer(write = "CAST(? AS notification_status)")
    private Status status;

    /** null = unread */
    @Column(name = "readat")
    private OffsetDateTime readAt;

    public Long getNotificationId() { return notificationId; }

    public Long getCustomerId() { return customerId; }
    public void setCustomerId(Long customerId) { this.customerId = customerId; }

    public NotificationType getEventType() { return eventType; }
    public void setEventType(NotificationType eventType) { this.eventType = eventType; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    public Long getBookingId() { return bookingId; }
    public void setBookingId(Long bookingId) { this.bookingId = bookingId; }

    public OffsetDateTime getSentAt() { return sentAt; }
    public void setSentAt(OffsetDateTime sentAt) { this.sentAt = sentAt; }

    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }

    public OffsetDateTime getReadAt() { return readAt; }
    public void setReadAt(OffsetDateTime readAt) { this.readAt = readAt; }
}
