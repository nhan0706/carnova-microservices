package com.example.salespaymentservice.dto;

import com.example.salespaymentservice.model.Inquiry;
import com.example.salespaymentservice.model.Promotion;
import com.example.salespaymentservice.model.TestDriveBooking;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public final class SalesPaymentRequests {
    private SalesPaymentRequests() {
    }

    public record CreateInquiry(
            @Positive Long listingId,
            @Positive Long customerUserId,
            @NotBlank @Size(max = 150) String fullName,
            @NotBlank @Size(max = 20) String phone,
            @Email @Size(max = 150) String email,
            Inquiry.InquiryType inquiryType,
            String message
    ) {}

    public record AssignInquiry(
            @NotNull @Positive Long assignedStaffId
    ) {}

    public record UpdateInquiryStatus(
            @NotNull Inquiry.Status status,
            String staffReplyNotes
    ) {}

    public record CreateTestDrive(
            @Positive Long customerUserId,
            @Size(max = 150) String guestFullName,
            @Size(max = 20) String guestPhone,
            @NotNull @Positive Long trimId,
            @Positive Long vehicleId,
            @NotNull @Positive Long branchId,
            @NotNull LocalDateTime scheduledAt,
            @Min(15) @Max(180) Integer durationMinutes,
            @Size(max = 30) String driverLicenseNumber,
            String customerNotes
    ) {}

    public record UpdateTestDriveStatus(
            @NotNull TestDriveBooking.Status status,
            @Positive Long salesUserId,
            @Positive Long vehicleId,
            String staffNotes
    ) {}

    public record PromotionTierRule(
            @NotNull @Positive Long membershipTierId,
            @NotNull @DecimalMin("0.00") @DecimalMax("50.00") BigDecimal extraDiscountPercent
    ) {}

    public record CreatePromotion(
            @NotBlank @Size(max = 50) String code,
            @NotBlank @Size(max = 200) String name,
            String description,
            @NotNull Promotion.DiscountType discountType,
            @NotNull @DecimalMin("0.00") BigDecimal discountValue,
            @DecimalMin("0.00") BigDecimal maxDiscountAmount,
            @DecimalMin("0.00") BigDecimal minOrderAmount,
            @Positive Integer usageLimit,
            @NotNull LocalDateTime startDate,
            @NotNull LocalDateTime endDate,
            Promotion.Audience audience,
            @Valid List<PromotionTierRule> tierRules
    ) {}

    public record CalculatePromotion(
            @NotBlank @Size(max = 50) String promoCode,
            @NotNull @DecimalMin("1.00") BigDecimal orderAmount,
            @Positive Long membershipTierId
    ) {}

    public record CreateVehicleHold(
            @NotNull @Positive Long vehicleId,
            @NotNull @Positive Long customerUserId,
            @Positive Long salesUserId,
            @DecimalMin("0.00") BigDecimal depositRequired,
            @Size(max = 255) String holdReason,
            @Positive Integer holdHours,
            @Positive Integer holdMinutes
    ) {}
}
