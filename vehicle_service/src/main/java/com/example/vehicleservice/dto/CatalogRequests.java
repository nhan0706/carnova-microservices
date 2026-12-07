package com.example.vehicleservice.dto;

import com.example.vehicleservice.model.CarModel.BodyType;
import com.example.vehicleservice.model.CarTrim.Drivetrain;
import com.example.vehicleservice.model.CarTrim.FuelType;
import com.example.vehicleservice.model.CarTrim.Transmission;
import com.fasterxml.jackson.databind.JsonNode;
import jakarta.validation.constraints.*;

import java.math.BigDecimal;

public final class CatalogRequests {
    private static final String SLUG = "[a-z0-9]+(?:-[a-z0-9]+)*";

    private CatalogRequests() {
    }

    public record Brand(
            @NotBlank @Size(max = 100) String name,
            @NotBlank @Size(max = 120) @Pattern(regexp = SLUG) String slug,
            @Size(max = 100) String country,
            @Size(max = 500) String logoUrl,
            String description
    ) {}

    public record CarModel(
            @NotNull @Positive Long brandId,
            @NotBlank @Size(max = 120) String name,
            @NotBlank @Size(max = 150) @Pattern(regexp = SLUG) String slug,
            @NotNull BodyType bodyType,
            @Size(max = 50) String segment,
            String description
    ) {}

    public record CarTrim(
            @NotNull @Positive Long modelId,
            @NotBlank @Size(max = 150) String name,
            @NotBlank @Size(max = 180) @Pattern(regexp = SLUG) String slug,
            @NotNull @Min(1) @Max(9999) Integer modelYear,
            @NotNull @PositiveOrZero @Digits(integer = 16, fraction = 2) BigDecimal msrpPrice,
            FuelType fuelType,
            Transmission transmission,
            Drivetrain drivetrain,
            @Size(max = 50) String engineCapacity,
            @Min(0) @Max(65535) Integer horsepower,
            @Min(0) @Max(65535) Integer torqueNm,
            @Min(1) @Max(255) Integer seatingCapacity,
            JsonNode specifications
    ) {}

    public record Branch(
            @Positive Long managerUserId,
            @NotBlank @Size(max = 50) String code,
            @NotBlank @Size(max = 150) String name,
            @NotBlank @Size(max = 180) @Pattern(regexp = SLUG) String slug,
            @NotBlank @Size(max = 20) String phone,
            @Email @Size(max = 150) String email,
            @NotBlank @Size(max = 300) String address,
            @Size(max = 100) String district,
            @NotBlank @Size(max = 100) String city,
            @DecimalMin("-90") @DecimalMax("90") @Digits(integer = 3, fraction = 7) BigDecimal latitude,
            @DecimalMin("-180") @DecimalMax("180") @Digits(integer = 3, fraction = 7) BigDecimal longitude,
            @Size(max = 150) String openingHours
    ) {}
}
