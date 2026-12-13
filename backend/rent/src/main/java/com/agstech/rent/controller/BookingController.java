package com.agstech.rent.controller;

import com.agstech.rent.dto.BookingRequest;
import com.agstech.rent.dto.BookingResponse;
import com.agstech.rent.model.Booking;
import com.agstech.rent.model.Customer;
import com.agstech.rent.service.BookingService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/bookings")
@CrossOrigin(origins = "*")
public class BookingController {

    private final BookingService bookingService;

    public BookingController(BookingService bookingService) {
        this.bookingService = bookingService;
    }

    /**
     * Takes a BookingRequest from Frontend and creates BookingRequest Object and reads Customer from Spring Security Context
     * @param customer
     * @param request
     * @return BookingResponse response
     */
    @PostMapping
    public ResponseEntity<?> createBooking(@AuthenticationPrincipal Customer customer,
                                           @RequestBody BookingRequest request) {
        try {
            Booking saved = bookingService.bookCar(customer, request);

            BookingResponse response = new BookingResponse(
                    saved.getBookingId(),
                    saved.getVin(),
                    saved.getPickupLocationId(),
                    saved.getReturnLocationId(),
                    saved.getPickupTime(),
                    saved.getReturnTime(),
                    saved.getBookingDate(),
                    saved.getStatus(),
                    saved.getDailyPrice(),
                    saved.getRentalDays(),
                    saved.getBasePrice(),
                    saved.getDiscountAmount(),
                    saved.getTotalPrice()
            );

            return ResponseEntity.status(HttpStatus.CREATED).body(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                    "error", e.getMessage()
            ));
        }
    }
}
