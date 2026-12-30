package com.agstech.rent.event;

/** Published by BookingService after a booking was cancelled. */
public record BookingCancelledEvent(Long bookingId, boolean cancelledByEmployee) {
}
