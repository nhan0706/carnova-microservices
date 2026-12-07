package com.example.vehicleservice.controller;

import com.example.vehicleservice.dto.CatalogRequests;
import com.example.vehicleservice.dto.CatalogResponses;
import com.example.vehicleservice.service.CatalogService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Positive;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api")
public class CatalogController {
    private final CatalogService catalog;

    public CatalogController(CatalogService catalog) {
        this.catalog = catalog;
    }

    @GetMapping("/brands")
    public List<CatalogResponses.Brand> listBrands() {
        return catalog.listBrands();
    }

    @GetMapping("/brands/{id}")
    public CatalogResponses.Brand getBrand(@PathVariable @Positive Long id) {
        return catalog.getBrand(id);
    }

    @PostMapping("/brands")
    public ResponseEntity<CatalogResponses.Brand> createBrand(@Valid @RequestBody CatalogRequests.Brand request) {
        CatalogResponses.Brand saved = catalog.createBrand(request);
        return created("/brands", saved.id(), saved);
    }

    @GetMapping("/models")
    public List<CatalogResponses.CarModel> listModels(@RequestParam(required = false) @Positive Long brandId) {
        return catalog.listModels(brandId);
    }

    @GetMapping("/models/{id}")
    public CatalogResponses.CarModel getModel(@PathVariable @Positive Long id) {
        return catalog.getModel(id);
    }

    @PostMapping("/models")
    public ResponseEntity<CatalogResponses.CarModel> createModel(@Valid @RequestBody CatalogRequests.CarModel request) {
        CatalogResponses.CarModel saved = catalog.createModel(request);
        return created("/models", saved.id(), saved);
    }

    @GetMapping("/trims")
    public List<CatalogResponses.CarTrim> listTrims(@RequestParam(required = false) @Positive Long modelId) {
        return catalog.listTrims(modelId);
    }

    @GetMapping("/trims/{id}")
    public CatalogResponses.CarTrim getTrim(@PathVariable @Positive Long id) {
        return catalog.getTrim(id);
    }

    @PostMapping("/trims")
    public ResponseEntity<CatalogResponses.CarTrim> createTrim(@Valid @RequestBody CatalogRequests.CarTrim request) {
        CatalogResponses.CarTrim saved = catalog.createTrim(request);
        return created("/trims", saved.id(), saved);
    }

    @GetMapping("/branches")
    public List<CatalogResponses.Branch> listBranches() {
        return catalog.listBranches();
    }

    @GetMapping("/branches/{id}")
    public CatalogResponses.Branch getBranch(@PathVariable @Positive Long id) {
        return catalog.getBranch(id);
    }

    @PostMapping("/branches")
    public ResponseEntity<CatalogResponses.Branch> createBranch(@Valid @RequestBody CatalogRequests.Branch request) {
        CatalogResponses.Branch saved = catalog.createBranch(request);
        return created("/branches", saved.id(), saved);
    }

    private static <T> ResponseEntity<T> created(String collection, Long id, T body) {
        return ResponseEntity.created(URI.create("/api" + collection + "/" + id)).body(body);
    }
}
