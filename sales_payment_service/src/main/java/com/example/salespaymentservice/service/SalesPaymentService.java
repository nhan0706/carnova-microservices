package com.example.salespaymentservice.service;

import com.example.salespaymentservice.dto.SalesPaymentRequests;
import com.example.salespaymentservice.dto.SalesPaymentResponses;
import com.example.salespaymentservice.model.*;
import com.example.salespaymentservice.repository.*;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
@Transactional(readOnly = true)
public class SalesPaymentService {
    private final InquiryRepository inquiryRepository;
    private final TestDriveBookingRepository testDriveRepository;
    private final VehicleHoldRepository vehicleHoldRepository;
    private final PromotionRepository promotionRepository;
    private final OrderRepository orderRepository;
    private final HandoverRepository handoverRepository;
    private final PaymentRepository paymentRepository;
    private final InvoiceRepository invoiceRepository;
    private final RefundRepository refundRepository;

    public SalesPaymentService(
            InquiryRepository inquiryRepository,
            TestDriveBookingRepository testDriveRepository,
            VehicleHoldRepository vehicleHoldRepository,
            PromotionRepository promotionRepository,
            OrderRepository orderRepository,
            HandoverRepository handoverRepository,
            PaymentRepository paymentRepository,
            InvoiceRepository invoiceRepository,
            RefundRepository refundRepository
    ) {
        this.inquiryRepository = inquiryRepository;
        this.testDriveRepository = testDriveRepository;
        this.vehicleHoldRepository = vehicleHoldRepository;
        this.promotionRepository = promotionRepository;
        this.orderRepository = orderRepository;
        this.handoverRepository = handoverRepository;
        this.paymentRepository = paymentRepository;
        this.invoiceRepository = invoiceRepository;
        this.refundRepository = refundRepository;
    }

    // --- Inquiries ---
    public List<SalesPaymentResponses.InquiryResponse> listInquiries(Inquiry.Status status) {
        List<Inquiry> rows = status == null ? inquiryRepository.findAll() : inquiryRepository.findByStatus(status);
        return rows.stream().map(SalesPaymentService::toInquiry).toList();
    }

