package com.agstech.rent.service;

import com.agstech.rent.model.Vehicle;
import com.agstech.rent.repository.BookingRepository;
import com.agstech.rent.repository.VehicleRepository;
import org.springframework.stereotype.Service;
//import org.springframework.transaction.annotation.Transactional;
import java.time.OffsetDateTime;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

// application logic

@Service
public class VehicleService {
    private final VehicleRepository vehicleRepository;
    private final BookingRepository bookingRepository;

    public VehicleService(VehicleRepository vehicleRepository, BookingRepository bookingRepository) {
        this.vehicleRepository = vehicleRepository;
        this.bookingRepository = bookingRepository;
    }

    public Optional<Vehicle> getVehicleByVin(String vin) {
        return vehicleRepository.findById(vin);
    }

    /**
     * Method to get all Vehicles that 1) have all selected Equipments {@link #getVehiclesByEquipments(List)} and
     * 2) are in the specified Time Period not already booked (either already in a running Booking or in a reserved booking
     * @param equipmentIds
     * @param pickupTime
     * @param returnTime
     * @return List<Vehicle> availableVehicles
     */
    public List<Vehicle> getVehicles(List<Long> equipmentIds, OffsetDateTime pickupTime, OffsetDateTime returnTime) {
        //Erst Vehicles entsprechend der angewählten equipments holen
        List<Vehicle> vehicles = getVehiclesByEquipments(equipmentIds);

        //Wenn keine Pickup / ReturnTime angegeben -> Alle Vehicles zurückgeben
        if (pickupTime == null && returnTime == null) {
            return vehicles;
        }

        //Wenn eine der beiden Zeiten nicht angegeben sind -> Fehler schmeißen
        if (pickupTime == null || returnTime == null) {
            throw new RuntimeException("Abhol- und Rückgabezeit müssen beide angegeben werden.");
        }

        //Wenn ReturnTime vor Pickup liegt -> Fehler schmeißen
        if (!pickupTime.isBefore(returnTime)) {
            throw new RuntimeException("Die Rückgabezeit muss nach der Abholzeit liegen.");
        }

        List<String> bookedVins = bookingRepository.findBookedVinsInTimeRange(pickupTime, returnTime);

        //Autos, die in der angegeben Zeitspanne liegen rausschmeißen
        List<Vehicle> availableVehicles = new ArrayList<>();
        for (Vehicle vehicle : vehicles) {
            if (!bookedVins.contains(vehicle.getVin())) {
                availableVehicles.add(vehicle);
            }
        }
        return availableVehicles;
    }

    /**
     * Method to find Vehicles by Equipment. If non specified, all Vehicles are returned
     * @param equipmentIds
     * @return List<Vehicles> vehicles
     */
    public List<Vehicle> getVehiclesByEquipments(List<Long> equipmentIds) {
        if (equipmentIds == null || equipmentIds.isEmpty()) {
            return vehicleRepository.findAll();
        }
        return vehicleRepository.findByAllEquipmentIds(equipmentIds, equipmentIds.size());
    }
}