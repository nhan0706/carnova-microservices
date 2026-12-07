package com.example.salespaymentservice.dto;

import com.example.salespaymentservice.model.Inquiry;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

public final class SalesPaymentRequests {
    private SalesPaymentRequests() {
    }

    public record CreateInquiry(
            @Positive Long listingId,
            @Positive Long customerUserId,
            @NotBlank @Size(max = 150) String fullName,
            @NotBlank @Size(max = 20) String phone,
            @Email @Size(max = 150) String email,
            Inquiry.InquiryType inquiryType,
            String message
    ) {}
}
