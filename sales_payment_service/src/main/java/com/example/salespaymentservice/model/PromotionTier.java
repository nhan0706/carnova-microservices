package com.example.salespaymentservice.model;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "promotion_tiers")
public class PromotionTier {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "promotion_id", nullable = false)
    private Promotion promotion;

    @Column(name = "membership_tier_id", nullable = false)
    private Long membershipTierId;

    @Column(name = "extra_discount_percent", nullable = false, precision = 5, scale = 2)
    private BigDecimal extraDiscountPercent = BigDecimal.ZERO;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private Instant createdAt;

    protected PromotionTier() {
    }

    public PromotionTier(Promotion promotion, Long membershipTierId, BigDecimal extraDiscountPercent) {
        this.promotion = promotion;
        this.membershipTierId = membershipTierId;
        this.extraDiscountPercent = extraDiscountPercent != null ? extraDiscountPercent : BigDecimal.ZERO;
    }

    public Long getId() { return id; }
    public Promotion getPromotion() { return promotion; }
    public Long getMembershipTierId() { return membershipTierId; }
    public BigDecimal getExtraDiscountPercent() { return extraDiscountPercent; }
    public Instant getCreatedAt() { return createdAt; }
}
