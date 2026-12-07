package com.example.vehicleservice.model;

import jakarta.persistence.*;

@Entity
@Table(name = "car_models")
public class CarModel {
    public enum BodyType {
        SEDAN, SUV, CUV, HATCHBACK, MPV, PICKUP, COUPE, CONVERTIBLE
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "brand_id", nullable = false)
    private Brand brand;

    @Column(nullable = false, length = 120)
    private String name;

    @Column(nullable = false, unique = true, length = 150)
    private String slug;

    @Enumerated(EnumType.STRING)
    @Column(name = "body_type", nullable = false)
    private BodyType bodyType;

    @Column(length = 50)
    private String segment;

    @Column(columnDefinition = "text")
    private String description;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    protected CarModel() {
    }

    public CarModel(Brand brand, String name, String slug, BodyType bodyType, String segment, String description) {
        this.brand = brand;
        this.name = name;
        this.slug = slug;
        this.bodyType = bodyType;
        this.segment = segment;
        this.description = description;
    }

    public Long getId() { return id; }
    public Brand getBrand() { return brand; }
    public String getName() { return name; }
    public String getSlug() { return slug; }
    public BodyType getBodyType() { return bodyType; }
    public String getSegment() { return segment; }
    public String getDescription() { return description; }
    public boolean isActive() { return active; }
}
