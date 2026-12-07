package com.example.salespaymentservice.client;

import com.example.salespaymentservice.dto.ExternalDtos;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "identity-service", url = "${identity.service.url}")
public interface IdentityFeignClient {

    @GetMapping("/api/users/{id}")
    ExternalDtos.UserSummary getUser(@PathVariable("id") Long id);

    @GetMapping("/api/membership-tiers/{id}")
    ExternalDtos.MembershipTierSummary getMembershipTier(@PathVariable("id") Long id);
}
