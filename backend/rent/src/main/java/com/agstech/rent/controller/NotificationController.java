package com.agstech.rent.controller;

import com.agstech.rent.dto.NotificationResponse;
import com.agstech.rent.model.Customer;
import com.agstech.rent.service.NotificationService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * Notifications of the logged-in customer. The customer always comes from the token, never from the request.
 * Employees have no notifications yet and get 403.
 */
@RestController
@RequestMapping("/api/notifications")
public class NotificationController {

    private final NotificationService notificationService;

    public NotificationController(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    @GetMapping
    public ResponseEntity<?> getMyNotifications(@AuthenticationPrincipal Customer customer) {
        if (customer == null) return forbidden();
        return ResponseEntity.ok(notificationService.getNotifications(customer.getCustomerId()).stream()
                .map(NotificationResponse::from)
                .toList());
    }

    @GetMapping("/unread-count")
    public ResponseEntity<?> getUnreadCount(@AuthenticationPrincipal Customer customer) {
        if (customer == null) return forbidden();
        return ResponseEntity.ok(Map.of("count", notificationService.countUnread(customer.getCustomerId())));
    }

    @PostMapping("/{notificationId}/read")
    public ResponseEntity<?> markAsRead(@AuthenticationPrincipal Customer customer,
                                        @PathVariable Long notificationId) {
        if (customer == null) return forbidden();
        return notificationService.markAsRead(customer.getCustomerId(), notificationId)
                .<ResponseEntity<?>>map(n -> ResponseEntity.ok(NotificationResponse.from(n)))
                .orElseGet(() -> ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("error", "Benachrichtigung wurde nicht gefunden.")));
    }

    @PostMapping("/read-all")
    public ResponseEntity<?> markAllAsRead(@AuthenticationPrincipal Customer customer) {
        if (customer == null) return forbidden();
        return ResponseEntity.ok(Map.of("updated", notificationService.markAllAsRead(customer.getCustomerId())));
    }

    // @AuthenticationPrincipal Customer is null when the logged-in person is an employee
    private ResponseEntity<?> forbidden() {
        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                .body(Map.of("error", "Nur Kunden haben Benachrichtigungen."));
    }
}
