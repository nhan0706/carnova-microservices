package com.example.vehicleservice.repository;

import com.example.vehicleservice.model.CarTrim;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CarTrimRepository extends JpaRepository<CarTrim, Long> {
    List<CarTrim> findAllByModel_Id(Long modelId, Sort sort);
}
