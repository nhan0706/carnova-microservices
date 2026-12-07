package com.example.salespaymentservice.repository;

import com.example.salespaymentservice.model.Inquiry;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface InquiryRepository extends JpaRepository<Inquiry, Long> {
    List<Inquiry> findByStatus(Inquiry.Status status);
}
