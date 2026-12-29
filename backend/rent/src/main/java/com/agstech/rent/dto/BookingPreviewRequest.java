package com.agstech.rent.dto;

import java.time.OffsetDateTime;

public record BookingPreviewRequest(String vin,
                                    Long pickupLocationId,
                                    Long returnLocationId,
                                    OffsetDateTime pickupTime,
                                    OffsetDateTime returnTime) {
}