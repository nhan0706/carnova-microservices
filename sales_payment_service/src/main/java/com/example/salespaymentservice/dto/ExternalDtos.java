package com.example.salespaymentservice.dto;

import java.math.BigDecimal;
import java.util.List;

public final class ExternalDtos {
    private ExternalDtos() {
    }

    // Khớp trực tiếp với CatalogResponses của vehicle-service (Tuần 1)
    public record BranchSummary(Long id, String code, String name, String phone, String address,
                                String district, String city, boolean active) {}

    public record TrimSummary(Long id, Long modelId, String name, int modelYear,
                              BigDecimal msrpPrice, boolean active) {}

    // Khớp API Contract Tuần 2-3 với vehicle-service
    public record VehicleSummary(Long id, Long trimId, Long branchId, String vin, String conditionType,
                                 int manufactureYear, String exteriorColor, BigDecimal baseSalePrice,
                                 String status) {}

    public record ListingSummary(Long id, Long vehicleId, String title, BigDecimal listedPrice,
                                 BigDecimal promotionalPrice, BigDecimal estimatedOnRoadPrice,
                                 String status) {}

    public record VehicleStatusUpdate(String status) {}

    // Khớp API Contract với identity-service
    public record UserSummary(Long id, String fullName, String email, String phone, String identityNumber,
                              String address, String city, int loyaltyPoints, String status,
                              Long membershipTierId, String membershipTierCode,
                              BigDecimal membershipTierDiscountPercent, List<String> roles) {}

    public record MembershipTierSummary(Long id, String code, String name, BigDecimal discountPercent,
                                        boolean active) {}
}
