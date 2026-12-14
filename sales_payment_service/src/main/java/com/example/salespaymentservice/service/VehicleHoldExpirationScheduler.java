package com.example.salespaymentservice.service;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class VehicleHoldExpirationScheduler {

    private final SalesPaymentService salesPaymentService;

    public VehicleHoldExpirationScheduler(SalesPaymentService salesPaymentService) {
        this.salesPaymentService = salesPaymentService;
    }

    @Scheduled(fixedDelayString = "${carnova.hold.expire-check-ms:30000}")
    public void releaseExpiredHolds() {
        salesPaymentService.expireOverdueHolds();
    }
}
