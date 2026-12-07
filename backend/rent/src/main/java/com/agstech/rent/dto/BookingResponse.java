package com.agstech.rent.dto; // NEW

import java.math.BigDecimal; // NEW
import java.time.OffsetDateTime; // NEW

public record BookingResponse(Long bookingId,
                              String vin,
                              Long pickupLocationId,
                              Long returnLocationId,
                              OffsetDateTime pickupTime,
                              OffsetDateTime returnTime,
                              OffsetDateTime bookingDate,
                              String status,
                              BigDecimal dailyPrice,
                              Integer rentalDays,
                              BigDecimal basePrice,
                              BigDecimal discountAmount,
                              BigDecimal totalPrice) {
}