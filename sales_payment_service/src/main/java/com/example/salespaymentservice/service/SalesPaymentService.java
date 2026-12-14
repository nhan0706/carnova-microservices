package com.example.salespaymentservice.service;

import com.example.salespaymentservice.client.VehicleFeignClient;
import com.example.salespaymentservice.dto.ExternalDtos;
import com.example.salespaymentservice.dto.SalesPaymentRequests;
import com.example.salespaymentservice.dto.SalesPaymentResponses;
import com.example.salespaymentservice.model.*;
import com.example.salespaymentservice.repository.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

@Service
@Transactional(readOnly = true)
public class SalesPaymentService {
    private static final Logger log = LoggerFactory.getLogger(SalesPaymentService.class);
    private static final BigDecimal ONE_HUNDRED = new BigDecimal("100");

    private final InquiryRepository inquiryRepository;
    private final TestDriveBookingRepository testDriveRepository;
    private final VehicleHoldRepository vehicleHoldRepository;
    private final PromotionRepository promotionRepository;
    private final PromotionTierRepository promotionTierRepository;
    private final OrderRepository orderRepository;
    private final HandoverRepository handoverRepository;
    private final PaymentRepository paymentRepository;
    private final InvoiceRepository invoiceRepository;
    private final RefundRepository refundRepository;
    private final VehicleFeignClient vehicleFeignClient;
    private final RedisLockService redisLockService;

    @Value("${carnova.hold.default-hours:48}")
    private int defaultHoldHours;

    @Value("${carnova.hold.lock-ttl-seconds:15}")
    private long holdLockTtlSeconds;

    public SalesPaymentService(
            InquiryRepository inquiryRepository,
            TestDriveBookingRepository testDriveRepository,
            VehicleHoldRepository vehicleHoldRepository,
            PromotionRepository promotionRepository,
            PromotionTierRepository promotionTierRepository,
            OrderRepository orderRepository,
            HandoverRepository handoverRepository,
            PaymentRepository paymentRepository,
            InvoiceRepository invoiceRepository,
            RefundRepository refundRepository,
            VehicleFeignClient vehicleFeignClient,
            RedisLockService redisLockService
    ) {
        this.inquiryRepository = inquiryRepository;
        this.testDriveRepository = testDriveRepository;
        this.vehicleHoldRepository = vehicleHoldRepository;
        this.promotionRepository = promotionRepository;
        this.promotionTierRepository = promotionTierRepository;
        this.orderRepository = orderRepository;
        this.handoverRepository = handoverRepository;
        this.paymentRepository = paymentRepository;
        this.invoiceRepository = invoiceRepository;
        this.refundRepository = refundRepository;
        this.vehicleFeignClient = vehicleFeignClient;
        this.redisLockService = redisLockService;
    }

    // ==================== 1. INQUIRIES (Tư vấn) ====================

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

    @Transactional
    public SalesPaymentResponses.InquiryResponse assignInquiry(Long id, SalesPaymentRequests.AssignInquiry req) {
        Inquiry inquiry = inquiryRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy yêu cầu tư vấn #" + id));
        inquiry.setAssignedStaffId(req.assignedStaffId());
        if (inquiry.getStatus() == Inquiry.Status.NEW) {
            inquiry.setStatus(Inquiry.Status.CONTACTED);
        }
        return toInquiry(inquiryRepository.save(inquiry));
    }

    @Transactional
    public SalesPaymentResponses.InquiryResponse updateInquiryStatus(Long id, SalesPaymentRequests.UpdateInquiryStatus req) {
        Inquiry inquiry = inquiryRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy yêu cầu tư vấn #" + id));
        inquiry.setStatus(req.status());
        if (req.staffReplyNotes() != null) {
            inquiry.setStaffReplyNotes(req.staffReplyNotes());
        }
        return toInquiry(inquiryRepository.save(inquiry));
    }

    // ==================== 2. TEST DRIVE BOOKINGS (Lái thử + OpenFeign) ====================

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

