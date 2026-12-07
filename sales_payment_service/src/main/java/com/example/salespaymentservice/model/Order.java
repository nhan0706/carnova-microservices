package com.example.salespaymentservice.model;

import com.fasterxml.jackson.databind.JsonNode;
import jakarta.persistence.*;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDateTime;

@Entity
@Table(name = "orders")
public class Order {
    public enum PaymentPlan { FULL_CASH, BANK_INSTALLMENT }
    public enum Status {
        DRAFT, PENDING_DEPOSIT, DEPOSITED, PROCESSING_REGISTRATION,
        READY_FOR_HANDOVER, COMPLETED, CANCELLED
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "order_code", nullable = false, unique = true, length = 50)
    private String orderCode;

    @Column(name = "vehicle_id", nullable = false)
    private Long vehicleId;

    @Column(name = "vehicle_hold_id", unique = true)
    private Long vehicleHoldId;

    @Column(name = "customer_user_id", nullable = false)
    private Long customerUserId;

    @Column(name = "sales_user_id")
    private Long salesUserId;

    @Enumerated(EnumType.STRING)
    @Column(name = "payment_plan", nullable = false,
            columnDefinition = "enum('FULL_CASH','BANK_INSTALLMENT')")
    private PaymentPlan paymentPlan = PaymentPlan.FULL_CASH;

    @Column(name = "vehicle_price", nullable = false, precision = 18, scale = 2)
    private BigDecimal vehiclePrice;

    @Column(name = "discount_amount", nullable = false, precision = 18, scale = 2)
    private BigDecimal discountAmount = BigDecimal.ZERO;

    @Column(name = "registration_tax_fee", nullable = false, precision = 18, scale = 2)
    private BigDecimal registrationTaxFee = BigDecimal.ZERO;

    @Column(name = "license_plate_fee", nullable = false, precision = 18, scale = 2)
    private BigDecimal licensePlateFee = BigDecimal.ZERO;

    @Column(name = "insurance_fee", nullable = false, precision = 18, scale = 2)
    private BigDecimal insuranceFee = BigDecimal.ZERO;

    @Column(name = "accessories_fee", nullable = false, precision = 18, scale = 2)
    private BigDecimal accessoriesFee = BigDecimal.ZERO;

    @Column(name = "other_fees", nullable = false, precision = 18, scale = 2)
    private BigDecimal otherFees = BigDecimal.ZERO;

    @Column(name = "total_amount", nullable = false, precision = 18, scale = 2)
    private BigDecimal totalAmount;

    @Column(name = "deposit_paid_amount", nullable = false, precision = 18, scale = 2)
    private BigDecimal depositPaidAmount = BigDecimal.ZERO;

    @Enumerated(EnumType.STRING)
    @Column(name = "Status", nullable = false,
            columnDefinition = "enum('DRAFT','PENDING_DEPOSIT','DEPOSITED','PROCESSING_REGISTRATION','READY_FOR_HANDOVER','COMPLETED','CANCELLED')")
    private Status status = Status.PENDING_DEPOSIT;

    @Column(name = "contract_number", length = 80)
    private String contractNumber;

    @Column(columnDefinition = "text")
    private String notes;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "buyer_snapshot", columnDefinition = "longtext")
    private JsonNode buyerSnapshot;

    @Column(name = "ordered_at", nullable = false)
    private LocalDateTime orderedAt;

    @Column(name = "non_cancelled_vehicle_id", insertable = false, updatable = false)
    private Long nonCancelledVehicleId;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false, insertable = false, updatable = false)
    private Instant updatedAt;

    protected Order() {
    }

    public Long getId() { return id; }
    public String getOrderCode() { return orderCode; }
    public Long getVehicleId() { return vehicleId; }
    public Long getVehicleHoldId() { return vehicleHoldId; }
    public Long getCustomerUserId() { return customerUserId; }
    public Long getSalesUserId() { return salesUserId; }
    public PaymentPlan getPaymentPlan() { return paymentPlan; }
    public BigDecimal getVehiclePrice() { return vehiclePrice; }
    public BigDecimal getDiscountAmount() { return discountAmount; }
    public BigDecimal getRegistrationTaxFee() { return registrationTaxFee; }
    public BigDecimal getLicensePlateFee() { return licensePlateFee; }
    public BigDecimal getInsuranceFee() { return insuranceFee; }
    public BigDecimal getAccessoriesFee() { return accessoriesFee; }
    public BigDecimal getOtherFees() { return otherFees; }
    public BigDecimal getTotalAmount() { return totalAmount; }
    public BigDecimal getDepositPaidAmount() { return depositPaidAmount; }
    public void setDepositPaidAmount(BigDecimal depositPaidAmount) { this.depositPaidAmount = depositPaidAmount; }
    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }
    public String getContractNumber() { return contractNumber; }
    public String getNotes() { return notes; }
    public JsonNode getBuyerSnapshot() { return buyerSnapshot; }
    public LocalDateTime getOrderedAt() { return orderedAt; }
    public Long getNonCancelledVehicleId() { return nonCancelledVehicleId; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
