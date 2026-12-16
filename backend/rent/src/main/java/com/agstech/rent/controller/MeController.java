package com.agstech.rent.controller;

import com.agstech.rent.dto.MeResponse;
import com.agstech.rent.model.Customer;
import com.agstech.rent.model.Employee;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("api/me")
public class MeController {

    @GetMapping
    public MeResponse getMe(@AuthenticationPrincipal Object loggedInPerson) {
        if (loggedInPerson instanceof Customer customer) {
            return MeResponse.fromCustomer(customer);
        }
        if (loggedInPerson instanceof Employee employee) {
            return MeResponse.fromEmployee(employee);
        }
        throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Nicht authentifiziert");
    }
}
