package com.example.salespaymentservice.model;

import com.fasterxml.jackson.databind.JsonNode;
import jakarta.persistence.*;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.Instant;
import java.time.LocalDateTime;

@Entity
@Table(name = "handovers")
public class Handover {
    public enum Status { SCHEDULED, COMPLETED, RESCHEDULED, CANCELLED }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "order_id", nullable = false, unique = true)
    private Order order;

    @Column(name = "branch_id", nullable = false)
    private Long branchId;

    @Column(name = "staff_user_id")
    private Long staffUserId;

    @Column(name = "handover_code", nullable = false, unique = true, length = 60)
    private String handoverCode;

    @Column(name = "scheduled_at", nullable = false)
    private LocalDateTime scheduledAt;

    @Column(name = "handed_over_at")
    private LocalDateTime handedOverAt;

    @Column(name = "delivery_address", nullable = false, length = 300)
    private String deliveryAddress;

    @Column(name = "odometer_at_handover", nullable = false, columnDefinition = "int unsigned")
    private int odometerAtHandover = 0;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "handover_checklist", columnDefinition = "longtext")
    private JsonNode handoverChecklist;

    @Column(name = "customer_signature_url", length = 500)
    private String customerSignatureUrl;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, columnDefinition = "enum('SCHEDULED','COMPLETED','RESCHEDULED','CANCELLED')")
    private Status status = Status.SCHEDULED;

    @Column(columnDefinition = "text")
    private String notes;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false, insertable = false, updatable = false)
    private Instant updatedAt;

    protected Handover() {
    }

    public Long getId() { return id; }
    public Order getOrder() { return order; }
    public Long getBranchId() { return branchId; }
    public Long getStaffUserId() { return staffUserId; }
    public String getHandoverCode() { return handoverCode; }
    public LocalDateTime getScheduledAt() { return scheduledAt; }
    public LocalDateTime getHandedOverAt() { return handedOverAt; }
    public String getDeliveryAddress() { return deliveryAddress; }
    public int getOdometerAtHandover() { return odometerAtHandover; }
    public JsonNode getHandoverChecklist() { return handoverChecklist; }
    public String getCustomerSignatureUrl() { return customerSignatureUrl; }
    public Status getStatus() { return status; }
    public String getNotes() { return notes; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
