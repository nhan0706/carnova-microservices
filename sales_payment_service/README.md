# CarNova Sales & Payment Service · Tuần 2–3

Dịch vụ Java 21 dùng Spring Boot `3.3.5`, Spring Data JPA, Spring Cloud OpenFeign `4.1`, **Redis 7 (Docker — Cache & Distributed Lock)** và **Spring Scheduling**. Cấu trúc package gồm `client`, `config`, `controller`, `dto`, `model`, `repository`, `service`.

## Chạy với XAMPP + Redis Docker

1. Mở **XAMPP Control Panel** và bấm **Start** ở dòng **MySQL** (MariaDB cổng `3306`).
2. Import file `../carnova_sales_payment.sql` bằng [phpMyAdmin](http://localhost/phpmyadmin/).
3. Khởi động **Redis 7** bằng Docker Compose tại thư mục gốc `đồ án carnova`:
   ```powershell
   docker compose up -d
   ```
4. Build và chạy `sales_payment_service` (cổng `8082`):
   ```powershell
   mvn package -DskipTests
   java -jar target\sales-payment-service-0.0.1-SNAPSHOT.jar
   ```

## Chạy với MySQL Server riêng

```powershell
$env:SALES_PAYMENT_DB_URL = 'jdbc:mysql://127.0.0.1:3306/carnova_sales_payment'
$env:SALES_PAYMENT_DB_USERNAME = 'root'
# Đặt SALES_PAYMENT_DB_PASSWORD nếu có
mvn spring-boot:run
```

## API Tuần 1

| Nhóm | Đọc danh sách | Xem chi tiết | Tạo mới |
| :--- | :--- | :--- | :--- |
| Tư vấn (`inquiries`) | `GET /api/inquiries?status=NEW` | `GET /api/inquiries/{id}` | `POST /api/inquiries` |
| Lái thử (`test_drive_bookings`) | `GET /api/test-drives?branchId=1` | `GET /api/test-drives/{id}` | *(Tuần 2)* |
| Giữ xe (`vehicle_holds`) | `GET /api/vehicle-holds?status=ACTIVE` | — | *(Tuần 2)* |
| Khuyến mãi (`promotions`) | `GET /api/promotions?activeOnly=true` | — | *(Tuần 2)* |
| Đơn hàng (`orders`) | `GET /api/orders?customerUserId=21` | `GET /api/orders/{id}` | *(Tuần 3)* |
| Bàn giao (`handovers`) | `GET /api/handovers` | — | *(Tuần 3)* |
| Thanh toán (`payments`) | `GET /api/payments?orderId=3` | `GET /api/payments/{id}` | *(Tuần 3–4)* |
| Hóa đơn (`invoices`) | `GET /api/invoices?orderId=3` | `GET /api/invoices/{id}` | *(Tuần 3)* |
| Hoàn tiền (`refunds`) | `GET /api/refunds?paymentId=1` | — | *(Tuần 3)* |

## OpenFeign Clients đã dựng sẵn theo `API_CONTRACT.md`
- `VehicleFeignClient` → `http://127.0.0.1:8084` (`GET /api/branches/{id}`, `GET /api/trims/{id}`, `GET /api/vehicles/{id}`, `PATCH /api/vehicles/{id}/status`, `GET /api/listings/{id}`)
- `IdentityFeignClient` → `http://127.0.0.1:8081` (`GET /api/users/{id}`, `GET /api/membership-tiers/{id}`)