    @Transactional
    public SalesPaymentResponses.TestDriveResponse createTestDrive(SalesPaymentRequests.CreateTestDrive req) {
        boolean hasGuestInfo = req.guestFullName() != null && !req.guestFullName().isBlank()
                && req.guestPhone() != null && !req.guestPhone().isBlank();
        if (req.customerUserId() == null && !hasGuestInfo) {
            throw badRequest("Phải cung cấp customerUserId hoặc đầy đủ họ tên và số điện thoại khách hàng.");
        }
        if (req.scheduledAt().isBefore(LocalDateTime.now())) {
            throw badRequest("Thời gian đặt lịch lái thử phải ở tương lai.");
        }

        // Gọi đồng bộ sang Vehicle Service (:8084) qua OpenFeign để xác minh chi nhánh & phiên bản xe
        ExternalDtos.BranchSummary branch = vehicleFeignClient.getBranch(req.branchId());
        if (!branch.active()) {
            throw badRequest("Chi nhánh '" + branch.name() + "' hiện không còn hoạt động.");
        }
        ExternalDtos.TrimSummary trim = vehicleFeignClient.getTrim(req.trimId());
        if (!trim.active()) {
            throw badRequest("Phiên bản xe '" + trim.name() + "' hiện không còn mở bán/lái thử.");
        }

        // Kiểm tra trùng khung giờ tại cùng chi nhánh và phiên bản xe
        boolean conflict = testDriveRepository.existsByBranchIdAndTrimIdAndScheduledAtAndStatusIn(
                req.branchId(),
                req.trimId(),
                req.scheduledAt(),
                List.of(TestDriveBooking.Status.PENDING, TestDriveBooking.Status.CONFIRMED)
        );
        if (conflict) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Khung giờ lái thử cho phiên bản này tại chi nhánh đã có khách đặt. Vui lòng chọn giờ khác.");
        }

