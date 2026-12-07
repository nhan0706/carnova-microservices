package com.example.vehicleservice.service;

import com.example.vehicleservice.dto.CatalogRequests;
import com.example.vehicleservice.dto.CatalogResponses;
import com.example.vehicleservice.model.Brand;
import com.example.vehicleservice.model.Branch;
import com.example.vehicleservice.model.CarModel;
import com.example.vehicleservice.model.CarTrim;
import com.example.vehicleservice.repository.BrandRepository;
import com.example.vehicleservice.repository.BranchRepository;
import com.example.vehicleservice.repository.CarModelRepository;
import com.example.vehicleservice.repository.CarTrimRepository;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Objects;

@Service
@Transactional(readOnly = true)
public class CatalogService {
    private static final Sort BY_NAME = Sort.by("name", "id");
    private static final String DEFAULT_OPENING_HOURS = "08:00 - 20:00 (T2 - CN)";

    private final BrandRepository brands;
    private final CarModelRepository models;
    private final CarTrimRepository trims;
    private final BranchRepository branches;

    public CatalogService(BrandRepository brands, CarModelRepository models,
                          CarTrimRepository trims, BranchRepository branches) {
        this.brands = brands;
        this.models = models;
        this.trims = trims;
        this.branches = branches;
    }

    public List<CatalogResponses.Brand> listBrands() {
        return brands.findAll(BY_NAME).stream().map(CatalogService::toResponse).toList();
    }

    public CatalogResponses.Brand getBrand(Long id) {
        return toResponse(requireBrand(id));
    }

    @Transactional
    public CatalogResponses.Brand createBrand(CatalogRequests.Brand request) {
        Brand brand = new Brand(request.name().strip(), request.slug(), request.country(),
                request.logoUrl(), request.description());
        return toResponse(brands.save(brand));
    }

    public List<CatalogResponses.CarModel> listModels(Long brandId) {
        List<CarModel> results = brandId == null ? models.findAll(BY_NAME) : models.findAllByBrand_Id(brandId, BY_NAME);
        return results.stream().map(CatalogService::toResponse).toList();
    }

    public CatalogResponses.CarModel getModel(Long id) {
        return toResponse(requireModel(id));
    }

    @Transactional
    public CatalogResponses.CarModel createModel(CatalogRequests.CarModel request) {
        CarModel model = new CarModel(requireBrand(request.brandId()), request.name().strip(), request.slug(),
                request.bodyType(), request.segment(), request.description());
        return toResponse(models.save(model));
    }

    public List<CatalogResponses.CarTrim> listTrims(Long modelId) {
        List<CarTrim> results = modelId == null ? trims.findAll(BY_NAME) : trims.findAllByModel_Id(modelId, BY_NAME);
        return results.stream().map(CatalogService::toResponse).toList();
    }

    public CatalogResponses.CarTrim getTrim(Long id) {
        return trims.findById(id).map(CatalogService::toResponse)
                .orElseThrow(() -> notFound("phiên bản xe", id));
    }

    @Transactional
    public CatalogResponses.CarTrim createTrim(CatalogRequests.CarTrim request) {
        CarTrim trim = new CarTrim(requireModel(request.modelId()), request.name().strip(), request.slug(),
                request.modelYear(), request.msrpPrice(),
                Objects.requireNonNullElse(request.fuelType(), CarTrim.FuelType.GASOLINE),
                Objects.requireNonNullElse(request.transmission(), CarTrim.Transmission.AT),
                Objects.requireNonNullElse(request.drivetrain(), CarTrim.Drivetrain.FWD),
                request.engineCapacity(), request.horsepower(), request.torqueNm(),
                Objects.requireNonNullElse(request.seatingCapacity(), 5), request.specifications());
        return toResponse(trims.save(trim));
    }

    public List<CatalogResponses.Branch> listBranches() {
        return branches.findAllByDeletedAtIsNull(BY_NAME).stream().map(CatalogService::toResponse).toList();
    }

    public CatalogResponses.Branch getBranch(Long id) {
        return branches.findByIdAndDeletedAtIsNull(id).map(CatalogService::toResponse)
                .orElseThrow(() -> notFound("chi nhánh", id));
    }

    @Transactional
    public CatalogResponses.Branch createBranch(CatalogRequests.Branch request) {
        Branch branch = new Branch(request.managerUserId(), request.code().strip(), request.name().strip(),
                request.slug(), request.phone().strip(), request.email(), request.address().strip(),
                request.district(), request.city().strip(), request.latitude(), request.longitude(),
                Objects.requireNonNullElse(request.openingHours(), DEFAULT_OPENING_HOURS));
        return toResponse(branches.save(branch));
    }

    private Brand requireBrand(Long id) {
        return brands.findById(id).orElseThrow(() -> notFound("hãng xe", id));
    }

    private CarModel requireModel(Long id) {
        return models.findById(id).orElseThrow(() -> notFound("dòng xe", id));
    }

    private static ResponseStatusException notFound(String resource, Long id) {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, "Không tìm thấy " + resource + " với ID " + id);
    }

    private static CatalogResponses.Brand toResponse(Brand brand) {
        return new CatalogResponses.Brand(brand.getId(), brand.getName(), brand.getSlug(), brand.getCountry(),
                brand.getLogoUrl(), brand.getDescription(), brand.isActive());
    }

    private static CatalogResponses.CarModel toResponse(CarModel model) {
        return new CatalogResponses.CarModel(model.getId(), model.getBrand().getId(), model.getName(),
                model.getSlug(), model.getBodyType(), model.getSegment(), model.getDescription(), model.isActive());
    }

    private static CatalogResponses.CarTrim toResponse(CarTrim trim) {
        return new CatalogResponses.CarTrim(trim.getId(), trim.getModel().getId(), trim.getName(),
                trim.getSlug(), trim.getModelYear(), trim.getMsrpPrice(), trim.getFuelType(),
                trim.getTransmission(), trim.getDrivetrain(), trim.getEngineCapacity(),
                trim.getHorsepower(), trim.getTorqueNm(), trim.getSeatingCapacity(),
                trim.getSpecifications(), trim.isActive());
    }

    private static CatalogResponses.Branch toResponse(Branch branch) {
        return new CatalogResponses.Branch(branch.getId(), branch.getManagerUserId(), branch.getCode(),
                branch.getName(), branch.getSlug(), branch.getPhone(), branch.getEmail(), branch.getAddress(),
                branch.getDistrict(), branch.getCity(), branch.getLatitude(), branch.getLongitude(),
                branch.getOpeningHours(), branch.isActive());
    }
}
