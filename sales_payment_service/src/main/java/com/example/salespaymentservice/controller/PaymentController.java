package com.example.salespaymentservice.controller;

import com.example.salespaymentservice.dto.SalesPaymentResponses;
import com.example.salespaymentservice.service.SalesPaymentService;
import jakarta.validation.constraints.Positive;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
public class PaymentController {
    private final SalesPaymentService service;

    public PaymentController(SalesPaymentService service) {
        this.service = service;
    }

    @GetMapping("/payments")
    public List<SalesPaymentResponses.PaymentResponse> listPayments(
            @RequestParam(required = false) @Positive Long orderId) {
        return service.listPayments(orderId);
    }

    @GetMapping("/payments/{id}")
    public SalesPaymentResponses.PaymentResponse getPayment(@PathVariable @Positive Long id) {
        return service.getPayment(id);
    }

    @GetMapping("/invoices")
    public List<SalesPaymentResponses.InvoiceResponse> listInvoices(
            @RequestParam(required = false) @Positive Long orderId) {
        return service.listInvoices(orderId);
    }

    @GetMapping("/invoices/{id}")
    public SalesPaymentResponses.InvoiceResponse getInvoice(@PathVariable @Positive Long id) {
        return service.getInvoice(id);
    }

    @GetMapping("/refunds")
    public List<SalesPaymentResponses.RefundResponse> listRefunds(
            @RequestParam(required = false) @Positive Long paymentId) {
        return service.listRefunds(paymentId);
    }
}
