# CarNova Vehicle Service · Tuần 1

Dịch vụ Java 21 dùng Spring Boot và Spring Data JPA. Cấu trúc package gồm `controller`, `dto`, `model`, `repository` và `service`.

## Chạy với XAMPP

1. Mở XAMPP Control Panel và bấm **Start** ở dòng **MySQL**. Bản XAMPP này chạy MariaDB ở cổng `3306`.
2. Nếu chưa có dữ liệu CarNova, khởi động thêm Apache rồi import `../carnova_vehicle.sql` ở [phpMyAdmin](http://localhost/phpmyadmin/). File tự tạo database `carnova_vehicle`.
3. Mở PowerShell tại thư mục project và chạy `mvn spring-boot:run`. Cấu hình mặc định là `jdbc:mariadb://127.0.0.1:3306/carnova_vehicle` với tài khoản `root` và mật khẩu trống. Nếu máy dùng tài khoản hoặc cổng khác, đặt `VEHICLE_DB_URL`, `VEHICLE_DB_USERNAME` và `VEHICLE_DB_PASSWORD` tương ứng.

Nếu trước đây đã đặt `VEHICLE_DB_URL` thành URL MySQL trong PowerShell, hãy xóa biến đó bằng `Remove-Item Env:VEHICLE_DB_URL -ErrorAction SilentlyContinue` để dùng lại cấu hình mặc định của XAMPP.

## Chạy với MySQL Server riêng

Khi dùng MySQL Server cho bản nộp, import cùng file SQL vào máy chủ MySQL rồi đặt URL với giao thức JDBC của MySQL. Hai driver JDBC đã có trong Maven.

```powershell
$env:VEHICLE_DB_URL = 'jdbc:mysql://127.0.0.1:3306/carnova_vehicle'
$env:VEHICLE_DB_USERNAME = 'root'
# Đặt VEHICLE_DB_PASSWORD theo tài khoản MySQL.
mvn spring-boot:run
```

Cổng HTTP mặc định là `8084`. Có thể đặt `VEHICLE_PORT` để đổi cổng. Hibernate dùng `ddl-auto=validate` để kiểm tra cấu trúc bảng khi khởi động.

## API tuần 1

| Tài nguyên | Đọc danh sách | Xem chi tiết | Tạo mới |
|---|---|---|---|
| Hãng xe | `GET /api/brands` | `GET /api/brands/{id}` | `POST /api/brands` |
| Dòng xe | `GET /api/models?brandId=1` | `GET /api/models/{id}` | `POST /api/models` |
| Phiên bản | `GET /api/trims?modelId=1` | `GET /api/trims/{id}` | `POST /api/trims` |
| Chi nhánh | `GET /api/branches` | `GET /api/branches/{id}` | `POST /api/branches` |

Có thể bỏ `brandId` và `modelId` để lấy toàn bộ danh sách tương ứng. Các API chi nhánh chỉ trả bản ghi chưa xóa. Ở tuần 1, `managerUserId` là ID tham chiếu tùy chọn. Phần xác thực và phân quyền nằm trong mốc tích hợp Identity.

### Thử luồng hãng → dòng → phiên bản

```powershell
$baseUrl = 'http://localhost:8084/api'
Invoke-RestMethod "$baseUrl/brands"
$brand = Invoke-RestMethod "$baseUrl/brands" -Method Post -ContentType 'application/json' -Body (@{
    name = 'CarNova Demo'
    slug = 'carnova-demo'
} | ConvertTo-Json)
$model = Invoke-RestMethod "$baseUrl/models" -Method Post -ContentType 'application/json' -Body (@{
    brandId = $brand.id
    name = 'Demo SUV'
    slug = 'carnova-demo-suv'
    bodyType = 'SUV'
} | ConvertTo-Json)
$trim = Invoke-RestMethod "$baseUrl/trims" -Method Post -ContentType 'application/json' -Body (@{
    modelId = $model.id
    name = 'Demo SUV Standard'
    slug = 'carnova-demo-suv-standard'
    modelYear = 2026
    msrpPrice = 850000000
    specifications = @{ airbags = 6 }
} | ConvertTo-Json)
Invoke-RestMethod "$baseUrl/trims/$($trim.id)"
```

Tạo mới thành công trả `201 Created`. Dữ liệu đầu vào sai trả `400`, ID không tồn tại trả `404` và slug hoặc mã chi nhánh trùng trả `409`. Khi thử tạo lại, hãy dùng slug mới.
