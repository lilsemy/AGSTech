package com.agstech.rent.event;

/** Published by BookingService after a booking was created. */
public record BookingCreatedEvent(Long bookingId) {
}
