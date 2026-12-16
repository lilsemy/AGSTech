package com.agstech.rent.model;

import jakarta.persistence.*;
import org.hibernate.annotations.ColumnTransformer;

import java.time.OffsetDateTime;

@Entity
@Table(name = "session")
public class Session {

    public enum AccountType {
        CUSTOMER,
        EMPLOYEE
    }

    @Id
    @Column(name = "token")
    private String token;

    @Enumerated(EnumType.STRING)
    @Column(name = "account_type", nullable = false)
    @ColumnTransformer(write = "CAST(? AS account_type)")
    private AccountType accountType;

    @Column(name = "customerid")
    private Long customerId;

    @Column(name = "employeeid")
    private Long employeeId;

    @Column(name = "createdat", nullable = false)
    private OffsetDateTime createdAt;

    @Column(name = "expiresat", nullable = false)
    private OffsetDateTime expiresAt;

    public boolean isExpired() {
        return expiresAt.isBefore(OffsetDateTime.now());
    }

    public String getToken() {
        return token;
    }

    public AccountType getAccountType() { return accountType; }

    public void setAccountType(AccountType accountType) { this.accountType = accountType; }

    public void setToken(String token) {
        this.token = token;
    }

    public Long getCustomerId() {
        return customerId;
    }

    public void setCustomerId(Long customerId) {
        this.customerId = customerId;
    }

    public Long getEmployeeId() { return employeeId; }

    public void setEmployeeId(Long employeeId) { this.employeeId = employeeId; }

    public OffsetDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(OffsetDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public OffsetDateTime getExpiresAt() {
        return expiresAt;
    }

    public void setExpiresAt(OffsetDateTime expiresAt) {
        this.expiresAt = expiresAt;
    }
}

