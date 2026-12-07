# CarNova Microservices — API Contract & Quy Ước Chung Nhóm

Tài liệu này chốt quy ước kỹ thuật và các API giao tiếp giữa **3 dịch vụ nghiệp vụ** của hệ thống CarNova (dựa theo codebase thực tế `vehicle_service` của Kiệt và 3 file SQL `carnova_identity.sql`, `carnova_vehicle.sql`, `carnova_sales_payment.sql`).

---

## 1. Quy ước kỹ thuật chung (Đồng bộ theo `vehicle_service`)

| Hạng mục | Quy ước thống nhất |
| :--- | :--- |
| **Stack** | Java 21, Spring Boot `3.3.5`, Spring Data JPA (`ddl-auto=validate`), DTO dùng Java `record` |
| **Database** | MariaDB (XAMPP) / MySQL Server — mỗi service 1 database riêng |
| **JSON Naming** | `camelCase` (VD: `customerUserId`, `vehicleId`, `baseSalePrice`) |
| **Format lỗi** | RFC 7807 `ProblemDetail` (`spring.mvc.problemdetails.enabled=true`) |
| **HTTP Status** | `200 OK`, `201 Created`, `400 Bad Request`, `401/403 Auth`, `404 Not Found`, `409 Conflict`, `503 Service Unavailable` |
| **Header từ Gateway** | `X-User-Id`, `X-User-Roles` (sau khi Gateway xác thực JWT ở Tuần 4) |

### Bảng phân bổ Port & Tên Service trên Eureka

| Service (`spring.application.name`) | Port mặc định | Database | Người phụ trách |
| :--- | :---: | :--- | :--- |
| `eureka-server` | `8761` | — | Chung |
| `api-gateway` | `8080` | — | Chung |
| `identity-service` | `8081` | `carnova_identity` | Identity Team |
| `sales-payment-service` | `8082` | `carnova_sales_payment` | Nhân |
| `vehicle-service` | `8084` *(đã code)* | `carnova_vehicle` | Kiệt |

---

## 2. API `sales-payment-service` gọi sang `vehicle-service` (`:8084`)

### 2.1. Đã có sẵn trong `vehicle_service` (Tuần 1 — Kiệt đã làm)
Dùng trực tiếp cho `test_drive_bookings` (`trim_id`, `branch_id`) và `handovers` (`branch_id`):

- `GET /api/trims/{id}` → trả về `CatalogResponses.CarTrim` (`id, modelId, name, modelYear, msrpPrice, active, ...`)
- `GET /api/branches/{id}` → trả về `CatalogResponses.Branch` (`id, code, name, phone, address, district, city, active, ...`)

### 2.2. Cần Kiệt bổ sung ở Tuần 2–3 để ghép với Sales & Payment

| Method | Endpoint | Mục đích gọi từ `sales-payment-service` |
| :---: | :--- | :--- |
| `GET` | `/api/vehicles/{id}` | Kiểm tra xe tồn tại, lấy `vin`, `baseSalePrice`, `status`, `branchId`, `trimId` khi giữ xe (`vehicle_holds`), đặt lịch lái thử và tạo đơn (`orders`). |
| `PATCH` | `/api/vehicles/{id}/status` | Đổi trạng thái xe khi giữ xe / chốt đơn / hủy đơn hoặc hết hạn giữ xe. |
| `GET` | `/api/listings/{id}` | Kiểm tra bài đăng hợp lệ khi tạo tư vấn (`inquiries.listing_id`) hoặc giỏ hàng (`cart_items.listing_id`). |

**JSON Response đề xuất cho `GET /api/vehicles/{id}`:**
```json
{
  "id": 61,
  "trimId": 12,
  "branchId": 1,
  "vin": "RLH12345678900061",
  "conditionType": "NEW",
  "manufactureYear": 2026,
  "exteriorColor": "Trắng Ngọc Trai",
  "baseSalePrice": 569000000.00,
  "status": "LISTED"
}
```
*(Giá trị `status` khớp đúng ENUM trong `carnova_vehicle.sql`: `IN_STOCK`, `LISTED`, `RESERVED`, `SOLD`, `MAINTENANCE`, `TRANSFERRING`)*

**JSON Request cho `PATCH /api/vehicles/{id}/status`:**
```json
{
  "status": "RESERVED"
}
```
*(Gợi ý: khi `vehicles.status` đổi sang `RESERVED` hoặc `SOLD`, `vehicle-service` tự đồng bộ `listings.status` tương ứng).*

