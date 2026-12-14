package com.example.salespaymentservice.dto;

import com.example.salespaymentservice.model.*;
import com.fasterxml.jackson.databind.JsonNode;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDateTime;

public final class SalesPaymentResponses {
    private SalesPaymentResponses() {
    }

    public record InquiryResponse(
            Long id, Long listingId, Long customerUserId, Long assignedStaffId,
            String fullName, String phone, String email,
            Inquiry.InquiryType inquiryType, String message, Inquiry.Status status,
            String staffReplyNotes, Instant createdAt
    ) {}

    public record TestDriveResponse(
            Long id, String bookingCode, Long customerUserId, String guestFullName, String guestPhone,
            Long salesUserId, Long trimId, Long vehicleId, Long branchId,
            LocalDateTime scheduledAt, int durationMinutes, TestDriveBooking.Status status
    ) {}

    public record VehicleHoldResponse(
            Long id, String holdCode, Long vehicleId, Long customerUserId, Long salesUserId,
            BigDecimal depositRequired, String holdReason, VehicleHold.Status status, LocalDateTime expiresAt
    ) {}

    public record PromotionResponse(
            Long id, String code, String name, String description,
            Promotion.DiscountType discountType, BigDecimal discountValue, BigDecimal maxDiscountAmount,
            BigDecimal minOrderAmount, Integer usageLimit, int usedCount,
            LocalDateTime startDate, LocalDateTime endDate, Promotion.Audience audience, boolean active
    ) {}

    public record OrderResponse(
            Long id, String orderCode, Long vehicleId, Long vehicleHoldId, Long customerUserId,
            Long salesUserId, Order.PaymentPlan paymentPlan, BigDecimal vehiclePrice,
            BigDecimal discountAmount, BigDecimal registrationTaxFee, BigDecimal licensePlateFee,
            BigDecimal insuranceFee, BigDecimal accessoriesFee, BigDecimal otherFees,
            BigDecimal totalAmount, BigDecimal depositPaidAmount, Order.Status status,
            String contractNumber, JsonNode buyerSnapshot, LocalDateTime orderedAt
    ) {}

    public record HandoverResponse(
            Long id, Long orderId, Long branchId, Long staffUserId, String handoverCode,
            LocalDateTime scheduledAt, LocalDateTime handedOverAt, String deliveryAddress,
            int odometerAtHandover, JsonNode handoverChecklist, String customerSignatureUrl,
            Handover.Status status
    ) {}

    public record PaymentResponse(
            Long id, Long orderId, String paymentCode, Payment.PaymentStage paymentStage,
            Payment.PaymentMethod paymentMethod, BigDecimal amount, String gatewayTransactionId,
            Payment.Status status, LocalDateTime paidAt, String notes
    ) {}

    public record InvoiceResponse(
            Long id, Long orderId, String invoiceNumber, String taxCode, String billingName,
            String billingAddress, BigDecimal subtotalAmount, BigDecimal vatAmount,
            BigDecimal totalAmount, Invoice.Status status, LocalDateTime issuedAt,
            LocalDateTime dueAt, String pdfUrl
    ) {}

    public record RefundResponse(
            Long id, Long paymentId, String refundCode, BigDecimal amount, String reason,
            String bankAccountName, String bankAccountNumber, String bankName,
            Refund.Status status, LocalDateTime refundedAt
    ) {}

    public record PromotionCalculationResponse(
            String promoCode,
            String promoName,
            Promotion.DiscountType discountType,
            BigDecimal orderAmount,
            BigDecimal baseDiscountAmount,
            BigDecimal extraTierDiscountPercent,
            BigDecimal extraTierDiscountAmount,
            BigDecimal totalDiscountAmount,
            BigDecimal finalAmount,
            boolean eligible,
            String message
    ) {}

    public record ExpireHoldsResponse(
            int expiredCount,
            java.util.List<String> expiredHoldCodes
    ) {}
}
