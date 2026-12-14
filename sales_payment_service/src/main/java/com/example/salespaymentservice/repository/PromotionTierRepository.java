package com.example.salespaymentservice.repository;

import com.example.salespaymentservice.model.PromotionTier;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PromotionTierRepository extends JpaRepository<PromotionTier, Long> {
    List<PromotionTier> findByPromotionId(Long promotionId);

    Optional<PromotionTier> findByPromotionIdAndMembershipTierId(Long promotionId, Long membershipTierId);
}
