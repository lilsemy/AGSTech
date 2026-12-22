package com.agstech.rent.exception;

public class ForbiddenBookingException extends RuntimeException {
    public ForbiddenBookingException(String message) {
        super(message);
    }
}

// map to 403 Forbidden