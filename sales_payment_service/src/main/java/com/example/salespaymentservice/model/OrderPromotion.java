package com.example.salespaymentservice.model;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "order_promotions")
public class OrderPromotion {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "promotion_id", nullable = false)
    private Promotion promotion;

    @Column(name = "tier_code_at_applied", length = 50)
    private String tierCodeAtApplied;

    @Column(name = "discount_applied", nullable = false, precision = 18, scale = 2)
    private BigDecimal discountApplied = BigDecimal.ZERO;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private Instant createdAt;

    protected OrderPromotion() {
    }

    public Long getId() { return id; }
    public Order getOrder() { return order; }
    public Promotion getPromotion() { return promotion; }
    public String getTierCodeAtApplied() { return tierCodeAtApplied; }
    public BigDecimal getDiscountApplied() { return discountApplied; }
    public Instant getCreatedAt() { return createdAt; }
}
