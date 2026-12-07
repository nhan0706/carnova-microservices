package com.example.salespaymentservice.model;

import jakarta.persistence.*;

import java.time.Instant;
import java.time.LocalDateTime;

@Entity
@Table(name = "test_drive_bookings")
public class TestDriveBooking {
    public enum Status { PENDING, CONFIRMED, COMPLETED, CANCELLED, NO_SHOW }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "customer_user_id")
    private Long customerUserId;

    @Column(name = "guest_full_name", length = 150)
    private String guestFullName;

    @Column(name = "guest_phone", length = 20)
    private String guestPhone;

    @Column(name = "sales_user_id")
    private Long salesUserId;

    @Column(name = "trim_id", nullable = false)
    private Long trimId;

    @Column(name = "vehicle_id")
    private Long vehicleId;

    @Column(name = "branch_id", nullable = false)
    private Long branchId;

    @Column(name = "booking_code", nullable = false, unique = true, length = 50)
    private String bookingCode;

    @Column(name = "scheduled_at", nullable = false)
    private LocalDateTime scheduledAt;

    @Column(name = "duration_minutes", nullable = false, columnDefinition = "smallint unsigned")
    private int durationMinutes = 45;

    @Column(name = "driver_license_number", length = 30)
    private String driverLicenseNumber;

    @Column(name = "customer_notes", columnDefinition = "text")
    private String customerNotes;

    @Column(name = "staff_notes", columnDefinition = "text")
    private String staffNotes;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false,
            columnDefinition = "enum('PENDING','CONFIRMED','COMPLETED','CANCELLED','NO_SHOW')")
    private Status status = Status.PENDING;

    @Column(name = "created_at", nullable = false, insertable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false, insertable = false, updatable = false)
    private Instant updatedAt;

    protected TestDriveBooking() {
    }

    public TestDriveBooking(Long customerUserId, String guestFullName, String guestPhone, Long trimId,
                            Long vehicleId, Long branchId, String bookingCode, LocalDateTime scheduledAt,
                            int durationMinutes, String driverLicenseNumber, String customerNotes) {
        this.customerUserId = customerUserId;
        this.guestFullName = guestFullName;
        this.guestPhone = guestPhone;
        this.trimId = trimId;
        this.vehicleId = vehicleId;
        this.branchId = branchId;
        this.bookingCode = bookingCode;
        this.scheduledAt = scheduledAt;
        this.durationMinutes = durationMinutes > 0 ? durationMinutes : 45;
        this.driverLicenseNumber = driverLicenseNumber;
        this.customerNotes = customerNotes;
        this.status = Status.PENDING;
    }

    public Long getId() { return id; }
    public Long getCustomerUserId() { return customerUserId; }
    public String getGuestFullName() { return guestFullName; }
    public String getGuestPhone() { return guestPhone; }
    public Long getSalesUserId() { return salesUserId; }
    public void setSalesUserId(Long salesUserId) { this.salesUserId = salesUserId; }
    public Long getTrimId() { return trimId; }
    public Long getVehicleId() { return vehicleId; }
    public void setVehicleId(Long vehicleId) { this.vehicleId = vehicleId; }
    public Long getBranchId() { return branchId; }
    public String getBookingCode() { return bookingCode; }
    public LocalDateTime getScheduledAt() { return scheduledAt; }
    public int getDurationMinutes() { return durationMinutes; }
    public String getDriverLicenseNumber() { return driverLicenseNumber; }
    public String getCustomerNotes() { return customerNotes; }
    public String getStaffNotes() { return staffNotes; }
    public void setStaffNotes(String staffNotes) { this.staffNotes = staffNotes; }
    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
