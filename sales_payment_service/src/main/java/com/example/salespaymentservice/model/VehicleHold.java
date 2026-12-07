package com.example.salespaymentservice.model;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDateTime;

@Entity
@Table(name = "vehicle_holds")
public class VehicleHold {
    public enum Status { ACTIVE, CONVERTED_TO_ORDER, EXPIRED, RELEASED, CANCELLED }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "vehicle_id", nullable = false)
    private Long vehicleId;

    @Column(name = "customer_user_id", nullable = false)
    private Long customerUserId;

    @Column(name = "sales_user_id")
    private Long salesUserId;

    @Column(name = "hold_code", nullable = false, unique = true, length = 50)
    private String holdCode;

    @Column(name = "deposit_required", nullable = false, precision = 18, scale = 2)
    private BigDecimal depositRequired = BigDecimal.ZERO;

    @Column(name = "hold_reason", length = 255)
    private String holdReason;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false,
            columnDefinition = "enum('ACTIVE','CONVERTED_TO_ORDER','EXPIRED','RELEASED','CANCELLED')")
    private Status status = Status.ACTIVE;

    @Column(name = "expires_at", nullable = false)
    private LocalDateTime expiresAt;

    @Column(name = "active_vehicle_id", insertable = false, updatable = false)
    private Long activeVehicleId;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false, insertable = false, updatable = false)
    private Instant updatedAt;

    protected VehicleHold() {
    }

    public VehicleHold(Long vehicleId, Long customerUserId, Long salesUserId, String holdCode,
                       BigDecimal depositRequired, String holdReason, LocalDateTime expiresAt) {
        this.vehicleId = vehicleId;
        this.customerUserId = customerUserId;
        this.salesUserId = salesUserId;
        this.holdCode = holdCode;
        this.depositRequired = depositRequired != null ? depositRequired : BigDecimal.ZERO;
        this.holdReason = holdReason;
        this.expiresAt = expiresAt;
        this.status = Status.ACTIVE;
    }

    public Long getId() { return id; }
    public Long getVehicleId() { return vehicleId; }
    public Long getCustomerUserId() { return customerUserId; }
    public Long getSalesUserId() { return salesUserId; }
    public String getHoldCode() { return holdCode; }
    public BigDecimal getDepositRequired() { return depositRequired; }
    public String getHoldReason() { return holdReason; }
    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }
    public LocalDateTime getExpiresAt() { return expiresAt; }
    public Long getActiveVehicleId() { return activeVehicleId; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
