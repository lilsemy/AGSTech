package com.agstech.rent.dto;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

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