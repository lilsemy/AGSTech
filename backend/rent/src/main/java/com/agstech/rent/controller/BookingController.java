package com.agstech.rent.controller;

import com.agstech.rent.dto.BookingPreviewRequest;
import com.agstech.rent.dto.BookingRequest;
import com.agstech.rent.dto.BookingResponse;
import com.agstech.rent.exception.BookingNotFoundException;
import com.agstech.rent.exception.ForbiddenBookingException;
import com.agstech.rent.exception.InvalidBookingStateException;
import com.agstech.rent.model.Booking;
import com.agstech.rent.model.Customer;
import com.agstech.rent.service.BookingService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/bookings")
@CrossOrigin(origins = "*")
public class BookingController {

    private final BookingService bookingService;

    public BookingController(BookingService bookingService) {
        this.bookingService = bookingService;
    }

    @GetMapping
    public ResponseEntity<List<BookingResponse>> getMyBookings(@AuthenticationPrincipal Customer customer) {
        List<BookingResponse> bookings = bookingService.getBookingsForCustomer(customer)
                .stream()
                .map(this::toResponse)
                .toList();
        return ResponseEntity.ok(bookings);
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
            return ResponseEntity.status(HttpStatus.CREATED).body(toResponse(saved));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                    "error", e.getMessage()
            ));
        }
    }

    @PostMapping("/preview")
    public ResponseEntity<?> previewBooking(@AuthenticationPrincipal Customer customer,
                                            @RequestBody BookingPreviewRequest preview){
        try {
            Booking saved = bookingService.preview(customer, preview);
            return ResponseEntity.ok(toResponse(saved));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                    "error", e.getMessage()
            ));
        }
    }

    @PostMapping("/{bookingId}/cancel")
    public ResponseEntity<?> cancelBooking(@AuthenticationPrincipal Customer customer,
                                           @PathVariable Long bookingId) {
        try {
            Booking cancelled = bookingService.cancelBookingAsCustomer(customer, bookingId);
            return ResponseEntity.ok(toResponse(cancelled));
        } catch (BookingNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("error",  e.getMessage()));
        } catch (ForbiddenBookingException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of("error",  e.getMessage()));
        } catch (InvalidBookingStateException | IllegalStateException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("error",  e.getMessage()));
        }
    }

    private BookingResponse toResponse(Booking saved) {
        return new BookingResponse(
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
    }
}
