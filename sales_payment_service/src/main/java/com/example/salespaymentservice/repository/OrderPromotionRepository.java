package com.example.salespaymentservice.repository;

import com.example.salespaymentservice.model.OrderPromotion;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface OrderPromotionRepository extends JpaRepository<OrderPromotion, Long> {
    List<OrderPromotion> findByOrderId(Long orderId);
}
