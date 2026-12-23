package com.agstech.rent.dto;

import java.time.OffsetDateTime;

public record BookingPreviewRequest(String vin,
                                    Long pickupLocationId,
                                    Long returnLocationId,
                                    OffsetDateTime pickupTime,
                                    OffsetDateTime returnTime) {
}

//Was darf das Frontend entscheiden?
// -> Erstmal so!
//Wie lang muss man mindestens buchen?
// -> mind ein Tag!
//Zeitblöcke zum Buchen (ca. 30min?)
// -> Passt
//Edge Cases für Buchungsüberschneidung?
// -> erstmal egal