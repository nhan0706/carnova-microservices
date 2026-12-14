package com.example.salespaymentservice.repository;

import com.example.salespaymentservice.model.TestDriveBooking;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;

public interface TestDriveBookingRepository extends JpaRepository<TestDriveBooking, Long> {
    List<TestDriveBooking> findByBranchId(Long branchId);

    boolean existsByBranchIdAndTrimIdAndScheduledAtAndStatusIn(
            Long branchId,
            Long trimId,
            LocalDateTime scheduledAt,
            Collection<TestDriveBooking.Status> statuses
    );
}