**JSON Response đề xuất cho `GET /api/listings/{id}`:**
```json
{
  "id": 2,
  "vehicleId": 62,
  "title": "Honda City RS 2026",
  "listedPrice": 569000000.00,
  "promotionalPrice": 555000000.00,
  "estimatedOnRoadPrice": 647000000.00,
  "status": "PUBLISHED"
}
```

---

## 3. API `sales-payment-service` gọi sang `identity-service` (`:8081`)

Dùng để xác minh `customer_user_id`, `sales_user_id`, `staff_user_id`, lưu `buyer_snapshot` vào `orders` và tính ưu đãi `promotion_tiers` theo hạng thành viên:

| Method | Endpoint | Mục đích |
| :---: | :--- | :--- |
| `GET` | `/api/users/{id}` | Lấy thông tin người dùng + hạng thành viên + danh sách role |
| `GET` | `/api/membership-tiers/{id}` | Xác minh `membership_tier_id` khi cấu hình `promotion_tiers` |

**JSON Response đề xuất cho `GET /api/users/{id}`:**
```json
{
  "id": 21,
  "fullName": "Phan Ngọc Tuấn",
  "email": "khachhang01@gmail.com",
  "phone": "0910000021",
  "identityNumber": "079200000021",
  "address": "128 Nguyễn Huệ, Quận 1",
  "city": "TP. Hồ Chí Minh",
  "loyaltyPoints": 1500,
  "status": "ACTIVE",
  "membershipTierId": 4,
  "membershipTierCode": "ULVIP",
  "membershipTierDiscountPercent": 3.00,
  "roles": ["CUSTOMER"]
}
```

---

## 4. API `sales-payment-service` (`:8082`) cung cấp cho Frontend

| Nhóm nghiệp vụ | Endpoints chính |
| :--- | :--- |
| **Tư vấn (`inquiries`)** | `POST /api/inquiries`, `GET /api/inquiries`, `PATCH /api/inquiries/{id}/assign`, `PATCH /api/inquiries/{id}/status` |
| **Lái thử (`test_drive_bookings`)** | `POST /api/test-drives`, `GET /api/test-drives`, `GET /api/test-drives/{id}`, `PATCH /api/test-drives/{id}/status` |
| **Khuyến mãi (`promotions`)** | `GET /api/promotions`, `POST /api/promotions`, `POST /api/promotions/calculate` |
| **Giữ xe (`vehicle_holds`)** | `POST /api/vehicle-holds`, `GET /api/vehicle-holds/{id}`, `PATCH /api/vehicle-holds/{id}/release` |
| **Đơn hàng (`orders`)** | `POST /api/orders`, `GET /api/orders`, `GET /api/orders/{id}`, `PATCH /api/orders/{id}/status` |
| **Bàn giao (`handovers`)** | `POST /api/handovers`, `GET /api/handovers/{id}`, `PATCH /api/handovers/{id}/complete` |
| **Thanh toán (`payments`)** | `POST /api/payments`, `GET /api/payments?orderId=...`, `POST /api/payments/vnpay/create`, `GET /api/payments/vnpay/ipn` |
| **Hóa đơn (`invoices`)** | `GET /api/invoices?orderId=...`, `GET /api/invoices/{id}`, `POST /api/invoices` |
| **Hoàn tiền (`refunds`)** | `POST /api/refunds`, `GET /api/refunds`, `PATCH /api/refunds/{id}/status` |

---

## 5. Quy ước Event bất đồng bộ qua RabbitMQ (Tuần 4)

- **Exchange:** `carnova.events` (type: `topic`)
- **Dead Letter Exchange:** `carnova.dlx`

| Routing Key | Producer → Consumer | Payload tối thiểu | Hành động bên nhận |
| :--- | :--- | :--- | :--- |
| `vehicle.reserved` | `sales-payment` → `vehicle` | `{ "vehicleId": 61, "holdId": 1, "orderId": null }` | Đổi `vehicles.status = RESERVED`, `listings.status = RESERVED` |
| `vehicle.sold` | `sales-payment` → `vehicle` | `{ "vehicleId": 61, "orderId": 1 }` | Đổi `vehicles.status = SOLD`, `listings.status = SOLD` |
| `vehicle.released` | `sales-payment` → `vehicle` | `{ "vehicleId": 61, "reason": "HOLD_EXPIRED / ORDER_CANCELLED" }` | Mở bán lại `vehicles.status = LISTED`, `listings.status = PUBLISHED` |
| `order.completed` | `sales-payment` → `identity` | `{ "orderId": 1, "customerUserId": 21, "totalAmount": 657900000 }` | Cộng `loyalty_points` & xét nâng hạng thành viên |
