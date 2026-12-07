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

    @GetMapping("/test-drives")
    public List<SalesPaymentResponses.TestDriveResponse> listTestDrives(
            @RequestParam(required = false) @Positive Long branchId) {
        return service.listTestDrives(branchId);
    }

    @GetMapping("/test-drives/{id}")
    public SalesPaymentResponses.TestDriveResponse getTestDrive(@PathVariable @Positive Long id) {
        return service.getTestDrive(id);
    }

    @GetMapping("/vehicle-holds")
    public List<SalesPaymentResponses.VehicleHoldResponse> listVehicleHolds(
            @RequestParam(required = false) VehicleHold.Status status) {
        return service.listVehicleHolds(status);
    }

    @GetMapping("/promotions")
    public List<SalesPaymentResponses.PromotionResponse> listPromotions(
            @RequestParam(defaultValue = "false") boolean activeOnly) {
        return service.listPromotions(activeOnly);
    }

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
