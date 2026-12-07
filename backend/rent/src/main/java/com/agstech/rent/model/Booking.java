package com.agstech.rent.model;

import jakarta.persistence.*;
import org.hibernate.annotations.ColumnTransformer;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

/**
 * Model Class for a Booking
 */

@Entity
@Table(name = "booking")
public class Booking {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "bookingid")
    private Long bookingId;

    @Column(name = "customerid")
    private Long customerId;

    @Column(name = "vin", length = 17)
    private String vin;

    @Column(name = "pickuplocationid")
    private Long pickupLocationId;

    @Column(name = "returnlocationid")
    private Long returnLocationId;

    @Column(name = "pickuptime", nullable = false)
    private OffsetDateTime pickupTime;

    @Column(name = "actualpickuptime")
    private OffsetDateTime actualPickupTime;

    @Column(name = "returntime", nullable = false)
    private OffsetDateTime returnTime;

    @Column(name = "actualreturntime")
    private OffsetDateTime actualReturnTime;

    @Column(name = "bookingdate")
    private OffsetDateTime bookingDate;

    @Column(name = "status")
    @ColumnTransformer(write = "CAST(? AS booking_status)")
    private String status = "RESERVED";

    @Column(name = "dailyprice", nullable = false, precision = 10, scale = 2)
    private BigDecimal dailyPrice;

    @Column(name = "rentaldays", nullable = false)
    private Integer rentalDays;

    @Column(name = "baseprice", nullable = false, precision = 10, scale = 2)
    private BigDecimal basePrice;

    @Column(name = "discountamount", precision = 10, scale = 2)
    private BigDecimal discountAmount = BigDecimal.ZERO;

    @Column(name = "totalprice", nullable = false, precision = 10, scale = 2)
    private BigDecimal totalPrice;

    @Column(name = "pickupfuellevel")
    private Integer pickupFuelLevel;

    @Column(name = "returnfuellevel")
    private Integer returnFuelLevel;

    @Column(name = "depositamount", precision = 10, scale = 2)
    private BigDecimal depositAmount;

    @PrePersist
    protected void onCreate() {
        if (this.bookingDate == null) {
            this.bookingDate = OffsetDateTime.now();
        }
        if (this.status == null) {
            this.status = "RESERVED";
        }
        if (this.discountAmount == null) {
            this.discountAmount = BigDecimal.ZERO;
        }
    }

    public Long getBookingId() {
        return bookingId;
    }

    public void setBookingId(Long bookingId) {
        this.bookingId = bookingId;
    }

    public Long getCustomerId() {
        return customerId;
    }

    public void setCustomerId(Long customerId) {
        this.customerId = customerId;
    }

    public String getVin() {
        return vin;
    }

    public void setVin(String vin) {
        this.vin = vin;
    }

    public Long getPickupLocationId() {
        return pickupLocationId;
    }

    public void setPickupLocationId(Long pickupLocationId) {
        this.pickupLocationId = pickupLocationId;
    }

    public Long getReturnLocationId() {
        return returnLocationId;
    }

    public void setReturnLocationId(Long returnLocationId) {
        this.returnLocationId = returnLocationId;
    }

    public OffsetDateTime getPickupTime() {
        return pickupTime;
    }

    public void setPickupTime(OffsetDateTime pickupTime) {
        this.pickupTime = pickupTime;
    }

    public OffsetDateTime getActualPickupTime() {
        return actualPickupTime;
    }

    public void setActualPickupTime(OffsetDateTime actualPickupTime) {
        this.actualPickupTime = actualPickupTime;
    }

    public OffsetDateTime getReturnTime() {
        return returnTime;
    }

    public void setReturnTime(OffsetDateTime returnTime) {
        this.returnTime = returnTime;
    }

    public OffsetDateTime getActualReturnTime() {
        return actualReturnTime;
    }

    public void setActualReturnTime(OffsetDateTime actualReturnTime) {
        this.actualReturnTime = actualReturnTime;
    }

    public OffsetDateTime getBookingDate() {
        return bookingDate;
    }

    public void setBookingDate(OffsetDateTime bookingDate) {
        this.bookingDate = bookingDate;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public BigDecimal getDailyPrice() {
        return dailyPrice;
    }

    public void setDailyPrice(BigDecimal dailyPrice) {
        this.dailyPrice = dailyPrice;
    }

    public Integer getRentalDays() {
        return rentalDays;
    }

    public void setRentalDays(Integer rentalDays) {
        this.rentalDays = rentalDays;
    }

    public BigDecimal getBasePrice() {
        return basePrice;
    }

    public void setBasePrice(BigDecimal basePrice) {
        this.basePrice = basePrice;
    }

    public BigDecimal getDiscountAmount() {
        return discountAmount;
    }

    public void setDiscountAmount(BigDecimal discountAmount) {
        this.discountAmount = discountAmount;
    }

    public BigDecimal getTotalPrice() {
        return totalPrice;
    }

    public void setTotalPrice(BigDecimal totalPrice) {
        this.totalPrice = totalPrice;
    }

    public Integer getPickupFuelLevel() {
        return pickupFuelLevel;
    }

    public void setPickupFuelLevel(Integer pickupFuelLevel) {
        this.pickupFuelLevel = pickupFuelLevel;
    }

    public Integer getReturnFuelLevel() {
        return returnFuelLevel;
    }

    public void setReturnFuelLevel(Integer returnFuelLevel) {
        this.returnFuelLevel = returnFuelLevel;
    }

    public BigDecimal getDepositAmount() {
        return depositAmount;
    }

    public void setDepositAmount(BigDecimal depositAmount) {
        this.depositAmount = depositAmount;
    }
}