        String bookingCode = "TD-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase(Locale.ROOT);
        int duration = req.durationMinutes() != null ? req.durationMinutes() : 45;
        TestDriveBooking saved = testDriveRepository.save(new TestDriveBooking(
                req.customerUserId(),
                req.guestFullName(),
                req.guestPhone(),
                req.trimId(),
                req.vehicleId(),
                req.branchId(),
                bookingCode,
                req.scheduledAt(),
                duration,
                req.driverLicenseNumber(),
                req.customerNotes()
        ));
        log.info(">>> [TEST-DRIVE] Đã tạo lịch {} tại chi nhánh '{}' cho phiên bản '{}'",
                bookingCode, branch.name(), trim.name());
        return toTestDrive(saved);
    }

    @Transactional
    public SalesPaymentResponses.TestDriveResponse updateTestDriveStatus(Long id, SalesPaymentRequests.UpdateTestDriveStatus req) {
        TestDriveBooking booking = testDriveRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy lịch lái thử #" + id));
        booking.setStatus(req.status());
        if (req.salesUserId() != null) {
            booking.setSalesUserId(req.salesUserId());
        }
        if (req.vehicleId() != null) {
            booking.setVehicleId(req.vehicleId());
        }
        if (req.staffNotes() != null) {
            booking.setStaffNotes(req.staffNotes());
        }
        return toTestDrive(testDriveRepository.save(booking));
    }

    // ==================== 3. PROMOTIONS (Khuyến mãi + Redis Cache) ====================

    @Cacheable(value = "promotions", key = "'list:' + #activeOnly")
    public List<SalesPaymentResponses.PromotionResponse> listPromotions(boolean activeOnly) {
        log.info(">>> [REDIS-CACHE MISS] Truy vấn DB danh sách promotions (activeOnly={})", activeOnly);
        List<Promotion> rows = activeOnly ? promotionRepository.findByActiveTrue() : promotionRepository.findAll();
        return rows.stream().map(SalesPaymentService::toPromotion).toList();
    }

    @Transactional
    @CacheEvict(value = "promotions", allEntries = true)
    public SalesPaymentResponses.PromotionResponse createPromotion(SalesPaymentRequests.CreatePromotion req) {
        if (!req.endDate().isAfter(req.startDate())) {
            throw badRequest("Ngày kết thúc khuyến mãi phải sau ngày bắt đầu.");
        }
        String normalizedCode = req.code().trim().toUpperCase(Locale.ROOT);
        if (promotionRepository.findByCode(normalizedCode).isPresent()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Mã khuyến mãi '" + normalizedCode + "' đã tồn tại.");
        }

        Promotion saved = promotionRepository.save(new Promotion(
                normalizedCode,
                req.name().trim(),
                req.description(),
                req.discountType(),
                req.discountValue(),
                req.maxDiscountAmount(),
                req.minOrderAmount(),
                req.usageLimit(),
                req.startDate(),
                req.endDate(),
                req.audience()
        ));

        if (req.tierRules() != null && !req.tierRules().isEmpty()) {
            for (SalesPaymentRequests.PromotionTierRule rule : req.tierRules()) {
                promotionTierRepository.save(new PromotionTier(
                        saved, rule.membershipTierId(), rule.extraDiscountPercent()
                ));
            }
        }
        log.info(">>> [PROMOTION] Đã tạo mã '{}' và xóa cache Redis promotions", normalizedCode);
        return toPromotion(saved);
    }

    public SalesPaymentResponses.PromotionCalculationResponse calculatePromotion(SalesPaymentRequests.CalculatePromotion req) {
        String code = req.promoCode().trim().toUpperCase(Locale.ROOT);
        Promotion promo = promotionRepository.findByCode(code)
                .orElseThrow(() -> notFound("Không tìm thấy mã khuyến mãi '" + code + "'"));

        LocalDateTime now = LocalDateTime.now();
        BigDecimal orderAmount = req.orderAmount();

        if (!promo.isActive()) {
            return ineligible(promo, orderAmount, "Mã khuyến mãi hiện đang tạm ngưng.");
        }
        if (now.isBefore(promo.getStartDate()) || now.isAfter(promo.getEndDate())) {
            return ineligible(promo, orderAmount, "Mã khuyến mãi không nằm trong thời gian áp dụng.");
        }
        if (promo.getUsageLimit() != null && promo.getUsedCount() >= promo.getUsageLimit()) {
            return ineligible(promo, orderAmount, "Mã khuyến mãi đã hết lượt sử dụng.");
        }
        if (orderAmount.compareTo(promo.getMinOrderAmount()) < 0) {
            return ineligible(promo, orderAmount,
                    "Giá trị đơn hàng chưa đạt mức tối thiểu " + promo.getMinOrderAmount().toPlainString() + " VNĐ.");
        }

        // Kiểm tra ưu đãi hạng thành viên từ bảng promotion_tiers
        PromotionTier matchedTier = req.membershipTierId() == null ? null
                : promotionTierRepository.findByPromotionIdAndMembershipTierId(promo.getId(), req.membershipTierId())
                .orElse(null);

        if (promo.getAudience() == Promotion.Audience.TIER_ONLY && matchedTier == null) {
            return ineligible(promo, orderAmount, "Mã khuyến mãi này chỉ áp dụng cho hạng thành viên đủ điều kiện.");
        }

        BigDecimal baseDiscount = switch (promo.getDiscountType()) {
            case PERCENTAGE -> {
                BigDecimal raw = orderAmount.multiply(promo.getDiscountValue())
                        .divide(ONE_HUNDRED, 2, RoundingMode.HALF_UP);
                if (promo.getMaxDiscountAmount() != null && raw.compareTo(promo.getMaxDiscountAmount()) > 0) {
                    yield promo.getMaxDiscountAmount();
                }
                yield raw;
            }
            case FIXED_AMOUNT -> promo.getDiscountValue();
            case GIFT_PACKAGE -> BigDecimal.ZERO;
        };

        BigDecimal extraPercent = matchedTier != null ? matchedTier.getExtraDiscountPercent() : BigDecimal.ZERO;
        BigDecimal extraDiscount = extraPercent.compareTo(BigDecimal.ZERO) > 0
                ? orderAmount.multiply(extraPercent).divide(ONE_HUNDRED, 2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;

        BigDecimal totalDiscount = baseDiscount.add(extraDiscount);
        if (totalDiscount.compareTo(orderAmount) > 0) {
            totalDiscount = orderAmount;
        }
        BigDecimal finalAmount = orderAmount.subtract(totalDiscount);

        String message = extraPercent.compareTo(BigDecimal.ZERO) > 0
                ? "Áp dụng thành công (gồm ưu đãi thêm " + extraPercent.stripTrailingZeros().toPlainString() + "% theo hạng thành viên)."
                : "Áp dụng mã khuyến mãi thành công.";

        return new SalesPaymentResponses.PromotionCalculationResponse(
                promo.getCode(),
                promo.getName(),
                promo.getDiscountType(),
                orderAmount,
                baseDiscount,
                extraPercent,
                extraDiscount,
                totalDiscount,
                finalAmount,
                true,
                message
        );
    }

    // ==================== 4. VEHICLE HOLDS (Giữ xe + Redis Distributed Lock) ====================

    public List<SalesPaymentResponses.VehicleHoldResponse> listVehicleHolds(VehicleHold.Status status) {
        List<VehicleHold> rows = status == null
                ? vehicleHoldRepository.findAll()
                : vehicleHoldRepository.findByStatus(status);
        return rows.stream().map(SalesPaymentService::toVehicleHold).toList();
    }

    public SalesPaymentResponses.VehicleHoldResponse getVehicleHold(Long id) {
        return toVehicleHold(vehicleHoldRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy lượt giữ xe #" + id)));
    }

    @Transactional
    public SalesPaymentResponses.VehicleHoldResponse createVehicleHold(SalesPaymentRequests.CreateVehicleHold req) {
        String lockKey = "carnova:lock:vehicle-hold:" + req.vehicleId();
        String lockToken = redisLockService.tryLock(lockKey, Duration.ofSeconds(holdLockTtlSeconds));
        if (lockToken == null) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Xe #" + req.vehicleId() + " đang được xử lý giữ chỗ bởi yêu cầu khác (Redis Lock). Vui lòng thử lại!");
        }

        try {
            if (vehicleHoldRepository.existsByVehicleIdAndStatus(req.vehicleId(), VehicleHold.Status.ACTIVE)) {
                throw new ResponseStatusException(HttpStatus.CONFLICT,
                        "Xe #" + req.vehicleId() + " hiện đã có lượt giữ chỗ đang hiệu lực.");
            }

            LocalDateTime expiresAt;
            if (req.holdMinutes() != null) {
                expiresAt = LocalDateTime.now().plusMinutes(req.holdMinutes());
            } else {
                int hours = req.holdHours() != null ? req.holdHours() : defaultHoldHours;
                expiresAt = LocalDateTime.now().plusHours(hours);
            }

            String holdCode = "HOLD-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase(Locale.ROOT);
            VehicleHold saved = vehicleHoldRepository.save(new VehicleHold(
                    req.vehicleId(),
                    req.customerUserId(),
                    req.salesUserId(),
                    holdCode,
                    req.depositRequired(),
                    req.holdReason(),
                    expiresAt
            ));
            log.info(">>> [VEHICLE-HOLD] Đã khóa Redis & tạo giữ xe {} cho vehicleId={} (hết hạn lúc {})",
                    holdCode, req.vehicleId(), expiresAt);
            return toVehicleHold(saved);
        } finally {
            redisLockService.unlock(lockKey, lockToken);
        }
    }

    @Transactional
    public SalesPaymentResponses.VehicleHoldResponse releaseVehicleHold(Long id) {
        VehicleHold hold = vehicleHoldRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy lượt giữ xe #" + id));
        if (hold.getStatus() != VehicleHold.Status.ACTIVE) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Chỉ có thể nhả lượt giữ xe đang ở trạng thái ACTIVE (hiện tại: " + hold.getStatus() + ").");
        }
        hold.setStatus(VehicleHold.Status.RELEASED);
        return toVehicleHold(vehicleHoldRepository.save(hold));
    }

    @Transactional
    public SalesPaymentResponses.ExpireHoldsResponse expireOverdueHolds() {
        List<VehicleHold> overdue = vehicleHoldRepository.findByStatusAndExpiresAtBefore(
                VehicleHold.Status.ACTIVE, LocalDateTime.now()
        );
        List<String> codes = new ArrayList<>();
        for (VehicleHold hold : overdue) {
            hold.setStatus(VehicleHold.Status.EXPIRED);
            codes.add(hold.getHoldCode());
        }
        if (!overdue.isEmpty()) {
            vehicleHoldRepository.saveAll(overdue);
            log.info(">>> [HOLD-SCHEDULER] Tự động nhả {} lượt giữ xe quá hạn: {}", codes.size(), codes);
        }
        return new SalesPaymentResponses.ExpireHoldsResponse(codes.size(), codes);
    }

    // ==================== 5-9. ORDERS, HANDOVERS, PAYMENTS, INVOICES, REFUNDS ====================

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

    public List<SalesPaymentResponses.HandoverResponse> listHandovers() {
        return handoverRepository.findAll().stream().map(SalesPaymentService::toHandover).toList();
    }

    public List<SalesPaymentResponses.PaymentResponse> listPayments(Long orderId) {
        List<Payment> rows = orderId == null ? paymentRepository.findAll() : paymentRepository.findByOrderId(orderId);
        return rows.stream().map(SalesPaymentService::toPayment).toList();
    }

    public SalesPaymentResponses.PaymentResponse getPayment(Long id) {
        return toPayment(paymentRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy giao dịch thanh toán #" + id)));
    }

    public List<SalesPaymentResponses.InvoiceResponse> listInvoices(Long orderId) {
        List<Invoice> rows = orderId == null ? invoiceRepository.findAll() : invoiceRepository.findByOrderId(orderId);
        return rows.stream().map(SalesPaymentService::toInvoice).toList();
    }

    public SalesPaymentResponses.InvoiceResponse getInvoice(Long id) {
        return toInvoice(invoiceRepository.findById(id)
                .orElseThrow(() -> notFound("Không tìm thấy hóa đơn #" + id)));
    }

    public List<SalesPaymentResponses.RefundResponse> listRefunds(Long paymentId) {
        List<Refund> rows = paymentId == null ? refundRepository.findAll() : refundRepository.findByPaymentId(paymentId);
        return rows.stream().map(SalesPaymentService::toRefund).toList();
    }

    // ==================== HELPERS & MAPPERS ====================

    private static ResponseStatusException notFound(String message) {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, message);
    }

    private static ResponseStatusException badRequest(String message) {
        return new ResponseStatusException(HttpStatus.BAD_REQUEST, message);
    }

    private static SalesPaymentResponses.PromotionCalculationResponse ineligible(
            Promotion promo, BigDecimal orderAmount, String reason) {
        return new SalesPaymentResponses.PromotionCalculationResponse(
                promo.getCode(),
                promo.getName(),
                promo.getDiscountType(),
                orderAmount,
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                orderAmount,
                false,
                reason
        );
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
