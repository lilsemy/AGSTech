package com.agstech.rent.repository;

import com.agstech.rent.model.Booking;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.OffsetDateTime;
import java.util.List;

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

    List<Booking> findByCustomerIdOrderByBookingDateDesc(Long customerId);
}