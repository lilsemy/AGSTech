package com.agstech.rent.repository;

import com.agstech.rent.model.Booking;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;

/**
 * Repository Class for connecting Backend functionality with the DB
 */

public interface BookingRepository extends JpaRepository<Booking, Long> {

    /**
     * Checks if a booking for the same car exists, where either the returnTime is bigger than our wished pickupTime,
     * or our returnTime is bigger than the pickupTime of a booking in the future
     *
     * @param vin
     * @param pickupTime
     * @param returnTime
     * @return true or false
     */
    @Query("SELECT COUNT(b) > 0 FROM Booking b " +
            "WHERE b.vin = :vin " +
            "AND b.status IN ('RESERVED', 'ACTIVE') " +
            "AND b.pickupTime < :returnTime " +
            "AND b.returnTime > :pickupTime")
    boolean existsOverlappingBooking(@Param("vin") String vin,
                                     @Param("pickupTime") OffsetDateTime pickupTime,
                                     @Param("returnTime") OffsetDateTime returnTime);

    Optional<Booking> findByBookingId(Long bookingId);

    /**
     * Gives back a List of Booking (descending from BookingDate) for a specific Customer
     * @param customerId
     * @return List<Booking>
     */
    List<Booking> findByCustomerIdOrderByBookingDateDesc(Long customerId);

    /**
     * Finds all bookings, which are still on "RESERVED" but should be "ACTIVE"
     * @param now
     * @return List<Booking>
     */
    @Query("SELECT b FROM Booking b " +
            "WHERE b.status = 'RESERVED' " +
            "AND b.pickupTime <= :now " +
            "AND b.returnTime > :now")
    List<Booking> findBookingsToActivate(@Param("now") OffsetDateTime now);

    /**
     * Finds all ACTIVE bookings, where the returnTime has already passed
     * @param now
     * @return List<Booking>
     */
    @Query("SELECT b FROM Booking b " +
            "WHERE b.status = 'ACTIVE' " +
            "AND b.returnTime <= :now")
    List<Booking> findBookingsToComplete(@Param("now") OffsetDateTime now);

    /**
     * Finds the VINs of all cars, that are already booked in the specified Time Range ("RESERVED" or "ACTIVE" in booking status)
     * @param pickupTime
     * @param returnTime
     * @return List<String> (VINS)
     */
    @Query("SELECT DISTINCT b.vin FROM Booking b " +
            "WHERE b.status IN ('RESERVED', 'ACTIVE') " +
            "AND b.pickupTime < :returnTime " +
            "AND b.returnTime > :pickupTime")
    List<String> findBookedVinsInTimeRange(@Param("pickupTime") OffsetDateTime pickupTime,
                                           @Param("returnTime") OffsetDateTime returnTime);
}