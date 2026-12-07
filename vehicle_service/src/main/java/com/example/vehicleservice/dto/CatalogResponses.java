package com.example.vehicleservice.dto;

import com.example.vehicleservice.model.CarModel.BodyType;
import com.example.vehicleservice.model.CarTrim.Drivetrain;
import com.example.vehicleservice.model.CarTrim.FuelType;
import com.example.vehicleservice.model.CarTrim.Transmission;
import com.fasterxml.jackson.databind.JsonNode;

import java.math.BigDecimal;

public final class CatalogResponses {
    private CatalogResponses() {
    }

    public record Brand(Long id, String name, String slug, String country, String logoUrl,
                        String description, boolean active) {}

    public record CarModel(Long id, Long brandId, String name, String slug, BodyType bodyType,
                           String segment, String description, boolean active) {}

    public record CarTrim(Long id, Long modelId, String name, String slug, int modelYear,
                          BigDecimal msrpPrice, FuelType fuelType, Transmission transmission,
                          Drivetrain drivetrain, String engineCapacity, Integer horsepower,
                          Integer torqueNm, int seatingCapacity, JsonNode specifications, boolean active) {}

    public record Branch(Long id, Long managerUserId, String code, String name, String slug, String phone,
                         String email, String address, String district, String city, BigDecimal latitude,
                         BigDecimal longitude, String openingHours, boolean active) {}
}
