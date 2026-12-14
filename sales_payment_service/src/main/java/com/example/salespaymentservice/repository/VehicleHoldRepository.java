package com.example.salespaymentservice.repository;

import com.example.salespaymentservice.model.VehicleHold;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDateTime;
import java.util.List;

public interface VehicleHoldRepository extends JpaRepository<VehicleHold, Long> {
    List<VehicleHold> findByStatus(VehicleHold.Status status);

    boolean existsByVehicleIdAndStatus(Long vehicleId, VehicleHold.Status status);

    List<VehicleHold> findByStatusAndExpiresAtBefore(VehicleHold.Status status, LocalDateTime now);
}
