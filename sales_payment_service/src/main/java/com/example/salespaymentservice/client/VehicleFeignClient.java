package com.example.salespaymentservice.client;

import com.example.salespaymentservice.dto.ExternalDtos;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;

@FeignClient(name = "vehicle-service", url = "${vehicle.service.url}")
public interface VehicleFeignClient {

    // Đã có sẵn trong vehicle_service Tuần 1 của Kiệt
    @GetMapping("/api/branches/{id}")
    ExternalDtos.BranchSummary getBranch(@PathVariable("id") Long id);

    @GetMapping("/api/trims/{id}")
    ExternalDtos.TrimSummary getTrim(@PathVariable("id") Long id);

    // Sẽ ghép với vehicle_service ở Tuần 2-3 theo API_CONTRACT.md
    @GetMapping("/api/vehicles/{id}")
    ExternalDtos.VehicleSummary getVehicle(@PathVariable("id") Long id);

    @PatchMapping("/api/vehicles/{id}/status")
    ExternalDtos.VehicleSummary updateVehicleStatus(@PathVariable("id") Long id,
                                                    @RequestBody ExternalDtos.VehicleStatusUpdate request);

    @GetMapping("/api/listings/{id}")
    ExternalDtos.ListingSummary getListing(@PathVariable("id") Long id);
}
