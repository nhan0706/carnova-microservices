package com.example.salespaymentservice.controller;

import com.example.salespaymentservice.dto.SalesPaymentRequests;
import com.example.salespaymentservice.dto.SalesPaymentResponses;
import com.example.salespaymentservice.model.Inquiry;
import com.example.salespaymentservice.model.VehicleHold;
import com.example.salespaymentservice.service.SalesPaymentService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Positive;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api")
public class SalesController {
    private final SalesPaymentService service;

    public SalesController(SalesPaymentService service) {
        this.service = service;
    }

    // --- Inquiries ---
    @GetMapping("/inquiries")
    public List<SalesPaymentResponses.InquiryResponse> listInquiries(
            @RequestParam(required = false) Inquiry.Status status) {
        return service.listInquiries(status);
    }

    @GetMapping("/inquiries/{id}")
    public SalesPaymentResponses.InquiryResponse getInquiry(@PathVariable @Positive Long id) {
        return service.getInquiry(id);
    }

    @PostMapping("/inquiries")
    public ResponseEntity<SalesPaymentResponses.InquiryResponse> createInquiry(
            @Valid @RequestBody SalesPaymentRequests.CreateInquiry request) {
        SalesPaymentResponses.InquiryResponse saved = service.createInquiry(request);
        return ResponseEntity.created(URI.create("/api/inquiries/" + saved.id())).body(saved);
    }

    @PatchMapping("/inquiries/{id}/assign")
    public SalesPaymentResponses.InquiryResponse assignInquiry(
            @PathVariable @Positive Long id,
            @Valid @RequestBody SalesPaymentRequests.AssignInquiry request) {
        return service.assignInquiry(id, request);
    }

    @PatchMapping("/inquiries/{id}/status")
    public SalesPaymentResponses.InquiryResponse updateInquiryStatus(
            @PathVariable @Positive Long id,
            @Valid @RequestBody SalesPaymentRequests.UpdateInquiryStatus request) {
        return service.updateInquiryStatus(id, request);
    }

    // --- Test Drive Bookings ---
    @GetMapping("/test-drives")
    public List<SalesPaymentResponses.TestDriveResponse> listTestDrives(
            @RequestParam(required = false) @Positive Long branchId) {
        return service.listTestDrives(branchId);
    }

    @GetMapping("/test-drives/{id}")
    public SalesPaymentResponses.TestDriveResponse getTestDrive(@PathVariable @Positive Long id) {
        return service.getTestDrive(id);
    }

    @PostMapping("/test-drives")
    public ResponseEntity<SalesPaymentResponses.TestDriveResponse> createTestDrive(
            @Valid @RequestBody SalesPaymentRequests.CreateTestDrive request) {
        SalesPaymentResponses.TestDriveResponse saved = service.createTestDrive(request);
        return ResponseEntity.created(URI.create("/api/test-drives/" + saved.id())).body(saved);
    }

    @PatchMapping("/test-drives/{id}/status")
    public SalesPaymentResponses.TestDriveResponse updateTestDriveStatus(
            @PathVariable @Positive Long id,
            @Valid @RequestBody SalesPaymentRequests.UpdateTestDriveStatus request) {
        return service.updateTestDriveStatus(id, request);
    }

    // --- Promotions (Redis Cache) ---
    @GetMapping("/promotions")
    public List<SalesPaymentResponses.PromotionResponse> listPromotions(
            @RequestParam(defaultValue = "false") boolean activeOnly) {
        return service.listPromotions(activeOnly);
    }

    @PostMapping("/promotions")
    public ResponseEntity<SalesPaymentResponses.PromotionResponse> createPromotion(
            @Valid @RequestBody SalesPaymentRequests.CreatePromotion request) {
        SalesPaymentResponses.PromotionResponse saved = service.createPromotion(request);
        return ResponseEntity.created(URI.create("/api/promotions/" + saved.id())).body(saved);
    }

    @PostMapping("/promotions/calculate")
    public SalesPaymentResponses.PromotionCalculationResponse calculatePromotion(
            @Valid @RequestBody SalesPaymentRequests.CalculatePromotion request) {
        return service.calculatePromotion(request);
    }

    // --- Vehicle Holds (Redis Distributed Lock + Auto-Expire Scheduler) ---
    @GetMapping("/vehicle-holds")
    public List<SalesPaymentResponses.VehicleHoldResponse> listVehicleHolds(
            @RequestParam(required = false) VehicleHold.Status status) {
        return service.listVehicleHolds(status);
    }

    @GetMapping("/vehicle-holds/{id}")
    public SalesPaymentResponses.VehicleHoldResponse getVehicleHold(@PathVariable @Positive Long id) {
        return service.getVehicleHold(id);
    }

    @PostMapping("/vehicle-holds")
    public ResponseEntity<SalesPaymentResponses.VehicleHoldResponse> createVehicleHold(
            @Valid @RequestBody SalesPaymentRequests.CreateVehicleHold request) {
        SalesPaymentResponses.VehicleHoldResponse saved = service.createVehicleHold(request);
        return ResponseEntity.created(URI.create("/api/vehicle-holds/" + saved.id())).body(saved);
    }

    @PatchMapping("/vehicle-holds/{id}/release")
    public SalesPaymentResponses.VehicleHoldResponse releaseVehicleHold(@PathVariable @Positive Long id) {
        return service.releaseVehicleHold(id);
    }

    @PostMapping("/vehicle-holds/expire-overdue")
    public SalesPaymentResponses.ExpireHoldsResponse expireOverdueHolds() {
        return service.expireOverdueHolds();
    }

    // --- Orders & Handovers ---
    @GetMapping("/orders")
    public List<SalesPaymentResponses.OrderResponse> listOrders(
            @RequestParam(required = false) @Positive Long customerUserId) {
        return service.listOrders(customerUserId);
    }

    @GetMapping("/orders/{id}")
    public SalesPaymentResponses.OrderResponse getOrder(@PathVariable @Positive Long id) {
        return service.getOrder(id);
    }

    @GetMapping("/handovers")
    public List<SalesPaymentResponses.HandoverResponse> listHandovers() {
        return service.listHandovers();
    }
}
