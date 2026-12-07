package com.example.vehicleservice.model;

import jakarta.persistence.*;

@Entity
@Table(name = "brands")
public class Brand {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String name;

    @Column(nullable = false, unique = true, length = 120)
    private String slug;

    @Column(length = 100)
    private String country;

    @Column(name = "logo_url", length = 500)
    private String logoUrl;

    @Column(columnDefinition = "text")
    private String description;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    protected Brand() {
    }

    public Brand(String name, String slug, String country, String logoUrl, String description) {
        this.name = name;
        this.slug = slug;
        this.country = country;
        this.logoUrl = logoUrl;
        this.description = description;
    }

    public Long getId() { return id; }
    public String getName() { return name; }
    public String getSlug() { return slug; }
    public String getCountry() { return country; }
    public String getLogoUrl() { return logoUrl; }
    public String getDescription() { return description; }
    public boolean isActive() { return active; }
}
