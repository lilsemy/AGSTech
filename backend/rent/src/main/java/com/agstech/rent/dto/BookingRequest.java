package com.agstech.rent.dto;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

public record BookingRequest(String vin,
                             Long pickupLocationId,
                             Long returnLocationId,
                             OffsetDateTime pickupTime,
                             OffsetDateTime returnTime,
                             BigDecimal expectedPrice) {
}