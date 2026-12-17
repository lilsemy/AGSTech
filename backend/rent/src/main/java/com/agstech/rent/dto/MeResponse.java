package com.agstech.rent.dto;

import com.agstech.rent.model.Customer;
import com.agstech.rent.model.Employee;
import com.agstech.rent.model.Session;

import java.time.LocalDate;

public record MeResponse(
         String accountType,
         Long id,
         String email,
         String firstName,
         String lastName,
         String phoneNumber,
         LocalDate dateOfBirth,
         String licenseClass,
         LocalDate licenseExpiryDate
) {
    public static MeResponse fromCustomer(Customer customer) {
        return new MeResponse(
                Session.AccountType.CUSTOMER.toString(),
                customer.getCustomerId(),
                customer.getEmail(),
                customer.getFirstName(),
                customer.getLastName(),
                customer.getPhoneNumber(),
                customer.getDateOfBirth(),
                customer.getLicenseClass(),
                customer.getLicenseExpiryDate()
        );
    }

    public static MeResponse fromEmployee(Employee employee) {
        return new MeResponse(
                Session.AccountType.EMPLOYEE.toString(),
                employee.getEmployeeId(),
                employee.getEmail(),
                employee.getFirstName(),
                employee.getLastName(),
                null,
                null,
                null,
                null
        );
    }
}
