package com.agstech.rent.model;

/**
 * What a notification is about. Stored as text in notification.eventtype.
 * New types (reminders, overdue, invoice, license) are added here later.
 */
public enum NotificationType {
    BOOKING_CONFIRMED,
    BOOKING_CANCELLED_BY_CUSTOMER,
    BOOKING_CANCELLED_BY_EMPLOYEE,
    PICKUP_REMINDER
}
