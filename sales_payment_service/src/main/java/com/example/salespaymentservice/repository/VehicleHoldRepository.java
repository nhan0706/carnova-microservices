package com.example.salespaymentservice.repository;

import com.example.salespaymentservice.model.VehicleHold;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface VehicleHoldRepository extends JpaRepository<VehicleHold, Long> {
    List<VehicleHold> findByStatus(VehicleHold.Status status);
}