    public SalesPaymentResponses.InquiryResponse getInquiry(Long id) {
        return toInquiry(inquiryRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy yêu cầu tư vấn #" + id)));
    }

    @Transactional
    public SalesPaymentResponses.InquiryResponse createInquiry(SalesPaymentRequests.CreateInquiry req) {
        Inquiry saved = inquiryRepository.save(new Inquiry(
                req.listingId(), req.customerUserId(), req.fullName(), req.phone(),
                req.email(), req.inquiryType(), req.message()
        ));
        return toInquiry(saved);
    }

    // --- Test Drive Bookings ---
    public List<SalesPaymentResponses.TestDriveResponse> listTestDrives(Long branchId) {
        List<TestDriveBooking> rows = branchId == null
                ? testDriveRepository.findAll()
                : testDriveRepository.findByBranchId(branchId);
        return rows.stream().map(SalesPaymentService::toTestDrive).toList();
    }

    public SalesPaymentResponses.TestDriveResponse getTestDrive(Long id) {
        return toTestDrive(testDriveRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy lịch lái thử #" + id)));
    }

    // --- Vehicle Holds ---
    public List<SalesPaymentResponses.VehicleHoldResponse> listVehicleHolds(VehicleHold.Status status) {
        List<VehicleHold> rows = status == null
                ? vehicleHoldRepository.findAll()
                : vehicleHoldRepository.findByStatus(status);
        return rows.stream().map(SalesPaymentService::toVehicleHold).toList();
    }

    // --- Promotions ---
    public List<SalesPaymentResponses.PromotionResponse> listPromotions(boolean activeOnly) {
        List<Promotion> rows = activeOnly ? promotionRepository.findByActiveTrue() : promotionRepository.findAll();
        return rows.stream().map(SalesPaymentService::toPromotion).toList();
    }

    // --- Orders ---
    public List<SalesPaymentResponses.OrderResponse> listOrders(Long customerUserId) {
        List<Order> rows = customerUserId == null
                ? orderRepository.findAll()
                : orderRepository.findByCustomerUserId(customerUserId);
        return rows.stream().map(SalesPaymentService::toOrder).toList();
    }

    public SalesPaymentResponses.OrderResponse getOrder(Long id) {
        return toOrder(orderRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy đơn hàng #" + id)));
    }

    // --- Handovers ---
    public List<SalesPaymentResponses.HandoverResponse> listHandovers() {
        return handoverRepository.findAll().stream().map(SalesPaymentService::toHandover).toList();
    }

    // --- Payments ---
    public List<SalesPaymentResponses.PaymentResponse> listPayments(Long orderId) {
        List<Payment> rows = orderId == null ? paymentRepository.findAll() : paymentRepository.findByOrderId(orderId);
        return rows.stream().map(SalesPaymentService::toPayment).toList();
    }

    public SalesPaymentResponses.PaymentResponse getPayment(Long id) {
        return toPayment(paymentRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy giao dịch thanh toán #" + id)));
    }

    // --- Invoices ---
    public List<SalesPaymentResponses.InvoiceResponse> listInvoices(Long orderId) {
        List<Invoice> rows = orderId == null ? invoiceRepository.findAll() : invoiceRepository.findByOrderId(orderId);
        return rows.stream().map(SalesPaymentService::toInvoice).toList();
    }

    public SalesPaymentResponses.InvoiceResponse getInvoice(Long id) {
        return toInvoice(invoiceRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy hóa đơn #" + id)));
    }

    // --- Refunds ---
    public List<SalesPaymentResponses.RefundResponse> listRefunds(Long paymentId) {
        List<Refund> rows = paymentId == null ? refundRepository.findAll() : refundRepository.findByPaymentId(paymentId);
        return rows.stream().map(SalesPaymentService::toRefund).toList();
    }

    private static ResponseStatusException notFound(String message) {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, message);
    }

    private static SalesPaymentResponses.InquiryResponse toInquiry(Inquiry i) {
        return new SalesPaymentResponses.InquiryResponse(
                i.getId(), i.getListingId(), i.getCustomerUserId(), i.getAssignedStaffId(),
                i.getFullName(), i.getPhone(), i.getEmail(), i.getInquiryType(),
                i.getMessage(), i.getStatus(), i.getStaffReplyNotes(), i.getCreatedAt()
        );
    }

    private static SalesPaymentResponses.TestDriveResponse toTestDrive(TestDriveBooking t) {
        return new SalesPaymentResponses.TestDriveResponse(
                t.getId(), t.getBookingCode(), t.getCustomerUserId(), t.getGuestFullName(), t.getGuestPhone(),
                t.getSalesUserId(), t.getTrimId(), t.getVehicleId(), t.getBranchId(),
                t.getScheduledAt(), t.getDurationMinutes(), t.getStatus()
        );
    }

    private static SalesPaymentResponses.VehicleHoldResponse toVehicleHold(VehicleHold h) {
        return new SalesPaymentResponses.VehicleHoldResponse(
                h.getId(), h.getHoldCode(), h.getVehicleId(), h.getCustomerUserId(), h.getSalesUserId(),
                h.getDepositRequired(), h.getHoldReason(), h.getStatus(), h.getExpiresAt()
        );
    }

    private static SalesPaymentResponses.PromotionResponse toPromotion(Promotion p) {
        return new SalesPaymentResponses.PromotionResponse(
                p.getId(), p.getCode(), p.getName(), p.getDescription(), p.getDiscountType(),
                p.getDiscountValue(), p.getMaxDiscountAmount(), p.getMinOrderAmount(),
                p.getUsageLimit(), p.getUsedCount(), p.getStartDate(), p.getEndDate(),
                p.getAudience(), p.isActive()
        );
    }

    private static SalesPaymentResponses.OrderResponse toOrder(Order o) {
        return new SalesPaymentResponses.OrderResponse(
                o.getId(), o.getOrderCode(), o.getVehicleId(), o.getVehicleHoldId(), o.getCustomerUserId(),
                o.getSalesUserId(), o.getPaymentPlan(), o.getVehiclePrice(), o.getDiscountAmount(),
                o.getRegistrationTaxFee(), o.getLicensePlateFee(), o.getInsuranceFee(),
                o.getAccessoriesFee(), o.getOtherFees(), o.getTotalAmount(), o.getDepositPaidAmount(),
                o.getStatus(), o.getContractNumber(), o.getBuyerSnapshot(), o.getOrderedAt()
        );
    }

    private static SalesPaymentResponses.HandoverResponse toHandover(Handover h) {
        return new SalesPaymentResponses.HandoverResponse(
                h.getId(), h.getOrder().getId(), h.getBranchId(), h.getStaffUserId(), h.getHandoverCode(),
                h.getScheduledAt(), h.getHandedOverAt(), h.getDeliveryAddress(), h.getOdometerAtHandover(),
                h.getHandoverChecklist(), h.getCustomerSignatureUrl(), h.getStatus()
        );
    }

    private static SalesPaymentResponses.PaymentResponse toPayment(Payment p) {
        return new SalesPaymentResponses.PaymentResponse(
                p.getId(), p.getOrder().getId(), p.getPaymentCode(), p.getPaymentStage(),
                p.getPaymentMethod(), p.getAmount(), p.getGatewayTransactionId(),
                p.getStatus(), p.getPaidAt(), p.getNotes()
        );
    }

    private static SalesPaymentResponses.InvoiceResponse toInvoice(Invoice inv) {
        return new SalesPaymentResponses.InvoiceResponse(
                inv.getId(), inv.getOrder().getId(), inv.getInvoiceNumber(), inv.getTaxCode(),
                inv.getBillingName(), inv.getBillingAddress(), inv.getSubtotalAmount(),
                inv.getVatAmount(), inv.getTotalAmount(), inv.getStatus(),
                inv.getIssuedAt(), inv.getDueAt(), inv.getPdfUrl()
        );
    }

    private static SalesPaymentResponses.RefundResponse toRefund(Refund r) {
        return new SalesPaymentResponses.RefundResponse(
                r.getId(), r.getPayment().getId(), r.getRefundCode(), r.getAmount(), r.getReason(),
                r.getBankAccountName(), r.getBankAccountNumber(), r.getBankName(),
                r.getStatus(), r.getRefundedAt()
        );
    }
}
