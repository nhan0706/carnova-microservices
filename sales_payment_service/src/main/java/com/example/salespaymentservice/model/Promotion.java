package com.example.salespaymentservice.model;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDateTime;

@Entity
@Table(name = "promotions")
public class Promotion {
    public enum DiscountType { PERCENTAGE, FIXED_AMOUNT, GIFT_PACKAGE }
    public enum Audience { PUBLIC, TIER_ONLY }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 50)
    private String code;

    @Column(nullable = false, length = 200)
    private String name;

    @Column(columnDefinition = "text")
    private String description;

    @Enumerated(EnumType.STRING)
    @Column(name = "discount_type", nullable = false,
            columnDefinition = "enum('PERCENTAGE','FIXED_AMOUNT','GIFT_PACKAGE')")
    private DiscountType discountType = DiscountType.FIXED_AMOUNT;

    @Column(name = "discount_value", nullable = false, precision = 18, scale = 2)
    private BigDecimal discountValue = BigDecimal.ZERO;

    @Column(name = "max_discount_amount", precision = 18, scale = 2)
    private BigDecimal maxDiscountAmount;

    @Column(name = "min_order_amount", nullable = false, precision = 18, scale = 2)
    private BigDecimal minOrderAmount = BigDecimal.ZERO;

    @Column(name = "usage_limit", columnDefinition = "int unsigned")
    private Integer usageLimit;

    @Column(name = "used_count", nullable = false, columnDefinition = "int unsigned")
    private int usedCount = 0;

    @Column(name = "start_date", nullable = false)
    private LocalDateTime startDate;

    @Column(name = "end_date", nullable = false)
    private LocalDateTime endDate;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, columnDefinition = "enum('PUBLIC','TIER_ONLY')")
    private Audience audience = Audience.PUBLIC;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false, insertable = false, updatable = false)
    private Instant updatedAt;

    protected Promotion() {
    }

    public Promotion(String code, String name, String description, DiscountType discountType,
                     BigDecimal discountValue, BigDecimal maxDiscountAmount, BigDecimal minOrderAmount,
                     Integer usageLimit, LocalDateTime startDate, LocalDateTime endDate, Audience audience) {
        this.code = code;
        this.name = name;
        this.description = description;
        this.discountType = discountType != null ? discountType : DiscountType.FIXED_AMOUNT;
        this.discountValue = discountValue != null ? discountValue : BigDecimal.ZERO;
        this.maxDiscountAmount = maxDiscountAmount;
        this.minOrderAmount = minOrderAmount != null ? minOrderAmount : BigDecimal.ZERO;
        this.usageLimit = usageLimit;
        this.usedCount = 0;
        this.startDate = startDate;
        this.endDate = endDate;
        this.audience = audience != null ? audience : Audience.PUBLIC;
        this.active = true;
    }

    public Long getId() { return id; }
    public String getCode() { return code; }
    public String getName() { return name; }
    public String getDescription() { return description; }
    public DiscountType getDiscountType() { return discountType; }
    public BigDecimal getDiscountValue() { return discountValue; }
    public BigDecimal getMaxDiscountAmount() { return maxDiscountAmount; }
    public BigDecimal getMinOrderAmount() { return minOrderAmount; }
    public Integer getUsageLimit() { return usageLimit; }
    public int getUsedCount() { return usedCount; }
    public void setUsedCount(int usedCount) { this.usedCount = usedCount; }
    public LocalDateTime getStartDate() { return startDate; }
    public LocalDateTime getEndDate() { return endDate; }
    public Audience getAudience() { return audience; }
    public boolean isActive() { return active; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
