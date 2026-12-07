package com.example.salespaymentservice.model;

import jakarta.persistence.*;

import java.time.Instant;

@Entity
@Table(name = "inquiries")
public class Inquiry {
    public enum InquiryType { PRICE_QUOTE, INSTALLMENT_ADVICE, TRADE_IN, GENERAL }
    public enum Status { NEW, CONTACTED, QUALIFIED, CLOSED_WON, CLOSED_LOST }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "listing_id")
    private Long listingId;

    @Column(name = "customer_user_id")
    private Long customerUserId;

    @Column(name = "assigned_staff_id")
    private Long assignedStaffId;

    @Column(name = "full_name", nullable = false, length = 150)
    private String fullName;

    @Column(nullable = false, length = 20)
    private String phone;

    @Column(length = 150)
    private String email;

    @Enumerated(EnumType.STRING)
    @Column(name = "inquiry_type", nullable = false,
            columnDefinition = "enum('PRICE_QUOTE','INSTALLMENT_ADVICE','TRADE_IN','GENERAL')")
    private InquiryType inquiryType = InquiryType.PRICE_QUOTE;

    @Column(columnDefinition = "text")
    private String message;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false,
            columnDefinition = "enum('NEW','CONTACTED','QUALIFIED','CLOSED_WON','CLOSED_LOST')")
    private Status status = Status.NEW;

    @Column(name = "staff_reply_notes", columnDefinition = "text")
    private String staffReplyNotes;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false, insertable = false, updatable = false)
    private Instant updatedAt;

    protected Inquiry() {
    }

    public Inquiry(Long listingId, Long customerUserId, String fullName, String phone, String email,
                   InquiryType inquiryType, String message) {
        this.listingId = listingId;
        this.customerUserId = customerUserId;
        this.fullName = fullName;
        this.phone = phone;
        this.email = email;
        this.inquiryType = inquiryType != null ? inquiryType : InquiryType.PRICE_QUOTE;
        this.message = message;
        this.status = Status.NEW;
    }

    public Long getId() { return id; }
    public Long getListingId() { return listingId; }
    public Long getCustomerUserId() { return customerUserId; }
    public Long getAssignedStaffId() { return assignedStaffId; }
    public void setAssignedStaffId(Long assignedStaffId) { this.assignedStaffId = assignedStaffId; }
    public String getFullName() { return fullName; }
    public String getPhone() { return phone; }
    public String getEmail() { return email; }
    public InquiryType getInquiryType() { return inquiryType; }
    public String getMessage() { return message; }
    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }
    public String getStaffReplyNotes() { return staffReplyNotes; }
    public void setStaffReplyNotes(String staffReplyNotes) { this.staffReplyNotes = staffReplyNotes; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
