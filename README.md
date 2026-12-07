# CarNova — Hệ Thống Kinh Doanh Ô Tô Trực Tuyến (Microservices)

## 1. Cấu trúc thư mục dự án (3 thành viên)

| Thư mục / File | Mô tả | Cổng | Database |
| :--- | :--- | :---: | :--- |
| `identity_service/` *(sắp bổ sung)* | Đăng ký, đăng nhập, JWT, phân quyền, hạng thành viên | `8081` | `carnova_identity` |
| `sales_payment_service/` | Tư vấn, lái thử, giữ xe, khuyến mãi, đơn hàng, bàn giao, thanh toán, hóa đơn, hoàn tiền | `8082` | `carnova_sales_payment` |
| `vehicle_service/` | Hãng, dòng, phiên bản, xe (VIN), kiểm định, chi nhánh, bài đăng, yêu thích | `8084` | `carnova_vehicle` |
| `API_CONTRACT.md` | Quy ước API & Event RabbitMQ chung giữa 3 service | — | — |
| `carnova_*.sql` | 3 file SQL tách sẵn cho MariaDB (XAMPP) / MySQL | — | — |

---

## 2. Quy ước nhánh Git cho 3 người (Tránh xung đột code)

- `main`: Nhánh chính ổn định dùng để ghép hệ thống và demo.
- `feat/identity-service`: Nhánh làm việc của thành viên **Identity Service**.
- `feat/vehicle-service`: Nhánh làm việc của **Kiệt (Vehicle Service)**.
- `feat/sales-payment-service`: Nhánh làm việc của **Nhân (Sales & Payment Service)**.

### Hướng dẫn nhanh cho thành viên mới
```bash
# 1. Clone repo về máy
git clone https://github.com/nhan0706/carnova-microservices.git
cd carnova-microservices

# 2. Chuyển sang nhánh của mình (ví dụ Kiệt)
git checkout feat/vehicle-service

# 3. Code xong thì commit & push lên nhánh của mình
git add .
git commit -m "feat(vehicle): bo sung API vehicles va listings"
git push origin feat/vehicle-service

# 4. Khi ổn định, tạo Pull Request trên GitHub để merge vào main
#    và cập nhật code mới từ main về nhánh mình:
git pull origin main
```
