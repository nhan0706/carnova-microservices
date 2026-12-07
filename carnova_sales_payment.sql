-- CarNova | Tách từ thltw_kiet_nhan_24g (1).sql.
-- Import vào database trống bằng MariaDB.
-- Các tham chiếu liên service vẫn giữ nguyên giá trị ID.
-- carts (`user_id`) -> carnova_identity.users (carts_user_id_foreign)
-- cart_items (`listing_id`) -> carnova_vehicle.listings (cart_items_listing_id_foreign)
-- handovers (`branch_id`) -> carnova_vehicle.branches (fk_handovers_branch)
-- handovers (`staff_user_id`) -> carnova_identity.users (fk_handovers_staff)
-- inquiries (`assigned_staff_id`) -> carnova_identity.users (fk_inquiries_assigned_staff)
-- inquiries (`customer_user_id`) -> carnova_identity.users (fk_inquiries_customer)
-- inquiries (`listing_id`) -> carnova_vehicle.listings (fk_inquiries_listing)
-- orders (`customer_user_id`) -> carnova_identity.users (fk_orders_customer)
-- orders (`sales_user_id`) -> carnova_identity.users (fk_orders_sales)
-- orders (`vehicle_id`) -> carnova_vehicle.vehicles (fk_orders_vehicle)
-- promotion_tiers (`membership_tier_id`) -> carnova_identity.membership_tiers (fk_promotion_tiers_tier)
-- test_drive_bookings (`branch_id`) -> carnova_vehicle.branches (fk_test_drive_branch)
-- test_drive_bookings (`customer_user_id`) -> carnova_identity.users (fk_test_drive_customer)
-- test_drive_bookings (`sales_user_id`) -> carnova_identity.users (fk_test_drive_sales)
-- test_drive_bookings (`trim_id`) -> carnova_vehicle.car_trims (fk_test_drive_trim)
-- test_drive_bookings (`vehicle_id`) -> carnova_vehicle.vehicles (fk_test_drive_vehicle)
-- vehicle_holds (`customer_user_id`) -> carnova_identity.users (fk_vehicle_holds_customer)
-- vehicle_holds (`sales_user_id`) -> carnova_identity.users (fk_vehicle_holds_sales)
-- vehicle_holds (`vehicle_id`) -> carnova_vehicle.vehicles (fk_vehicle_holds_vehicle)
CREATE DATABASE IF NOT EXISTS `carnova_sales_payment` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `carnova_sales_payment`;

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- Cấu trúc bảng

