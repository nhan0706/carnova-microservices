package com.example.vehicleservice.repository;

import com.example.vehicleservice.model.CarModel;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CarModelRepository extends JpaRepository<CarModel, Long> {
    List<CarModel> findAllByBrand_Id(Long brandId, Sort sort);
}
