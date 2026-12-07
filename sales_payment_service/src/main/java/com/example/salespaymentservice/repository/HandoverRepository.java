package com.example.salespaymentservice.repository;

import com.example.salespaymentservice.model.Handover;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface HandoverRepository extends JpaRepository<Handover, Long> {
    Optional<Handover> findByOrderId(Long orderId);
}
