package com.example.salespaymentservice.model;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDateTime;

@Entity
@Table(name = "payments")
public class Payment {
    public enum PaymentStage { DEPOSIT, INSTALLMENT_1, FINAL_SETTLEMENT, BANK_DISBURSEMENT }
    public enum PaymentMethod { BANK_TRANSFER, VNPAY, MOMO, ZALOPAY, CREDIT_CARD, CASH }
    public enum Status { PENDING, SUCCESS, FAILED, REFUNDED }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;

    @Column(name = "payment_code", nullable = false, unique = true, length = 60)
    private String paymentCode;

    @Enumerated(EnumType.STRING)
    @Column(name = "payment_stage", nullable = false,
            columnDefinition = "enum('DEPOSIT','INSTALLMENT_1','FINAL_SETTLEMENT','BANK_DISBURSEMENT')")
    private PaymentStage paymentStage = PaymentStage.DEPOSIT;

    @Enumerated(EnumType.STRING)
    @Column(name = "payment_method", nullable = false,
            columnDefinition = "enum('BANK_TRANSFER','VNPAY','MOMO','ZALOPAY','CREDIT_CARD','CASH')")
    private PaymentMethod paymentMethod = PaymentMethod.BANK_TRANSFER;

    @Column(nullable = false, precision = 18, scale = 2)
    private BigDecimal amount;

    @Column(name = "gateway_transaction_id", length = 120)
    private String gatewayTransactionId;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, columnDefinition = "enum('PENDING','SUCCESS','FAILED','REFUNDED')")
    private Status status = Status.PENDING;

    @Column(name = "paid_at")
    private LocalDateTime paidAt;

    @Column(length = 500)
    private String notes;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false, insertable = false, updatable = false)
    private Instant updatedAt;

    protected Payment() {
    }

    public Long getId() { return id; }
    public Order getOrder() { return order; }
    public String getPaymentCode() { return paymentCode; }
    public PaymentStage getPaymentStage() { return paymentStage; }
    public PaymentMethod getPaymentMethod() { return paymentMethod; }
    public BigDecimal getAmount() { return amount; }
    public String getGatewayTransactionId() { return gatewayTransactionId; }
    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }
    public LocalDateTime getPaidAt() { return paidAt; }
    public void setPaidAt(LocalDateTime paidAt) { this.paidAt = paidAt; }
    public String getNotes() { return notes; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