CREATE TABLE `carts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `session_id` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cart_items` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `cart_id` bigint(20) UNSIGNED NOT NULL,
  `listing_id` bigint(20) UNSIGNED NOT NULL,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `price` decimal(18,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `handovers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `branch_id` bigint(20) UNSIGNED NOT NULL,
  `staff_user_id` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Nhân viên phụ trách lễ bàn giao xe',
  `handover_code` varchar(60) NOT NULL,
  `scheduled_at` datetime NOT NULL,
  `handed_over_at` datetime DEFAULT NULL,
  `delivery_address` varchar(300) NOT NULL COMMENT 'Tại Showroom hoặc giao xe tận nhà',
  `odometer_at_handover` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `handover_checklist` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'Danh mục bàn giao: 2 chìa khóa, sổ bảo hành, đăng kiểm, phụ kiện' CHECK (json_valid(`handover_checklist`)),
  `customer_signature_url` varchar(500) DEFAULT NULL,
  `status` enum('SCHEDULED','COMPLETED','RESCHEDULED','CANCELLED') NOT NULL DEFAULT 'SCHEDULED',
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `inquiries` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `listing_id` bigint(20) UNSIGNED DEFAULT NULL,
  `customer_user_id` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Nullable cho khách vãng lai chưa đăng nhập',
  `assigned_staff_id` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Nhân viên Sales tiếp nhận xử lý',
  `full_name` varchar(150) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `email` varchar(150) DEFAULT NULL,
  `inquiry_type` enum('PRICE_QUOTE','INSTALLMENT_ADVICE','TRADE_IN','GENERAL') NOT NULL DEFAULT 'PRICE_QUOTE',
  `message` text DEFAULT NULL,
  `status` enum('NEW','CONTACTED','QUALIFIED','CLOSED_WON','CLOSED_LOST') NOT NULL DEFAULT 'NEW',
  `staff_reply_notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `invoices` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `invoice_number` varchar(60) NOT NULL,
  `tax_code` varchar(30) DEFAULT NULL COMMENT 'Mã số thuế đơn vị/cá nhân mua xe',
  `billing_name` varchar(200) NOT NULL,
  `billing_address` varchar(300) NOT NULL,
  `subtotal_amount` decimal(18,2) NOT NULL,
  `vat_amount` decimal(18,2) NOT NULL DEFAULT 0.00,
  `total_amount` decimal(18,2) NOT NULL,
  `status` enum('DRAFT','ISSUED','PAID','PARTIALLY_PAID','VOIDED') NOT NULL DEFAULT 'ISSUED',
  `issued_at` datetime NOT NULL DEFAULT current_timestamp(),
  `due_at` datetime DEFAULT NULL,
  `pdf_url` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `orders` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `order_code` varchar(50) NOT NULL,
  `vehicle_id` bigint(20) UNSIGNED NOT NULL,
  `vehicle_hold_id` bigint(20) UNSIGNED DEFAULT NULL,
  `customer_user_id` bigint(20) UNSIGNED NOT NULL,
  `sales_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `payment_plan` enum('FULL_CASH','BANK_INSTALLMENT') NOT NULL DEFAULT 'FULL_CASH',
  `vehicle_price` decimal(18,2) NOT NULL COMMENT 'Giá xe thỏa thuận trên hợp đồng',
  `discount_amount` decimal(18,2) NOT NULL DEFAULT 0.00,
  `registration_tax_fee` decimal(18,2) NOT NULL DEFAULT 0.00 COMMENT 'Lệ phí trước bạ',
  `license_plate_fee` decimal(18,2) NOT NULL DEFAULT 0.00 COMMENT 'Phí bấm biển số',
  `insurance_fee` decimal(18,2) NOT NULL DEFAULT 0.00 COMMENT 'Bảo hiểm TNDS + Vật chất thân vỏ',
  `accessories_fee` decimal(18,2) NOT NULL DEFAULT 0.00 COMMENT 'Phụ kiện lắp thêm',
  `other_fees` decimal(18,2) NOT NULL DEFAULT 0.00 COMMENT 'Phí đăng kiểm, bảo trì đường bộ, dịch vụ đăng ký',
  `total_amount` decimal(18,2) NOT NULL COMMENT 'Tổng giá trị hợp đồng lăn bánh',
  `deposit_paid_amount` decimal(18,2) NOT NULL DEFAULT 0.00,
  `Status` enum('DRAFT','PENDING_DEPOSIT','DEPOSITED','PROCESSING_REGISTRATION','READY_FOR_HANDOVER','COMPLETED','CANCELLED') NOT NULL DEFAULT 'PENDING_DEPOSIT',
  `contract_number` varchar(80) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `buyer_snapshot` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`buyer_snapshot`)),
  `ordered_at` datetime NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `non_cancelled_vehicle_id` bigint(20) UNSIGNED GENERATED ALWAYS AS (case when `Status` <> 'CANCELLED' then `vehicle_id` else NULL end) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `order_promotions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `promotion_id` bigint(20) UNSIGNED NOT NULL,
  `tier_code_at_applied` varchar(50) DEFAULT NULL,
  `discount_applied` decimal(18,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `payments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `payment_code` varchar(60) NOT NULL,
  `payment_stage` enum('DEPOSIT','INSTALLMENT_1','FINAL_SETTLEMENT','BANK_DISBURSEMENT') NOT NULL DEFAULT 'DEPOSIT',
  `payment_method` enum('BANK_TRANSFER','VNPAY','MOMO','ZALOPAY','CREDIT_CARD','CASH') NOT NULL DEFAULT 'BANK_TRANSFER',
  `amount` decimal(18,2) NOT NULL,
  `gateway_transaction_id` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `status` enum('PENDING','SUCCESS','FAILED','REFUNDED') NOT NULL DEFAULT 'PENDING',
  `paid_at` datetime DEFAULT NULL,
  `notes` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `promotions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `code` varchar(50) NOT NULL,
  `name` varchar(200) NOT NULL,
  `description` text DEFAULT NULL,
  `discount_type` enum('PERCENTAGE','FIXED_AMOUNT','GIFT_PACKAGE') NOT NULL DEFAULT 'FIXED_AMOUNT',
  `discount_value` decimal(18,2) NOT NULL DEFAULT 0.00,
  `max_discount_amount` decimal(18,2) DEFAULT NULL,
  `min_order_amount` decimal(18,2) NOT NULL DEFAULT 0.00,
  `usage_limit` int(10) UNSIGNED DEFAULT NULL,
  `used_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `start_date` datetime NOT NULL,
  `end_date` datetime NOT NULL,
  `audience` enum('PUBLIC','TIER_ONLY') NOT NULL DEFAULT 'PUBLIC',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `promotion_tiers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `promotion_id` bigint(20) UNSIGNED NOT NULL,
  `membership_tier_id` bigint(20) UNSIGNED NOT NULL,
  `extra_discount_percent` decimal(5,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `refunds` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `payment_id` bigint(20) UNSIGNED NOT NULL,
  `refund_code` varchar(60) NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `reason` varchar(500) NOT NULL,
  `bank_account_name` varchar(150) DEFAULT NULL,
  `bank_account_number` varchar(50) DEFAULT NULL,
  `bank_name` varchar(150) DEFAULT NULL,
  `status` enum('REQUESTED','APPROVED','PROCESSING','COMPLETED','REJECTED') NOT NULL DEFAULT 'REQUESTED',
  `refunded_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `test_drive_bookings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `customer_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `guest_full_name` varchar(150) DEFAULT NULL,
  `guest_phone` varchar(20) DEFAULT NULL,
  `sales_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `trim_id` bigint(20) UNSIGNED NOT NULL,
  `vehicle_id` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Xe lái thử cụ thể được phân bổ (có thể gán sau)',
  `branch_id` bigint(20) UNSIGNED NOT NULL,
  `booking_code` varchar(50) NOT NULL,
  `scheduled_at` datetime NOT NULL,
  `duration_minutes` smallint(5) UNSIGNED NOT NULL DEFAULT 45,
  `driver_license_number` varchar(30) DEFAULT NULL,
  `customer_notes` text DEFAULT NULL,
  `staff_notes` text DEFAULT NULL,
  `status` enum('PENDING','CONFIRMED','COMPLETED','CANCELLED','NO_SHOW') NOT NULL DEFAULT 'PENDING',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `vehicle_holds` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `vehicle_id` bigint(20) UNSIGNED NOT NULL,
  `customer_user_id` bigint(20) UNSIGNED NOT NULL,
  `sales_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `hold_code` varchar(50) NOT NULL,
  `deposit_required` decimal(18,2) NOT NULL DEFAULT 0.00,
  `hold_reason` varchar(255) DEFAULT NULL,
  `status` enum('ACTIVE','CONVERTED_TO_ORDER','EXPIRED','RELEASED','CANCELLED') NOT NULL DEFAULT 'ACTIVE',
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `active_vehicle_id` bigint(20) UNSIGNED GENERATED ALWAYS AS (case when `status` = 'ACTIVE' then `vehicle_id` else NULL end) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Chỉ mục

ALTER TABLE `carts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `carts_user_id_unique` (`user_id`),
  ADD UNIQUE KEY `carts_session_id_unique` (`session_id`);

ALTER TABLE `cart_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_cart_items_cart_listing` (`cart_id`,`listing_id`),
  ADD KEY `cart_items_listing_id_foreign` (`listing_id`);

ALTER TABLE `handovers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_handovers_code` (`handover_code`),
  ADD UNIQUE KEY `uk_handovers_order` (`order_id`),
  ADD KEY `idx_handovers_staff` (`staff_user_id`),
  ADD KEY `idx_handovers_branch_schedule` (`branch_id`,`scheduled_at`);

ALTER TABLE `inquiries`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_inquiries_listing` (`listing_id`),
  ADD KEY `idx_inquiries_customer` (`customer_user_id`),
  ADD KEY `idx_inquiries_staff` (`assigned_staff_id`);

ALTER TABLE `invoices`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_invoices_number` (`invoice_number`),
  ADD KEY `idx_invoices_order` (`order_id`);

ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_orders_code` (`order_code`),
  ADD UNIQUE KEY `uk_orders_hold` (`vehicle_hold_id`),
  ADD UNIQUE KEY `uk_orders_vehicle_not_cancelled` (`non_cancelled_vehicle_id`),
  ADD KEY `idx_orders_vehicle` (`vehicle_id`),
  ADD KEY `idx_orders_hold_match` (`vehicle_hold_id`,`vehicle_id`,`customer_user_id`),
  ADD KEY `idx_orders_customer` (`customer_user_id`),
  ADD KEY `idx_orders_sales` (`sales_user_id`);

ALTER TABLE `order_promotions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_order_promotions` (`order_id`,`promotion_id`),
  ADD KEY `idx_order_promotions_promotion` (`promotion_id`);

ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_payments_code` (`payment_code`),
  ADD UNIQUE KEY `uk_payments_gateway_transaction` (`payment_method`,`gateway_transaction_id`),
  ADD KEY `idx_payments_order` (`order_id`);

ALTER TABLE `promotions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_promotions_code` (`code`),
  ADD KEY `idx_promotions_dates` (`start_date`,`end_date`,`is_active`);

ALTER TABLE `promotion_tiers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_promotion_tiers` (`promotion_id`,`membership_tier_id`),
  ADD KEY `idx_promotion_tiers_tier` (`membership_tier_id`,`promotion_id`);

ALTER TABLE `refunds`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_refunds_code` (`refund_code`),
  ADD KEY `idx_refunds_payment` (`payment_id`);

ALTER TABLE `test_drive_bookings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_test_drive_code` (`booking_code`),
  ADD KEY `idx_test_drive_customer` (`customer_user_id`),
  ADD KEY `idx_test_drive_sales` (`sales_user_id`),
  ADD KEY `idx_test_drive_trim` (`trim_id`),
  ADD KEY `idx_test_drive_vehicle` (`vehicle_id`),
  ADD KEY `idx_test_drive_branch_date` (`branch_id`,`scheduled_at`);

ALTER TABLE `vehicle_holds`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_vehicle_holds_order_match` (`id`,`vehicle_id`,`customer_user_id`),
  ADD UNIQUE KEY `uk_vehicle_holds_code` (`hold_code`),
  ADD UNIQUE KEY `uk_vehicle_holds_one_active` (`active_vehicle_id`),
  ADD KEY `idx_vehicle_holds_vehicle` (`vehicle_id`),
  ADD KEY `idx_vehicle_holds_customer` (`customer_user_id`),
  ADD KEY `idx_vehicle_holds_sales` (`sales_user_id`),
  ADD KEY `idx_vehicle_holds_expiry` (`status`,`expires_at`);

-- AUTO_INCREMENT

ALTER TABLE `carts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

ALTER TABLE `cart_items`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

ALTER TABLE `handovers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

ALTER TABLE `inquiries`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

ALTER TABLE `invoices`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

ALTER TABLE `orders`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

ALTER TABLE `order_promotions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

ALTER TABLE `payments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

ALTER TABLE `promotions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

ALTER TABLE `promotion_tiers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

ALTER TABLE `refunds`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

ALTER TABLE `test_drive_bookings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

ALTER TABLE `vehicle_holds`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

-- Dữ liệu gốc

START TRANSACTION;

INSERT INTO `carts` (`id`, `user_id`, `session_id`, `created_at`, `updated_at`) VALUES
(1, 53, NULL, '2026-12-07 06:15:51', '2026-12-07 06:15:51');

INSERT INTO `cart_items` (`id`, `cart_id`, `listing_id`, `quantity`, `price`) VALUES
(1, 1, 60, 1, 647000000.00);

INSERT INTO `handovers` (`id`, `order_id`, `branch_id`, `staff_user_id`, `handover_code`, `scheduled_at`, `handed_over_at`, `delivery_address`, `odometer_at_handover`, `handover_checklist`, `customer_signature_url`, `status`, `notes`, `created_at`, `updated_at`) VALUES
(1, 4, 4, 10, 'HO-2026-0001', '2026-11-20 12:00:00', NULL, '245 Nguyễn Văn Linh, Phường Vĩnh Trung, Quận Hải Châu, Đà Nẵng', 14159, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', NULL, 'SCHEDULED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(2, 8, 3, 14, 'HO-2026-0002', '2026-11-08 12:00:00', NULL, '88 Trần Thái Tông, Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', 27, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', NULL, 'SCHEDULED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(3, 11, 1, 7, 'HO-2026-0003', '2026-11-08 12:00:00', '2026-11-08 13:00:00', '128 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh', 26823, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0003.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(4, 12, 2, 8, 'HO-2026-0004', '2026-11-19 12:00:00', '2026-11-19 13:00:00', '560 Võ Văn Ngân, Phường Bình Thọ, TP. Thủ Đức, TP. Hồ Chí Minh', 16, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0004.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(5, 13, 3, 9, 'HO-2026-0005', '2026-10-27 12:00:00', '2026-10-27 13:00:00', '88 Trần Thái Tông, Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', 21938, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0005.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(6, 14, 4, 10, 'HO-2026-0006', '2026-11-11 12:00:00', '2026-11-11 13:00:00', '245 Nguyễn Văn Linh, Phường Vĩnh Trung, Quận Hải Châu, Đà Nẵng', 19, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0006.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(7, 15, 5, 11, 'HO-2026-0007', '2026-11-15 12:00:00', '2026-11-15 13:00:00', '102 Đường 30 Tháng 4, Phường An Phú, Quận Ninh Kiều, Cần Thơ', 38643, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0007.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(8, 16, 1, 12, 'HO-2026-0008', '2026-10-24 12:00:00', '2026-10-24 13:00:00', '128 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh', 19, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0008.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(9, 17, 2, 13, 'HO-2026-0009', '2026-10-18 12:00:00', '2026-10-18 13:00:00', '560 Võ Văn Ngân, Phường Bình Thọ, TP. Thủ Đức, TP. Hồ Chí Minh', 13, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0009.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(10, 18, 3, 14, 'HO-2026-0010', '2026-11-06 12:00:00', '2026-11-06 13:00:00', '88 Trần Thái Tông, Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', 8584, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0010.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(11, 19, 4, 15, 'HO-2026-0011', '2026-11-08 12:00:00', '2026-11-08 13:00:00', '245 Nguyễn Văn Linh, Phường Vĩnh Trung, Quận Hải Châu, Đà Nẵng', 27, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0011.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(12, 20, 5, 16, 'HO-2026-0012', '2026-10-29 12:00:00', '2026-10-29 13:00:00', '102 Đường 30 Tháng 4, Phường An Phú, Quận Ninh Kiều, Cần Thơ', 19655, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0012.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(13, 21, 1, 7, 'HO-2026-0013', '2026-10-14 12:00:00', '2026-10-14 13:00:00', '128 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh', 21249, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0013.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(14, 22, 2, 8, 'HO-2026-0014', '2026-10-22 12:00:00', '2026-10-22 13:00:00', '560 Võ Văn Ngân, Phường Bình Thọ, TP. Thủ Đức, TP. Hồ Chí Minh', 26, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0014.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(15, 23, 3, 9, 'HO-2026-0015', '2026-10-27 12:00:00', '2026-10-27 13:00:00', '88 Trần Thái Tông, Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', 6, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0015.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(16, 24, 4, 10, 'HO-2026-0016', '2026-10-14 12:00:00', '2026-10-14 13:00:00', '245 Nguyễn Văn Linh, Phường Vĩnh Trung, Quận Hải Châu, Đà Nẵng', 31943, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0016.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(17, 25, 5, 11, 'HO-2026-0017', '2026-11-09 12:00:00', '2026-11-09 13:00:00', '102 Đường 30 Tháng 4, Phường An Phú, Quận Ninh Kiều, Cần Thơ', 12, '{\"keys_count\": 2, \"warranty_book\": true, \"registration_papers\": true, \"floor_mats_kit\": true, \"fuel_level\": \"Đầy bình\"}', 'https://cdn.kietnhanauto.vn/signatures/ho-0017.png', 'COMPLETED', 'Bàn giao xe tại showroom kèm hoa chúc mừng.', '2026-11-22 15:43:31', '2026-11-22 15:43:31');

INSERT INTO `inquiries` (`id`, `listing_id`, `customer_user_id`, `assigned_staff_id`, `full_name`, `phone`, `email`, `inquiry_type`, `message`, `status`, `staff_reply_notes`, `created_at`, `updated_at`) VALUES
(1, 2, 22, 8, 'Bùi Gia Phúc', '0910000022', 'khachhang02@gmail.com', 'INSTALLMENT_ADVICE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CONTACTED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(2, 3, 23, 9, 'Dương Hữu Sơn', '0910000023', 'khachhang03@gmail.com', 'TRADE_IN', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'QUALIFIED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(3, 4, 24, 10, 'Đỗ Đức Hùng', '0910000024', 'khachhang04@gmail.com', 'GENERAL', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_WON', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(4, 5, NULL, 11, 'Anh/Chị Khách 4', '0977334404', 'guest4@gmail.com', 'PRICE_QUOTE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_LOST', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(5, 6, 26, 12, 'Ngô Thị Thảo', '0910000026', 'khachhang06@gmail.com', 'INSTALLMENT_ADVICE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'NEW', NULL, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(6, 7, 27, 13, 'Phạm Đức Dương', '0910000027', 'khachhang07@gmail.com', 'TRADE_IN', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CONTACTED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(7, 8, 28, 14, 'Đặng Quốc Vy', '0910000028', 'khachhang08@gmail.com', 'GENERAL', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'QUALIFIED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(8, 9, NULL, 15, 'Anh/Chị Khách 8', '0977334408', 'guest8@gmail.com', 'PRICE_QUOTE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_WON', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(9, 10, 30, 16, 'Hoàng Hữu Nhi', '0910000030', 'khachhang10@gmail.com', 'INSTALLMENT_ADVICE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_LOST', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(10, 11, 31, 7, 'Bùi Thị Kiệt', '0910000031', 'khachhang11@gmail.com', 'TRADE_IN', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'NEW', NULL, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(11, 12, 32, 8, 'Ngô Anh Tuấn', '0910000032', 'khachhang12@gmail.com', 'GENERAL', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CONTACTED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(12, 13, NULL, 9, 'Anh/Chị Khách 12', '0977334412', 'guest12@gmail.com', 'PRICE_QUOTE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'QUALIFIED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(13, 14, 34, 10, 'Dương Quốc Huy', '0910000034', 'khachhang14@gmail.com', 'INSTALLMENT_ADVICE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_WON', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(14, 15, 35, 11, 'Huỳnh Xuân Sơn', '0910000035', 'khachhang15@gmail.com', 'TRADE_IN', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_LOST', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(15, 16, 36, 12, 'Ngô Phương Long', '0910000036', 'khachhang16@gmail.com', 'GENERAL', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'NEW', NULL, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(16, 17, NULL, 13, 'Anh/Chị Khách 16', '0977334416', 'guest16@gmail.com', 'PRICE_QUOTE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CONTACTED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(17, 18, 38, 14, 'Ngô Xuân Phúc', '0910000038', 'khachhang18@gmail.com', 'INSTALLMENT_ADVICE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'QUALIFIED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(18, 19, 39, 15, 'Nguyễn Ngọc Trang', '0910000039', 'khachhang19@gmail.com', 'TRADE_IN', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_WON', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(19, 20, 40, 16, 'Vũ Ngọc Hùng', '0910000040', 'khachhang20@gmail.com', 'GENERAL', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_LOST', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(20, 21, NULL, 7, 'Anh/Chị Khách 20', '0977334420', 'guest20@gmail.com', 'PRICE_QUOTE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'NEW', NULL, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(21, 22, 42, 8, 'Trần Đức Sơn', '0910000042', 'khachhang22@gmail.com', 'INSTALLMENT_ADVICE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CONTACTED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(22, 23, 43, 9, 'Hoàng Hữu Khánh', '0910000043', 'khachhang23@gmail.com', 'TRADE_IN', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'QUALIFIED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(23, 24, 44, 10, 'Đặng Văn Dũng', '0910000044', 'khachhang24@gmail.com', 'GENERAL', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_WON', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(24, 25, NULL, 11, 'Anh/Chị Khách 24', '0977334424', 'guest24@gmail.com', 'PRICE_QUOTE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_LOST', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(25, 26, 46, 12, 'Đặng Văn Khoa', '0910000046', 'khachhang26@gmail.com', 'INSTALLMENT_ADVICE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'NEW', NULL, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(26, 27, 47, 13, 'Lý Ngọc Linh', '0910000047', 'khachhang27@gmail.com', 'TRADE_IN', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CONTACTED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(27, 28, 48, 14, 'Phan Thanh Vy', '0910000048', 'khachhang28@gmail.com', 'GENERAL', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'QUALIFIED', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(28, 29, NULL, 15, 'Anh/Chị Khách 28', '0977334428', 'guest28@gmail.com', 'PRICE_QUOTE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_WON', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(29, 30, 50, 16, 'Trần Gia Vy', '0910000050', 'khachhang30@gmail.com', 'INSTALLMENT_ADVICE', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'CLOSED_LOST', 'Đã gửi báo giá chi tiết qua Zalo.', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(30, 31, 21, 7, 'Phan Ngọc Tuấn', '0910000021', 'khachhang01@gmail.com', 'TRADE_IN', 'Nhờ showroom gửi bảng tính giá lăn bánh và lãi suất trả góp 5 năm.', 'NEW', NULL, '2026-11-22 15:43:31', '2026-11-22 15:43:31');

INSERT INTO `invoices` (`id`, `order_id`, `invoice_number`, `tax_code`, `billing_name`, `billing_address`, `subtotal_amount`, `vat_amount`, `total_amount`, `status`, `issued_at`, `due_at`, `pdf_url`, `created_at`, `updated_at`) VALUES
(1, 3, 'INV-2026-0001', '0310000001', 'Dương Hữu Sơn', '235 Nguyễn Văn Cừ, Đà Nẵng', 628090909.09, 62809090.91, 690900000.00, 'PARTIALLY_PAID', '2026-11-01 12:00:00', '2026-11-06 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0001.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(2, 4, 'INV-2026-0002', '0310000002', 'Đỗ Đức Hùng', '191 Cầu Giấy, Hải Phòng', 1248272727.27, 124827272.73, 1373100000.00, 'PARTIALLY_PAID', '2026-11-16 12:00:00', '2026-11-21 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0002.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(3, 7, 'INV-2026-0003', '0310000003', 'Phạm Đức Dương', '236 Cách Mạng Tháng 8, Bình Dương', 1503000000.00, 150300000.00, 1653300000.00, 'PARTIALLY_PAID', '2026-11-12 12:00:00', '2026-11-17 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0003.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(4, 8, 'INV-2026-0004', '0310000004', 'Đặng Quốc Vy', '93 Nguyễn Văn Linh, TP. Hồ Chí Minh', 559636363.64, 55963636.36, 615600000.00, 'PARTIALLY_PAID', '2026-11-04 12:00:00', '2026-11-09 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0004.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(5, 11, 'INV-2026-0005', '0310000005', 'Bùi Thị Kiệt', '305 Nguyễn Huệ, Cần Thơ', 2138272727.27, 213827272.73, 2352100000.00, 'PAID', '2026-11-04 12:00:00', '2026-11-09 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0005.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(6, 12, 'INV-2026-0006', '0310000006', 'Ngô Anh Tuấn', '439 Nguyễn Huệ, Đồng Nai', 1762000000.00, 176200000.00, 1938200000.00, 'PAID', '2026-11-15 12:00:00', '2026-11-20 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0006.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(7, 13, 'INV-2026-0007', '0310000007', 'Lê Thị Bình', '260 Trần Duy Hưng, Bình Dương', 1999000000.00, 199900000.00, 2198900000.00, 'PAID', '2026-10-23 12:00:00', '2026-10-28 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0007.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(8, 14, 'INV-2026-0008', '0310000008', 'Dương Quốc Huy', '424 Nguyễn Huệ, Cần Thơ', 727090909.09, 72709090.91, 799800000.00, 'PAID', '2026-11-07 12:00:00', '2026-11-12 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0008.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(9, 15, 'INV-2026-0009', '0310000009', 'Huỳnh Xuân Sơn', '199 Cầu Giấy, Cần Thơ', 467272727.27, 46727272.73, 514000000.00, 'PAID', '2026-11-11 12:00:00', '2026-11-16 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0009.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(10, 16, 'INV-2026-0010', '0310000010', 'Ngô Phương Long', '12 Phạm Văn Đồng, TP. Hồ Chí Minh', 572000000.00, 57200000.00, 629200000.00, 'PAID', '2026-10-20 12:00:00', '2026-10-25 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0010.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(11, 17, 'INV-2026-0011', '0310000011', 'Lý Gia Khánh', '88 Trần Duy Hưng, Đồng Nai', 502363636.36, 50236363.64, 552600000.00, 'PAID', '2026-10-14 12:00:00', '2026-10-19 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0011.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(12, 18, 'INV-2026-0012', '0310000012', 'Ngô Xuân Phúc', '165 Trần Duy Hưng, Hải Phòng', 721090909.09, 72109090.91, 793200000.00, 'PAID', '2026-11-02 12:00:00', '2026-11-07 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0012.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(13, 19, 'INV-2026-0013', '0310000013', 'Nguyễn Ngọc Trang', '85 Cách Mạng Tháng 8, Hải Phòng', 838909090.91, 83890909.09, 922800000.00, 'PAID', '2026-11-04 12:00:00', '2026-11-09 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0013.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(14, 20, 'INV-2026-0014', '0310000014', 'Vũ Ngọc Hùng', '95 Cầu Giấy, Hải Phòng', 479090909.09, 47909090.91, 527000000.00, 'PAID', '2026-10-25 12:00:00', '2026-10-30 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0014.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(15, 21, 'INV-2026-0015', '0310000015', 'Ngô Quốc Bình', '121 Nguyễn Huệ, Hải Phòng', 951818181.82, 95181818.18, 1047000000.00, 'PAID', '2026-10-10 12:00:00', '2026-10-15 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0015.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(16, 22, 'INV-2026-0016', '0310000016', 'Trần Đức Sơn', '171 Nguyễn Văn Cừ, TP. Hồ Chí Minh', 1302090909.09, 130209090.91, 1432300000.00, 'PAID', '2026-10-18 12:00:00', '2026-10-23 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0016.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(17, 23, 'INV-2026-0017', '0310000017', 'Hoàng Hữu Khánh', '83 Phạm Văn Đồng, Hải Phòng', 640272727.27, 64027272.73, 704300000.00, 'PAID', '2026-10-23 12:00:00', '2026-10-28 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0017.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(18, 24, 'INV-2026-0018', '0310000018', 'Đặng Văn Dũng', '401 Lê Lợi, TP. Hồ Chí Minh', 592181818.18, 59218181.82, 651400000.00, 'PAID', '2026-10-10 12:00:00', '2026-10-15 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0018.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(19, 25, 'INV-2026-0019', '0310000019', 'Phạm Văn Linh', '82 Phạm Văn Đồng, Bình Dương', 1013727272.73, 101372727.27, 1115100000.00, 'PAID', '2026-11-05 12:00:00', '2026-11-10 12:00:00', 'https://cdn.kietnhanauto.vn/invoices/inv-0019.pdf', '2026-11-22 15:43:31', '2026-11-22 15:43:31');

INSERT INTO `orders` (`id`, `order_code`, `vehicle_id`, `vehicle_hold_id`, `customer_user_id`, `sales_user_id`, `payment_plan`, `vehicle_price`, `discount_amount`, `registration_tax_fee`, `license_plate_fee`, `insurance_fee`, `accessories_fee`, `other_fees`, `total_amount`, `deposit_paid_amount`, `Status`, `contract_number`, `notes`, `buyer_snapshot`, `ordered_at`, `created_at`, `updated_at`) VALUES
(1, 'ORD-2026-0001', 61, 1, 21, 7, 'FULL_CASH', 569000000.00, 15000000.00, 56900000.00, 20000000.00, 8500000.00, 15000000.00, 3500000.00, 657900000.00, 0.00, 'PENDING_DEPOSIT', 'HDMB-2026-0001', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Phan Ngọc Tuấn\", \"phone\": \"0910000021\", \"membership_tier_code\": \"ULVIP\"}', '2026-11-15 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(2, 'ORD-2026-0002', 62, 2, 22, 8, 'BANK_INSTALLMENT', 707000000.00, 10000000.00, 14100000.00, 2000000.00, 10600000.00, 15000000.00, 3500000.00, 742200000.00, 20000000.00, 'DEPOSITED', 'HDMB-2026-0002', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Bùi Gia Phúc\", \"phone\": \"0910000022\", \"membership_tier_code\": \"VIP\"}', '2026-10-25 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(3, 'ORD-2026-0003', 63, 3, 23, 9, 'BANK_INSTALLMENT', 669000000.00, 15000000.00, 13400000.00, 2000000.00, 10000000.00, 8000000.00, 3500000.00, 690900000.00, 20000000.00, 'PROCESSING_REGISTRATION', 'HDMB-2026-0003', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Dương Hữu Sơn\", \"phone\": \"0910000023\", \"membership_tier_code\": \"STANDARD\"}', '2026-10-30 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(4, 'ORD-2026-0004', 64, 4, 24, 10, 'FULL_CASH', 1331000000.00, 10000000.00, 26600000.00, 2000000.00, 20000000.00, 0.00, 3500000.00, 1373100000.00, 50000000.00, 'READY_FOR_HANDOVER', 'HDMB-2026-0004', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Đỗ Đức Hùng\", \"phone\": \"0910000024\", \"membership_tier_code\": \"SVIP\"}', '2026-11-14 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(5, 'ORD-2026-0005', 65, 5, 25, 11, 'BANK_INSTALLMENT', 979000000.00, 15000000.00, 97900000.00, 20000000.00, 14700000.00, 8000000.00, 3500000.00, 1108100000.00, 0.00, 'PENDING_DEPOSIT', 'HDMB-2026-0005', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Ngô Xuân Dương\", \"phone\": \"0910000025\", \"membership_tier_code\": \"STANDARD\"}', '2026-11-13 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(6, 'ORD-2026-0006', 66, 6, 26, 12, 'BANK_INSTALLMENT', 707000000.00, 10000000.00, 70700000.00, 20000000.00, 10600000.00, 15000000.00, 3500000.00, 816800000.00, 20000000.00, 'DEPOSITED', 'HDMB-2026-0006', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Ngô Thị Thảo\", \"phone\": \"0910000026\", \"membership_tier_code\": \"STANDARD\"}', '2026-10-10 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(7, 'ORD-2026-0007', 67, 7, 27, 13, 'FULL_CASH', 1468000000.00, 15000000.00, 146800000.00, 20000000.00, 22000000.00, 8000000.00, 3500000.00, 1653300000.00, 50000000.00, 'PROCESSING_REGISTRATION', 'HDMB-2026-0007', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Phạm Đức Dương\", \"phone\": \"0910000027\", \"membership_tier_code\": \"SVIP\"}', '2026-11-10 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(8, 'ORD-2026-0008', 68, 8, 28, 14, 'BANK_INSTALLMENT', 540000000.00, 10000000.00, 54000000.00, 20000000.00, 8100000.00, 0.00, 3500000.00, 615600000.00, 20000000.00, 'READY_FOR_HANDOVER', 'HDMB-2026-0008', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Đặng Quốc Vy\", \"phone\": \"0910000028\", \"membership_tier_code\": \"ULVIP\"}', '2026-11-02 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(9, 'ORD-2026-0009', 69, 9, 29, 15, 'BANK_INSTALLMENT', 1359000000.00, 15000000.00, 135900000.00, 20000000.00, 20400000.00, 15000000.00, 3500000.00, 1538800000.00, 0.00, 'PENDING_DEPOSIT', 'HDMB-2026-0009', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Huỳnh Phương Bình\", \"phone\": \"0910000029\", \"membership_tier_code\": \"VIP\"}', '2026-11-05 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(10, 'ORD-2026-0010', 70, 10, 30, 16, 'FULL_CASH', 2099000000.00, 10000000.00, 209900000.00, 20000000.00, 31500000.00, 8000000.00, 3500000.00, 2361900000.00, 50000000.00, 'DEPOSITED', 'HDMB-2026-0010', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Hoàng Hữu Nhi\", \"phone\": \"0910000030\", \"membership_tier_code\": \"STANDARD\"}', '2026-11-06 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(11, 'ORD-2026-0011', 71, 11, 31, 7, 'BANK_INSTALLMENT', 2274000000.00, 15000000.00, 45500000.00, 2000000.00, 34100000.00, 8000000.00, 3500000.00, 2352100000.00, 50000000.00, 'COMPLETED', 'HDMB-2026-0011', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Bùi Thị Kiệt\", \"phone\": \"0910000031\", \"membership_tier_code\": \"SVIP\"}', '2026-11-02 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(12, 'ORD-2026-0012', 72, 12, 32, 8, 'BANK_INSTALLMENT', 1719000000.00, 10000000.00, 171900000.00, 20000000.00, 25800000.00, 8000000.00, 3500000.00, 1938200000.00, 50000000.00, 'COMPLETED', 'HDMB-2026-0012', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Ngô Anh Tuấn\", \"phone\": \"0910000032\", \"membership_tier_code\": \"VIP\"}', '2026-11-13 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(13, 'ORD-2026-0013', 73, 13, 33, 9, 'FULL_CASH', 2126000000.00, 15000000.00, 42500000.00, 2000000.00, 31900000.00, 8000000.00, 3500000.00, 2198900000.00, 50000000.00, 'COMPLETED', 'HDMB-2026-0013', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Lê Thị Bình\", \"phone\": \"0910000033\", \"membership_tier_code\": \"STANDARD\"}', '2026-10-21 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(14, 'ORD-2026-0014', 74, 14, 34, 10, 'BANK_INSTALLMENT', 698000000.00, 10000000.00, 69800000.00, 20000000.00, 10500000.00, 8000000.00, 3500000.00, 799800000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0014', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Dương Quốc Huy\", \"phone\": \"0910000034\", \"membership_tier_code\": \"STANDARD\"}', '2026-11-05 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(15, 'ORD-2026-0015', 75, 15, 35, 11, 'BANK_INSTALLMENT', 498000000.00, 15000000.00, 10000000.00, 2000000.00, 7500000.00, 8000000.00, 3500000.00, 514000000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0015', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Huỳnh Xuân Sơn\", \"phone\": \"0910000035\", \"membership_tier_code\": \"ULVIP\"}', '2026-11-09 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(16, 'ORD-2026-0016', 76, 16, 36, 12, 'FULL_CASH', 545000000.00, 10000000.00, 54500000.00, 20000000.00, 8200000.00, 8000000.00, 3500000.00, 629200000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0016', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Ngô Phương Long\", \"phone\": \"0910000036\", \"membership_tier_code\": \"VIP\"}', '2026-10-18 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(17, 'ORD-2026-0017', 77, 17, 37, 13, 'BANK_INSTALLMENT', 488000000.00, 15000000.00, 48800000.00, 20000000.00, 7300000.00, 0.00, 3500000.00, 552600000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0017', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Lý Gia Khánh\", \"phone\": \"0910000037\", \"membership_tier_code\": \"STANDARD\"}', '2026-10-12 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(18, 'ORD-2026-0018', 78, 18, 38, 14, 'BANK_INSTALLMENT', 763000000.00, 10000000.00, 15300000.00, 2000000.00, 11400000.00, 8000000.00, 3500000.00, 793200000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0018', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Ngô Xuân Phúc\", \"phone\": \"0910000038\", \"membership_tier_code\": \"STANDARD\"}', '2026-10-31 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(19, 'ORD-2026-0019', 79, 19, 39, 15, 'FULL_CASH', 820000000.00, 15000000.00, 82000000.00, 20000000.00, 12300000.00, 0.00, 3500000.00, 922800000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0019', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Nguyễn Ngọc Trang\", \"phone\": \"0910000039\", \"membership_tier_code\": \"VIP\"}', '2026-11-02 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(20, 'ORD-2026-0020', 80, 20, 40, 16, 'BANK_INSTALLMENT', 499000000.00, 10000000.00, 10000000.00, 2000000.00, 7500000.00, 15000000.00, 3500000.00, 527000000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0020', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Vũ Ngọc Hùng\", \"phone\": \"0910000040\", \"membership_tier_code\": \"STANDARD\"}', '2026-10-23 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(21, 'ORD-2026-0021', 81, 21, 41, 7, 'BANK_INSTALLMENT', 1013000000.00, 15000000.00, 20300000.00, 2000000.00, 15200000.00, 8000000.00, 3500000.00, 1047000000.00, 50000000.00, 'COMPLETED', 'HDMB-2026-0021', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Ngô Quốc Bình\", \"phone\": \"0910000041\", \"membership_tier_code\": \"STANDARD\"}', '2026-10-08 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(22, 'ORD-2026-0022', 82, 22, 42, 8, 'FULL_CASH', 1259000000.00, 10000000.00, 125900000.00, 20000000.00, 18900000.00, 15000000.00, 3500000.00, 1432300000.00, 50000000.00, 'COMPLETED', 'HDMB-2026-0022', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Trần Đức Sơn\", \"phone\": \"0910000042\", \"membership_tier_code\": \"ULVIP\"}', '2026-10-16 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(23, 'ORD-2026-0023', 83, 23, 43, 9, 'BANK_INSTALLMENT', 624000000.00, 15000000.00, 62400000.00, 20000000.00, 9400000.00, 0.00, 3500000.00, 704300000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0023', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Hoàng Hữu Khánh\", \"phone\": \"0910000043\", \"membership_tier_code\": \"VIP\"}', '2026-10-21 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(24, 'ORD-2026-0024', 84, 24, 44, 10, 'BANK_INSTALLMENT', 626000000.00, 10000000.00, 12500000.00, 2000000.00, 9400000.00, 8000000.00, 3500000.00, 651400000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0024', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Đặng Văn Dũng\", \"phone\": \"0910000044\", \"membership_tier_code\": \"STANDARD\"}', '2026-10-08 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(25, 'ORD-2026-0025', 85, 25, 45, 11, 'FULL_CASH', 979000000.00, 15000000.00, 97900000.00, 20000000.00, 14700000.00, 15000000.00, 3500000.00, 1115100000.00, 20000000.00, 'COMPLETED', 'HDMB-2026-0025', 'Hợp đồng mua bán xe ô tô tiêu chuẩn.', '{\"full_name\": \"Phạm Văn Linh\", \"phone\": \"0910000045\", \"membership_tier_code\": \"ULVIP\"}', '2026-11-03 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(26, 'ORD-2026-0026', 11, NULL, 45, 7, 'BANK_INSTALLMENT', 481000000.00, 0.00, 20000000.00, 2000000.00, 3000000.00, 0.00, 0.00, 506000000.00, 20000000.00, 'CANCELLED', 'HDMB-2026-0026', 'Khách hàng hủy đơn do thay đổi kế hoạch tài chính.', '{\"full_name\": \"Phạm Văn Linh\", \"phone\": \"0910000045\", \"membership_tier_code\": \"ULVIP\"}', '2026-10-31 09:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(27, 'ORD-2026-0027', 12, NULL, 46, 8, 'BANK_INSTALLMENT', 979000000.00, 0.00, 20000000.00, 2000000.00, 3000000.00, 0.00, 0.00, 1004000000.00, 20000000.00, 'CANCELLED', 'HDMB-2026-0027', 'Khách hàng hủy đơn do thay đổi kế hoạch tài chính.', '{\"full_name\": \"Đặng Văn Khoa\", \"phone\": \"0910000046\", \"membership_tier_code\": \"SVIP\"}', '2026-10-30 09:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(28, 'ORD-2026-0028', 13, NULL, 47, 9, 'BANK_INSTALLMENT', 799000000.00, 0.00, 20000000.00, 2000000.00, 3000000.00, 0.00, 0.00, 824000000.00, 20000000.00, 'CANCELLED', 'HDMB-2026-0028', 'Khách hàng hủy đơn do thay đổi kế hoạch tài chính.', '{\"full_name\": \"Lý Ngọc Linh\", \"phone\": \"0910000047\", \"membership_tier_code\": \"SVIP\"}', '2026-10-29 09:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31');

INSERT INTO `order_promotions` (`id`, `order_id`, `promotion_id`, `tier_code_at_applied`, `discount_applied`, `created_at`) VALUES
(1, 1, 1, 'ULVIP', 15000000.00, '2026-11-22 15:43:31'),
(2, 2, 2, 'VIP', 10000000.00, '2026-11-22 15:43:31'),
(3, 3, 1, 'STANDARD', 15000000.00, '2026-11-22 15:43:31'),
(4, 4, 2, 'SVIP', 10000000.00, '2026-11-22 15:43:31'),
(5, 5, 1, 'STANDARD', 15000000.00, '2026-11-22 15:43:31'),
(6, 6, 2, 'STANDARD', 10000000.00, '2026-11-22 15:43:31'),
(7, 7, 1, 'SVIP', 15000000.00, '2026-11-22 15:43:31'),
(8, 8, 2, 'ULVIP', 10000000.00, '2026-11-22 15:43:31'),
(9, 9, 1, 'VIP', 15000000.00, '2026-11-22 15:43:31'),
(10, 10, 2, 'STANDARD', 10000000.00, '2026-11-22 15:43:31'),
(11, 11, 1, 'SVIP', 15000000.00, '2026-11-22 15:43:31'),
(12, 12, 2, 'VIP', 10000000.00, '2026-11-22 15:43:31'),
(13, 13, 1, 'STANDARD', 15000000.00, '2026-11-22 15:43:31'),
(14, 14, 2, 'STANDARD', 10000000.00, '2026-11-22 15:43:31'),
(15, 15, 1, 'ULVIP', 15000000.00, '2026-11-22 15:43:31'),
(16, 16, 2, 'VIP', 10000000.00, '2026-11-22 15:43:31'),
(17, 17, 1, 'STANDARD', 15000000.00, '2026-11-22 15:43:31'),
(18, 18, 2, 'STANDARD', 10000000.00, '2026-11-22 15:43:31'),
(19, 19, 1, 'VIP', 15000000.00, '2026-11-22 15:43:31'),
(20, 20, 2, 'STANDARD', 10000000.00, '2026-11-22 15:43:31'),
(21, 21, 1, 'STANDARD', 15000000.00, '2026-11-22 15:43:31'),
(22, 22, 2, 'ULVIP', 10000000.00, '2026-11-22 15:43:31'),
(23, 23, 1, 'VIP', 15000000.00, '2026-11-22 15:43:31'),
(24, 24, 2, 'STANDARD', 10000000.00, '2026-11-22 15:43:31'),
(25, 25, 1, 'ULVIP', 15000000.00, '2026-11-22 15:43:31');

INSERT INTO `payments` (`id`, `order_id`, `payment_code`, `payment_stage`, `payment_method`, `amount`, `gateway_transaction_id`, `status`, `paid_at`, `notes`, `created_at`, `updated_at`) VALUES
(1, 2, 'PAY-2026-0001', 'DEPOSIT', 'CREDIT_CARD', 20000000.00, 'TXN00000001', 'SUCCESS', '2026-10-25 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(2, 3, 'PAY-2026-0002', 'DEPOSIT', 'CREDIT_CARD', 20000000.00, 'TXN00000002', 'SUCCESS', '2026-10-30 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(3, 4, 'PAY-2026-0003', 'DEPOSIT', 'CREDIT_CARD', 50000000.00, 'TXN00000003', 'SUCCESS', '2026-11-14 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(4, 6, 'PAY-2026-0004', 'DEPOSIT', 'VNPAY', 20000000.00, 'TXN00000004', 'SUCCESS', '2026-10-10 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(5, 7, 'PAY-2026-0005', 'DEPOSIT', 'BANK_TRANSFER', 50000000.00, 'TXN00000005', 'SUCCESS', '2026-11-10 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(6, 8, 'PAY-2026-0006', 'DEPOSIT', 'VNPAY', 20000000.00, 'TXN00000006', 'SUCCESS', '2026-11-02 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(7, 10, 'PAY-2026-0007', 'DEPOSIT', 'CREDIT_CARD', 50000000.00, 'TXN00000007', 'SUCCESS', '2026-11-06 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(8, 11, 'PAY-2026-0008', 'DEPOSIT', 'BANK_TRANSFER', 50000000.00, 'TXN00000008', 'SUCCESS', '2026-11-02 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(9, 11, 'PAY-2026-0009', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 2302100000.00, 'TXN00000009', 'SUCCESS', '2026-11-06 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(10, 12, 'PAY-2026-0010', 'DEPOSIT', 'VNPAY', 50000000.00, 'TXN00000010', 'SUCCESS', '2026-11-13 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(11, 12, 'PAY-2026-0011', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 1888200000.00, 'TXN00000011', 'SUCCESS', '2026-11-17 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(12, 13, 'PAY-2026-0012', 'DEPOSIT', 'VNPAY', 50000000.00, 'TXN00000012', 'SUCCESS', '2026-10-21 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(13, 13, 'PAY-2026-0013', 'FINAL_SETTLEMENT', 'BANK_TRANSFER', 2148900000.00, 'TXN00000013', 'SUCCESS', '2026-10-25 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(14, 14, 'PAY-2026-0014', 'DEPOSIT', 'CREDIT_CARD', 20000000.00, 'TXN00000014', 'SUCCESS', '2026-11-05 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(15, 14, 'PAY-2026-0015', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 779800000.00, 'TXN00000015', 'SUCCESS', '2026-11-09 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(16, 15, 'PAY-2026-0016', 'DEPOSIT', 'VNPAY', 20000000.00, 'TXN00000016', 'SUCCESS', '2026-11-09 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(17, 15, 'PAY-2026-0017', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 494000000.00, 'TXN00000017', 'SUCCESS', '2026-11-13 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(18, 16, 'PAY-2026-0018', 'DEPOSIT', 'BANK_TRANSFER', 20000000.00, 'TXN00000018', 'SUCCESS', '2026-10-18 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(19, 16, 'PAY-2026-0019', 'FINAL_SETTLEMENT', 'BANK_TRANSFER', 609200000.00, 'TXN00000019', 'SUCCESS', '2026-10-22 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(20, 17, 'PAY-2026-0020', 'DEPOSIT', 'CREDIT_CARD', 20000000.00, 'TXN00000020', 'SUCCESS', '2026-10-12 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(21, 17, 'PAY-2026-0021', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 532600000.00, 'TXN00000021', 'SUCCESS', '2026-10-16 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(22, 18, 'PAY-2026-0022', 'DEPOSIT', 'VNPAY', 20000000.00, 'TXN00000022', 'SUCCESS', '2026-10-31 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(23, 18, 'PAY-2026-0023', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 773200000.00, 'TXN00000023', 'SUCCESS', '2026-11-04 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(24, 19, 'PAY-2026-0024', 'DEPOSIT', 'VNPAY', 20000000.00, 'TXN00000024', 'SUCCESS', '2026-11-02 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(25, 19, 'PAY-2026-0025', 'FINAL_SETTLEMENT', 'BANK_TRANSFER', 902800000.00, 'TXN00000025', 'SUCCESS', '2026-11-06 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(26, 20, 'PAY-2026-0026', 'DEPOSIT', 'CREDIT_CARD', 20000000.00, 'TXN00000026', 'SUCCESS', '2026-10-23 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(27, 20, 'PAY-2026-0027', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 507000000.00, 'TXN00000027', 'SUCCESS', '2026-10-27 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(28, 21, 'PAY-2026-0028', 'DEPOSIT', 'VNPAY', 50000000.00, 'TXN00000028', 'SUCCESS', '2026-10-08 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(29, 21, 'PAY-2026-0029', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 997000000.00, 'TXN00000029', 'SUCCESS', '2026-10-12 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(30, 22, 'PAY-2026-0030', 'DEPOSIT', 'VNPAY', 50000000.00, 'TXN00000030', 'SUCCESS', '2026-10-16 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(31, 22, 'PAY-2026-0031', 'FINAL_SETTLEMENT', 'BANK_TRANSFER', 1382300000.00, 'TXN00000031', 'SUCCESS', '2026-10-20 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(32, 23, 'PAY-2026-0032', 'DEPOSIT', 'CREDIT_CARD', 20000000.00, 'TXN00000032', 'SUCCESS', '2026-10-21 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(33, 23, 'PAY-2026-0033', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 684300000.00, 'TXN00000033', 'SUCCESS', '2026-10-25 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(34, 24, 'PAY-2026-0034', 'DEPOSIT', 'BANK_TRANSFER', 20000000.00, 'TXN00000034', 'SUCCESS', '2026-10-08 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(35, 24, 'PAY-2026-0035', 'BANK_DISBURSEMENT', 'BANK_TRANSFER', 631400000.00, 'TXN00000035', 'SUCCESS', '2026-10-12 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(36, 25, 'PAY-2026-0036', 'DEPOSIT', 'CREDIT_CARD', 20000000.00, 'TXN00000036', 'SUCCESS', '2026-11-03 14:00:00', 'Thanh toán tiền cọc giữ xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(37, 25, 'PAY-2026-0037', 'FINAL_SETTLEMENT', 'BANK_TRANSFER', 1095100000.00, 'TXN00000037', 'SUCCESS', '2026-11-07 12:00:00', 'Thanh toán phần còn lại trước bàn giao xe', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(38, 26, 'PAY-2026-0038', 'DEPOSIT', 'BANK_TRANSFER', 20000000.00, 'TXN00000038', 'REFUNDED', '2026-10-31 10:00:00', 'Tiền cọc đã được hoàn trả sau khi hủy đơn', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(39, 27, 'PAY-2026-0039', 'DEPOSIT', 'BANK_TRANSFER', 20000000.00, 'TXN00000039', 'REFUNDED', '2026-10-30 10:00:00', 'Tiền cọc đã được hoàn trả sau khi hủy đơn', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(40, 28, 'PAY-2026-0040', 'DEPOSIT', 'BANK_TRANSFER', 20000000.00, 'TXN00000040', 'REFUNDED', '2026-10-29 10:00:00', 'Tiền cọc đã được hoàn trả sau khi hủy đơn', '2026-11-22 15:43:31', '2026-11-22 15:43:31');

INSERT INTO `promotions` (`id`, `code`, `name`, `description`, `discount_type`, `discount_value`, `max_discount_amount`, `min_order_amount`, `usage_limit`, `used_count`, `start_date`, `end_date`, `audience`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'TET2026', 'Ưu đãi Chào Xuân 2026 - Giảm trực tiếp tiền mặt', 'Chương trình Ưu đãi Chào Xuân 2026 - Giảm trực tiếp tiền mặt áp dụng toàn hệ thống Showroom Kiệt Nhân Auto.', 'FIXED_AMOUNT', 15000000.00, 15000000.00, 400000000.00, 200, 12, '2026-01-01 00:00:00', '2026-12-31 23:59:59', 'PUBLIC', 1, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(2, 'TRAGOP0', 'Hỗ trợ lãi suất trả góp ưu đãi', 'Chương trình Hỗ trợ lãi suất trả góp ưu đãi áp dụng toàn hệ thống Showroom Kiệt Nhân Auto.', 'FIXED_AMOUNT', 10000000.00, 10000000.00, 500000000.00, 150, 8, '2026-03-01 00:00:00', '2026-12-31 23:59:59', 'PUBLIC', 1, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(3, 'PHUKIEN20', 'Tặng gói phụ kiện phim cách nhiệt + camera hành trình', 'Chương trình Tặng gói phụ kiện phim cách nhiệt + camera hành trình áp dụng toàn hệ thống Showroom Kiệt Nhân Auto.', 'GIFT_PACKAGE', 12000000.00, 12000000.00, 450000000.00, 100, 15, '2026-01-01 00:00:00', '2026-12-31 23:59:59', 'PUBLIC', 1, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(4, 'VIP2PERCENT', 'Ưu đãi 2% dành riêng cho thành viên VIP', 'Chương trình Ưu đãi 2% dành riêng cho thành viên VIP áp dụng toàn hệ thống Showroom Kiệt Nhân Auto.', 'PERCENTAGE', 2.00, 35000000.00, 600000000.00, 100, 5, '2026-01-01 00:00:00', '2026-12-31 23:59:59', 'TIER_ONLY', 1, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(5, 'SVIP3PERCENT', 'Ưu đãi 3% dành riêng cho thành viên SVIP', 'Chương trình Ưu đãi 3% dành riêng cho thành viên SVIP áp dụng toàn hệ thống Showroom Kiệt Nhân Auto.', 'PERCENTAGE', 3.00, 50000000.00, 800000000.00, 50, 4, '2026-01-01 00:00:00', '2026-12-31 23:59:59', 'TIER_ONLY', 1, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(6, 'ULVIP50M', 'Đặc quyền ULVIP giảm ngay 50 triệu đồng', 'Chương trình Đặc quyền ULVIP giảm ngay 50 triệu đồng áp dụng toàn hệ thống Showroom Kiệt Nhân Auto.', 'FIXED_AMOUNT', 50000000.00, 50000000.00, 1200000000.00, 30, 3, '2026-01-01 00:00:00', '2026-12-31 23:59:59', 'TIER_ONLY', 1, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(7, 'BAOHIEM1NAM', 'Tặng 1 năm bảo hiểm vật chất thân vỏ', 'Chương trình Tặng 1 năm bảo hiểm vật chất thân vỏ áp dụng toàn hệ thống Showroom Kiệt Nhân Auto.', 'GIFT_PACKAGE', 15000000.00, 15000000.00, 700000000.00, 80, 9, '2026-06-01 00:00:00', '2026-12-31 23:59:59', 'PUBLIC', 1, '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(8, 'BLACKFRIDAY26', 'Siêu khuyến mãi tháng 11 - Giảm 25 triệu', 'Chương trình Siêu khuyến mãi tháng 11 - Giảm 25 triệu áp dụng toàn hệ thống Showroom Kiệt Nhân Auto.', 'FIXED_AMOUNT', 25000000.00, 25000000.00, 750000000.00, 50, 6, '2026-11-01 00:00:00', '2026-11-30 23:59:59', 'PUBLIC', 1, '2026-11-22 15:43:31', '2026-11-22 15:43:31');

INSERT INTO `promotion_tiers` (`id`, `promotion_id`, `membership_tier_id`, `extra_discount_percent`, `created_at`) VALUES
(1, 4, 2, 0.50, '2026-11-22 15:43:31'),
(2, 4, 3, 1.00, '2026-11-22 15:43:31'),
(3, 4, 4, 1.50, '2026-11-22 15:43:31'),
(4, 5, 3, 1.00, '2026-11-22 15:43:31'),
(5, 5, 4, 1.50, '2026-11-22 15:43:31'),
(6, 6, 4, 2.00, '2026-11-22 15:43:31');

INSERT INTO `refunds` (`id`, `payment_id`, `refund_code`, `amount`, `reason`, `bank_account_name`, `bank_account_number`, `bank_name`, `status`, `refunded_at`, `created_at`, `updated_at`) VALUES
(1, 38, 'REF-2026-0001', 20000000.00, 'Hoàn cọc do ngân hàng không duyệt hồ sơ vay trả góp', 'Phạm Văn Linh', '190300000001', 'Vietcombank', 'COMPLETED', '2026-11-03 09:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(2, 39, 'REF-2026-0002', 20000000.00, 'Hoàn cọc do ngân hàng không duyệt hồ sơ vay trả góp', 'Đặng Văn Khoa', '190300000002', 'Vietcombank', 'COMPLETED', '2026-11-02 09:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(3, 40, 'REF-2026-0003', 20000000.00, 'Hoàn cọc do ngân hàng không duyệt hồ sơ vay trả góp', 'Lý Ngọc Linh', '190300000003', 'Vietcombank', 'COMPLETED', '2026-11-01 09:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31');

INSERT INTO `test_drive_bookings` (`id`, `customer_user_id`, `guest_full_name`, `guest_phone`, `sales_user_id`, `trim_id`, `vehicle_id`, `branch_id`, `booking_code`, `scheduled_at`, `duration_minutes`, `driver_license_number`, `customer_notes`, `staff_notes`, `status`, `created_at`, `updated_at`) VALUES
(1, 22, NULL, NULL, 8, 1, 1, 1, 'TD-2026-0001', '2026-11-11 09:00:00', 45, '790123450001', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CONFIRMED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(2, 23, NULL, NULL, 9, 2, 2, 2, 'TD-2026-0002', '2026-11-12 09:00:00', 45, '790123450002', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'COMPLETED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(3, 24, NULL, NULL, 10, 3, 3, 3, 'TD-2026-0003', '2026-11-13 09:00:00', 45, '790123450003', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CANCELLED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(4, 25, NULL, NULL, 11, 4, 4, 4, 'TD-2026-0004', '2026-11-14 09:00:00', 45, '790123450004', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'NO_SHOW', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(5, NULL, 'Khách Vãng Lai 5', '0988112205', 12, 5, 5, 5, 'TD-2026-0005', '2026-11-15 09:00:00', 45, '790123450005', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'PENDING', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(6, 27, NULL, NULL, 13, 6, 6, 1, 'TD-2026-0006', '2026-11-16 09:00:00', 45, '790123450006', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CONFIRMED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(7, 28, NULL, NULL, 14, 7, 7, 2, 'TD-2026-0007', '2026-11-17 09:00:00', 45, '790123450007', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'COMPLETED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(8, 29, NULL, NULL, 15, 8, 8, 3, 'TD-2026-0008', '2026-11-18 09:00:00', 45, '790123450008', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CANCELLED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(9, 30, NULL, NULL, 16, 9, 9, 4, 'TD-2026-0009', '2026-11-19 09:00:00', 45, '790123450009', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'NO_SHOW', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(10, NULL, 'Khách Vãng Lai 10', '0988112210', 7, 10, 10, 5, 'TD-2026-0010', '2026-11-20 09:00:00', 45, '790123450010', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'PENDING', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(11, 32, NULL, NULL, 8, 11, 11, 1, 'TD-2026-0011', '2026-11-21 09:00:00', 45, '790123450011', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CONFIRMED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(12, 33, NULL, NULL, 9, 12, 12, 2, 'TD-2026-0012', '2026-11-22 09:00:00', 45, '790123450012', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'COMPLETED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(13, 34, NULL, NULL, 10, 13, 13, 3, 'TD-2026-0013', '2026-11-23 09:00:00', 45, '790123450013', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CANCELLED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(14, 35, NULL, NULL, 11, 14, 14, 4, 'TD-2026-0014', '2026-11-24 09:00:00', 45, '790123450014', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'NO_SHOW', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(15, NULL, 'Khách Vãng Lai 15', '0988112215', 12, 15, 15, 5, 'TD-2026-0015', '2026-11-25 09:00:00', 45, '790123450015', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'PENDING', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(16, 37, NULL, NULL, 13, 16, 16, 1, 'TD-2026-0016', '2026-11-26 09:00:00', 45, '790123450016', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CONFIRMED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(17, 38, NULL, NULL, 14, 17, 17, 2, 'TD-2026-0017', '2026-11-27 09:00:00', 45, '790123450017', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'COMPLETED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(18, 39, NULL, NULL, 15, 18, 18, 3, 'TD-2026-0018', '2026-11-28 09:00:00', 45, '790123450018', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CANCELLED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(19, 40, NULL, NULL, 16, 19, 19, 4, 'TD-2026-0019', '2026-11-29 09:00:00', 45, '790123450019', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'NO_SHOW', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(20, NULL, 'Khách Vãng Lai 20', '0988112220', 7, 20, 20, 5, 'TD-2026-0020', '2026-11-30 09:00:00', 45, '790123450020', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'PENDING', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(21, 42, NULL, NULL, 8, 21, 21, 1, 'TD-2026-0021', '2026-12-01 09:00:00', 45, '790123450021', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CONFIRMED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(22, 43, NULL, NULL, 9, 22, 22, 2, 'TD-2026-0022', '2026-12-02 09:00:00', 45, '790123450022', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'COMPLETED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(23, 44, NULL, NULL, 10, 23, 23, 3, 'TD-2026-0023', '2026-12-03 09:00:00', 45, '790123450023', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'CANCELLED', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(24, 45, NULL, NULL, 11, 24, 24, 4, 'TD-2026-0024', '2026-12-04 09:00:00', 45, '790123450024', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'NO_SHOW', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(25, NULL, 'Khách Vãng Lai 25', '0988112225', 12, 25, 25, 5, 'TD-2026-0025', '2026-12-05 09:00:00', 45, '790123450025', 'Muốn trải nghiệm cảm giác lái và độ cách âm.', 'Đã xác nhận lịch với khách qua điện thoại.', 'PENDING', '2026-11-22 15:43:31', '2026-11-22 15:43:31');

INSERT INTO `vehicle_holds` (`id`, `vehicle_id`, `customer_user_id`, `sales_user_id`, `hold_code`, `deposit_required`, `hold_reason`, `status`, `expires_at`, `created_at`, `updated_at`) VALUES
(1, 61, 21, 7, 'HOLD-2026-0001', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-16 09:00:00', '2026-11-15 09:00:00', '2026-11-22 15:43:31'),
(2, 62, 22, 8, 'HOLD-2026-0002', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-26 09:00:00', '2026-10-25 09:00:00', '2026-11-22 15:43:31'),
(3, 63, 23, 9, 'HOLD-2026-0003', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-31 09:00:00', '2026-10-30 09:00:00', '2026-11-22 15:43:31'),
(4, 64, 24, 10, 'HOLD-2026-0004', 50000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-15 09:00:00', '2026-11-14 09:00:00', '2026-11-22 15:43:31'),
(5, 65, 25, 11, 'HOLD-2026-0005', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-14 09:00:00', '2026-11-13 09:00:00', '2026-11-22 15:43:31'),
(6, 66, 26, 12, 'HOLD-2026-0006', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-11 09:00:00', '2026-10-10 09:00:00', '2026-11-22 15:43:31'),
(7, 67, 27, 13, 'HOLD-2026-0007', 50000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-11 09:00:00', '2026-11-10 09:00:00', '2026-11-22 15:43:31'),
(8, 68, 28, 14, 'HOLD-2026-0008', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-03 09:00:00', '2026-11-02 09:00:00', '2026-11-22 15:43:31'),
(9, 69, 29, 15, 'HOLD-2026-0009', 50000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-06 09:00:00', '2026-11-05 09:00:00', '2026-11-22 15:43:31'),
(10, 70, 30, 16, 'HOLD-2026-0010', 50000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-07 09:00:00', '2026-11-06 09:00:00', '2026-11-22 15:43:31'),
(11, 71, 31, 7, 'HOLD-2026-0011', 50000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-03 09:00:00', '2026-11-02 09:00:00', '2026-11-22 15:43:31'),
(12, 72, 32, 8, 'HOLD-2026-0012', 50000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-14 09:00:00', '2026-11-13 09:00:00', '2026-11-22 15:43:31'),
(13, 73, 33, 9, 'HOLD-2026-0013', 50000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-22 09:00:00', '2026-10-21 09:00:00', '2026-11-22 15:43:31'),
(14, 74, 34, 10, 'HOLD-2026-0014', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-06 09:00:00', '2026-11-05 09:00:00', '2026-11-22 15:43:31'),
(15, 75, 35, 11, 'HOLD-2026-0015', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-10 09:00:00', '2026-11-09 09:00:00', '2026-11-22 15:43:31'),
(16, 76, 36, 12, 'HOLD-2026-0016', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-19 09:00:00', '2026-10-18 09:00:00', '2026-11-22 15:43:31'),
(17, 77, 37, 13, 'HOLD-2026-0017', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-13 09:00:00', '2026-10-12 09:00:00', '2026-11-22 15:43:31'),
(18, 78, 38, 14, 'HOLD-2026-0018', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-01 09:00:00', '2026-10-31 09:00:00', '2026-11-22 15:43:31'),
(19, 79, 39, 15, 'HOLD-2026-0019', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-03 09:00:00', '2026-11-02 09:00:00', '2026-11-22 15:43:31'),
(20, 80, 40, 16, 'HOLD-2026-0020', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-24 09:00:00', '2026-10-23 09:00:00', '2026-11-22 15:43:31'),
(21, 81, 41, 7, 'HOLD-2026-0021', 50000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-09 09:00:00', '2026-10-08 09:00:00', '2026-11-22 15:43:31'),
(22, 82, 42, 8, 'HOLD-2026-0022', 50000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-17 09:00:00', '2026-10-16 09:00:00', '2026-11-22 15:43:31'),
(23, 83, 43, 9, 'HOLD-2026-0023', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-22 09:00:00', '2026-10-21 09:00:00', '2026-11-22 15:43:31'),
(24, 84, 44, 10, 'HOLD-2026-0024', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-10-09 09:00:00', '2026-10-08 09:00:00', '2026-11-22 15:43:31'),
(25, 85, 45, 11, 'HOLD-2026-0025', 20000000.00, 'Khách hàng giữ xe làm thủ tục cọc và hồ sơ vay', 'CONVERTED_TO_ORDER', '2026-11-04 09:00:00', '2026-11-03 09:00:00', '2026-11-22 15:43:31'),
(26, 1, 21, 7, 'HOLD-2026-0026', 20000000.00, 'Khách hàng đang giữ xe chờ xem trực tiếp cuối tuần', 'ACTIVE', '2026-11-25 09:00:00', '2026-11-20 09:00:00', '2026-11-22 15:43:31'),
(27, 2, 22, 8, 'HOLD-2026-0027', 20000000.00, 'Khách hàng đang giữ xe chờ xem trực tiếp cuối tuần', 'ACTIVE', '2026-11-25 09:00:00', '2026-11-20 09:00:00', '2026-11-22 15:43:31'),
(28, 3, 23, 9, 'HOLD-2026-0028', 20000000.00, 'Khách hàng đang giữ xe chờ xem trực tiếp cuối tuần', 'ACTIVE', '2026-11-25 09:00:00', '2026-11-20 09:00:00', '2026-11-22 15:43:31'),
(29, 4, 24, 10, 'HOLD-2026-0029', 20000000.00, 'Khách hàng đang giữ xe chờ xem trực tiếp cuối tuần', 'ACTIVE', '2026-11-25 09:00:00', '2026-11-20 09:00:00', '2026-11-22 15:43:31'),
(30, 5, 25, 11, 'HOLD-2026-0030', 20000000.00, 'Khách hàng đang giữ xe chờ xem trực tiếp cuối tuần', 'ACTIVE', '2026-11-25 09:00:00', '2026-11-20 09:00:00', '2026-11-22 15:43:31'),
(31, 6, 26, 10, 'HOLD-2026-0031', 20000000.00, 'Giữ xe tư vấn tài chính', 'EXPIRED', '2026-11-15 09:00:00', '2026-11-14 09:00:00', '2026-11-22 15:43:31'),
(32, 7, 27, 11, 'HOLD-2026-0032', 20000000.00, 'Giữ xe tư vấn tài chính', 'RELEASED', '2026-11-15 09:00:00', '2026-11-14 09:00:00', '2026-11-22 15:43:31'),
(33, 8, 28, 12, 'HOLD-2026-0033', 20000000.00, 'Giữ xe tư vấn tài chính', 'CANCELLED', '2026-11-15 09:00:00', '2026-11-14 09:00:00', '2026-11-22 15:43:31'),
(34, 9, 29, 13, 'HOLD-2026-0034', 20000000.00, 'Giữ xe tư vấn tài chính', 'EXPIRED', '2026-11-15 09:00:00', '2026-11-14 09:00:00', '2026-11-22 15:43:31'),
(35, 10, 30, 14, 'HOLD-2026-0035', 20000000.00, 'Giữ xe tư vấn tài chính', 'RELEASED', '2026-11-15 09:00:00', '2026-11-14 09:00:00', '2026-11-22 15:43:31');

COMMIT;

-- Khóa ngoại nội bộ

ALTER TABLE `cart_items`
  ADD CONSTRAINT `cart_items_cart_id_foreign` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`) ON DELETE CASCADE;

ALTER TABLE `handovers`
  ADD CONSTRAINT `fk_handovers_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON UPDATE CASCADE;

ALTER TABLE `invoices`
  ADD CONSTRAINT `fk_invoices_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON UPDATE CASCADE;

ALTER TABLE `orders`
  ADD CONSTRAINT `fk_orders_vehicle_hold` FOREIGN KEY (`vehicle_hold_id`,`vehicle_id`,`customer_user_id`) REFERENCES `vehicle_holds` (`id`, `vehicle_id`, `customer_user_id`);

ALTER TABLE `order_promotions`
  ADD CONSTRAINT `fk_order_promotions_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_order_promotions_promotion` FOREIGN KEY (`promotion_id`) REFERENCES `promotions` (`id`) ON UPDATE CASCADE;

ALTER TABLE `payments`
  ADD CONSTRAINT `fk_payments_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON UPDATE CASCADE;

ALTER TABLE `promotion_tiers`
  ADD CONSTRAINT `fk_promotion_tiers_promotion` FOREIGN KEY (`promotion_id`) REFERENCES `promotions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE `refunds`
  ADD CONSTRAINT `fk_refunds_payment` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`id`) ON UPDATE CASCADE;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
