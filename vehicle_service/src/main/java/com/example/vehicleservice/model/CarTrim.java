package com.example.vehicleservice.model;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.databind.JsonNode;
import jakarta.persistence.*;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.math.BigDecimal;

@Entity
@Table(name = "car_trims")
public class CarTrim {
    public enum FuelType { GASOLINE, DIESEL, HYBRID, PHEV, ELECTRIC }
    public enum Transmission { AT, MT, CVT, DCT, SINGLE_SPEED }
    public enum Drivetrain { FWD, RWD, AWD, @JsonProperty("4WD") FOUR_WD }

    @Converter
    public static class DrivetrainConverter implements AttributeConverter<Drivetrain, String> {
        @Override
        public String convertToDatabaseColumn(Drivetrain drivetrain) {
            return drivetrain == Drivetrain.FOUR_WD ? "4WD" : drivetrain.name();
        }

        @Override
        public Drivetrain convertToEntityAttribute(String value) {
            return "4WD".equals(value) ? Drivetrain.FOUR_WD : Drivetrain.valueOf(value);
        }
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "model_id", nullable = false)
    private CarModel model;

    @Column(nullable = false, length = 150)
    private String name;

    @Column(nullable = false, unique = true, length = 180)
    private String slug;

    @Column(name = "model_year", nullable = false, columnDefinition = "smallint unsigned")
    private int modelYear;

    @Column(name = "msrp_price", nullable = false, precision = 18, scale = 2)
    private BigDecimal msrpPrice;

    @Enumerated(EnumType.STRING)
    @Column(name = "fuel_type", nullable = false)
    private FuelType fuelType;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Transmission transmission;

    @Convert(converter = DrivetrainConverter.class)
    @Column(nullable = false, columnDefinition = "enum('FWD','RWD','AWD','4WD')")
    private Drivetrain drivetrain;

    @Column(name = "engine_capacity", length = 50)
    private String engineCapacity;

    @Column(columnDefinition = "smallint unsigned")
    private Integer horsepower;

    @Column(name = "torque_nm", columnDefinition = "smallint unsigned")
    private Integer torqueNm;

    @Column(name = "seating_capacity", nullable = false, columnDefinition = "tinyint unsigned")
    private int seatingCapacity;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(columnDefinition = "longtext")
    private JsonNode specifications;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    protected CarTrim() {
    }

    public CarTrim(CarModel model, String name, String slug, int modelYear, BigDecimal msrpPrice,
                   FuelType fuelType, Transmission transmission, Drivetrain drivetrain,
                   String engineCapacity, Integer horsepower, Integer torqueNm,
                   int seatingCapacity, JsonNode specifications) {
        this.model = model;
        this.name = name;
        this.slug = slug;
        this.modelYear = modelYear;
        this.msrpPrice = msrpPrice;
        this.fuelType = fuelType;
        this.transmission = transmission;
        this.drivetrain = drivetrain;
        this.engineCapacity = engineCapacity;
        this.horsepower = horsepower;
        this.torqueNm = torqueNm;
        this.seatingCapacity = seatingCapacity;
        this.specifications = specifications;
    }

    public Long getId() { return id; }
    public CarModel getModel() { return model; }
    public String getName() { return name; }
    public String getSlug() { return slug; }
    public int getModelYear() { return modelYear; }
    public BigDecimal getMsrpPrice() { return msrpPrice; }
    public FuelType getFuelType() { return fuelType; }
    public Transmission getTransmission() { return transmission; }
    public Drivetrain getDrivetrain() { return drivetrain; }
    public String getEngineCapacity() { return engineCapacity; }
    public Integer getHorsepower() { return horsepower; }
    public Integer getTorqueNm() { return torqueNm; }
    public int getSeatingCapacity() { return seatingCapacity; }
    public JsonNode getSpecifications() { return specifications; }
    public boolean isActive() { return active; }
}
