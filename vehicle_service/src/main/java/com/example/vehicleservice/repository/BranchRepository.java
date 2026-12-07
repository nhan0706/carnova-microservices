package com.example.vehicleservice.repository;

import com.example.vehicleservice.model.Branch;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface BranchRepository extends JpaRepository<Branch, Long> {
    List<Branch> findAllByDeletedAtIsNull(Sort sort);

    Optional<Branch> findByIdAndDeletedAtIsNull(Long id);
}
