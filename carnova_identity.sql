-- CarNova | Tách từ thltw_kiet_nhan_24g (1).sql.
-- Import vào database trống bằng MariaDB.
-- Các tham chiếu liên service vẫn giữ nguyên giá trị ID.
CREATE DATABASE IF NOT EXISTS `carnova_identity` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `carnova_identity`;

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- Cấu trúc bảng

CREATE TABLE `audit_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `action` varchar(100) NOT NULL COMMENT 'CREATE, UPDATE, DELETE, PRICE_CHANGE, STATUS_CHANGE...',
  `entity_table` varchar(100) NOT NULL,
  `entity_id` bigint(20) UNSIGNED DEFAULT NULL,
  `old_values` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`old_values`)),
  `new_values` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`new_values`)),
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `membership_tiers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `code` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `sort_order` smallint(5) UNSIGNED NOT NULL,
  `min_points` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `min_spend` decimal(18,2) NOT NULL DEFAULT 0.00,
  `discount_percent` decimal(5,2) NOT NULL DEFAULT 0.00,
  `benefits` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`benefits`)),
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `roles` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `code` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `permissions` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`permissions`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `membership_tier_id` bigint(20) UNSIGNED DEFAULT NULL,
  `full_name` varchar(150) NOT NULL,
  `email` varchar(150) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `reset_token` varchar(100) DEFAULT NULL,
  `reset_expires` datetime DEFAULT NULL,
  `avatar_url` varchar(500) DEFAULT NULL,
  `identity_number` varchar(30) DEFAULT NULL COMMENT 'CCCD/CMND/Hộ chiếu phục vụ hợp đồng mua xe',
  `address` varchar(300) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `loyalty_points` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `status` enum('ACTIVE','INACTIVE','LOCKED','PENDING') NOT NULL DEFAULT 'ACTIVE',
  `email_verified_at` datetime DEFAULT NULL,
  `last_login_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_roles` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `role_id` bigint(20) UNSIGNED NOT NULL,
  `assigned_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Chỉ mục

ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_audit_logs_user` (`user_id`),
  ADD KEY `idx_audit_logs_entity` (`entity_table`,`entity_id`);

ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

ALTER TABLE `membership_tiers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_membership_tiers_code` (`code`),
  ADD UNIQUE KEY `uk_membership_tiers_sort` (`sort_order`);

ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_roles_code` (`code`);

ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_users_email` (`email`),
  ADD UNIQUE KEY `uk_users_phone` (`phone`),
  ADD KEY `idx_users_membership_tier` (`membership_tier_id`);

ALTER TABLE `user_roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_user_roles` (`user_id`,`role_id`),
  ADD KEY `fk_user_roles_role` (`role_id`);

-- AUTO_INCREMENT

ALTER TABLE `audit_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

ALTER TABLE `membership_tiers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

ALTER TABLE `roles`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=55;

ALTER TABLE `user_roles`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=55;

-- Dữ liệu gốc

START TRANSACTION;

INSERT INTO `audit_logs` (`id`, `user_id`, `action`, `entity_table`, `entity_id`, `old_values`, `new_values`, `ip_address`, `user_agent`, `created_at`) VALUES
(1, 15, 'UPDATE', 'listings', 1, NULL, '{\"id\": 1}', '192.168.1.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(2, 8, 'PRICE_CHANGE', 'orders', 2, '{\"listed_price\": 850000000}', '{\"listed_price\": 829000000}', '192.168.1.12', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(3, 9, 'STATUS_CHANGE', 'vehicle_holds', 3, '{\"status\": \"IN_STOCK\"}', '{\"status\": \"LISTED\"}', '192.168.1.13', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(4, 2, 'CREATE', 'vehicles', 4, NULL, '{\"id\": 4}', '192.168.1.14', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(5, 7, 'UPDATE', 'listings', 5, NULL, '{\"id\": 5}', '192.168.1.15', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(6, 12, 'PRICE_CHANGE', 'orders', 6, '{\"listed_price\": 850000000}', '{\"listed_price\": 829000000}', '192.168.1.16', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(7, 5, 'STATUS_CHANGE', 'vehicle_holds', 7, '{\"status\": \"IN_STOCK\"}', '{\"status\": \"LISTED\"}', '192.168.1.17', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(8, 9, 'CREATE', 'vehicles', 8, NULL, '{\"id\": 8}', '192.168.1.18', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(9, 11, 'UPDATE', 'listings', 9, NULL, '{\"id\": 9}', '192.168.1.19', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(10, 6, 'PRICE_CHANGE', 'orders', 10, '{\"listed_price\": 850000000}', '{\"listed_price\": 829000000}', '192.168.1.20', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(11, 15, 'STATUS_CHANGE', 'vehicle_holds', 11, '{\"status\": \"IN_STOCK\"}', '{\"status\": \"LISTED\"}', '192.168.1.21', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(12, 14, 'CREATE', 'vehicles', 12, NULL, '{\"id\": 12}', '192.168.1.22', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(13, 8, 'UPDATE', 'listings', 13, NULL, '{\"id\": 13}', '192.168.1.23', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(14, 14, 'PRICE_CHANGE', 'orders', 14, '{\"listed_price\": 850000000}', '{\"listed_price\": 829000000}', '192.168.1.24', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(15, 12, 'STATUS_CHANGE', 'vehicle_holds', 15, '{\"status\": \"IN_STOCK\"}', '{\"status\": \"LISTED\"}', '192.168.1.25', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(16, 4, 'CREATE', 'vehicles', 16, NULL, '{\"id\": 16}', '192.168.1.26', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(17, 12, 'UPDATE', 'listings', 17, NULL, '{\"id\": 17}', '192.168.1.27', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(18, 5, 'PRICE_CHANGE', 'orders', 18, '{\"listed_price\": 850000000}', '{\"listed_price\": 829000000}', '192.168.1.28', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(19, 14, 'STATUS_CHANGE', 'vehicle_holds', 19, '{\"status\": \"IN_STOCK\"}', '{\"status\": \"LISTED\"}', '192.168.1.29', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(20, 1, 'CREATE', 'vehicles', 20, NULL, '{\"id\": 20}', '192.168.1.30', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(21, 7, 'UPDATE', 'listings', 21, NULL, '{\"id\": 21}', '192.168.1.31', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(22, 12, 'PRICE_CHANGE', 'orders', 22, '{\"listed_price\": 850000000}', '{\"listed_price\": 829000000}', '192.168.1.32', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(23, 4, 'STATUS_CHANGE', 'vehicle_holds', 23, '{\"status\": \"IN_STOCK\"}', '{\"status\": \"LISTED\"}', '192.168.1.33', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(24, 5, 'CREATE', 'vehicles', 24, NULL, '{\"id\": 24}', '192.168.1.34', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(25, 15, 'UPDATE', 'listings', 25, NULL, '{\"id\": 25}', '192.168.1.35', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(26, 9, 'PRICE_CHANGE', 'orders', 26, '{\"listed_price\": 850000000}', '{\"listed_price\": 829000000}', '192.168.1.36', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(27, 2, 'STATUS_CHANGE', 'vehicle_holds', 27, '{\"status\": \"IN_STOCK\"}', '{\"status\": \"LISTED\"}', '192.168.1.37', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(28, 13, 'CREATE', 'vehicles', 28, NULL, '{\"id\": 28}', '192.168.1.38', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(29, 11, 'UPDATE', 'listings', 29, NULL, '{\"id\": 29}', '192.168.1.39', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32'),
(30, 14, 'PRICE_CHANGE', 'orders', 30, '{\"listed_price\": 850000000}', '{\"listed_price\": 829000000}', '192.168.1.40', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0.0.0', '2026-11-22 15:43:32');

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('laravel-cache-5c785c036466adea360111aa28563bfd556b5fba', 'i:1;', 1796649408),
('laravel-cache-5c785c036466adea360111aa28563bfd556b5fba:timer', 'i:1796649408;', 1796649408),
('laravel-cache-c5b76da3e608d34edb07244cd9b875ee86906328', 'i:2;', 1796641454),
('laravel-cache-c5b76da3e608d34edb07244cd9b875ee86906328:timer', 'i:1796641454;', 1796641454);

INSERT INTO `membership_tiers` (`id`, `code`, `name`, `sort_order`, `min_points`, `min_spend`, `discount_percent`, `benefits`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'STANDARD', 'Thường', 1, 0, 0.00, 0.00, NULL, 1, '2026-11-17 11:47:33', '2026-11-17 11:47:33'),
(2, 'VIP', 'VIP', 2, 0, 0.00, 0.00, NULL, 1, '2026-11-17 11:47:33', '2026-11-17 11:47:33'),
(3, 'SVIP', 'SVIP', 3, 0, 0.00, 0.00, NULL, 1, '2026-11-17 11:47:33', '2026-11-17 11:47:33'),
(4, 'ULVIP', 'ULVIP', 4, 0, 0.00, 0.00, NULL, 1, '2026-11-17 11:47:33', '2026-11-17 11:47:33');

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2026_11_30_131814_add_deleted_at_to_nhan_tables', 1),
(2, '2026_11_17_131127_create_personal_access_tokens_table', 2),
(3, '0001_01_01_000001_create_cache_table', 3),
(4, '2026_12_06_000001_add_otp_columns_to_users_table', 4),
(5, '2026_12_07_000001_create_carts_tables', 5);

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(1, 'App\\Models\\User', 51, 'api-token', '8764358ac08ef36d05be49e1e46047b55264ea322ce8d3336d684611bfcb53e9', '[\"*\"]', NULL, NULL, '2026-12-01 05:47:52', '2026-12-01 05:47:52'),
(2, 'App\\Models\\User', 1, 'api-token', 'c8340a08a7fcbee15f509389c68b4293d9b29675037bf29085d704519ec6b701', '[\"*\"]', NULL, NULL, '2026-12-01 05:57:34', '2026-12-01 05:57:34'),
(3, 'App\\Models\\User', 1, 'api-token', '911fd9a71dbe057c3ff8df91951aa9e6b12563bfb7e7cf9f936a8e69499ee3cd', '[\"*\"]', NULL, NULL, '2026-12-01 05:59:05', '2026-12-01 05:59:05'),
(4, 'App\\Models\\User', 1, 'api-token', 'ec81590090ff8f8df585caa3f5e484a4b7f1cb8b5bb890b1943d2714682be527', '[\"*\"]', '2026-12-01 06:00:52', NULL, '2026-12-01 05:59:20', '2026-12-01 06:00:52'),
(5, 'App\\Models\\User', 52, 'api-token', 'ab8d5685cdf6b6065e5eab6a99daf70428c4e79e92e50e9c5eb40c7882be54ea', '[\"*\"]', NULL, NULL, '2026-12-07 01:07:34', '2026-12-07 01:07:34'),
(11, 'App\\Models\\User', 54, 'api-token', '5b685904c5cb6362254178b26cf77cc8fe4d2f48614d00046f2f79981b88ced0', '[\"*\"]', NULL, NULL, '2026-12-07 03:25:56', '2026-12-07 03:25:56'),
(13, 'App\\Models\\User', 54, 'api-token', 'ccc4cb4a2710b932f2b997c2b56adfca6274179b9061bcd802be27a2b782d84d', '[\"*\"]', '2026-12-07 03:29:08', NULL, '2026-12-07 03:29:01', '2026-12-07 03:29:08'),
(14, 'App\\Models\\User', 53, 'api-token', 'bac14e2447a851cbcea0fa22668f125a2d4f990ba61f079d9843e8051cdba398', '[\"*\"]', '2026-12-07 04:04:06', NULL, '2026-12-07 04:02:43', '2026-12-07 04:04:06'),
(15, 'App\\Models\\User', 53, 'api-token', '2361d9820f69c9619edf4f47860217acad87262869910e7a3a9e5444cfa09634', '[\"*\"]', NULL, NULL, '2026-12-07 04:04:24', '2026-12-07 04:04:24'),
(16, 'App\\Models\\User', 53, 'api-token', '8558a2842e558609a77c4e2f6b720334a5dff8e9d67080ec16c4d6f2e626a3d3', '[\"*\"]', '2026-12-07 06:16:48', NULL, '2026-12-07 06:15:49', '2026-12-07 06:16:48');

INSERT INTO `roles` (`id`, `code`, `name`, `description`, `permissions`, `created_at`, `updated_at`) VALUES
(1, 'ROLE_ADMIN', 'Quản trị viên hệ thống', 'Toàn quyền quản lý hệ thống và cấu hình', NULL, '2026-11-17 11:47:33', '2026-11-17 11:47:33'),
(2, 'ROLE_BRANCH_MANAGER', 'Giám đốc Showroom', 'Quản lý kho xe, nhân sự và doanh thu chi nhánh', NULL, '2026-11-17 11:47:33', '2026-11-17 11:47:33'),
(3, 'ROLE_SALES', 'Chuyên viên Tư vấn Bán hàng', 'Quản lý khách hàng, lịch lái thử, giữ xe và lên đơn hàng', NULL, '2026-11-17 11:47:33', '2026-11-17 11:47:33'),
(4, 'ROLE_INSPECTOR', 'Kỹ thuật viên Kiểm định', 'Thực hiện kiểm định 176 hạng mục và PDI trước giao xe', NULL, '2026-11-17 11:47:33', '2026-11-17 11:47:33'),
(5, 'ROLE_CUSTOMER', 'Khách hàng', 'Tìm kiếm xe, lưu yêu thích, đặt lịch lái thử và đặt cọc mua xe', NULL, '2026-11-17 11:47:33', '2026-11-17 11:47:33');

INSERT INTO `users` (`id`, `membership_tier_id`, `full_name`, `email`, `phone`, `password_hash`, `reset_token`, `reset_expires`, `avatar_url`, `identity_number`, `address`, `city`, `loyalty_points`, `status`, `email_verified_at`, `last_login_at`, `created_at`, `updated_at`) VALUES
(1, NULL, 'Quản trị viên Hệ thống', 'admin@kietnhanauto.vn', '0901000001', '$2y$12$p09wSDRDMfkuU9Snr7kat.cpzHJVrWNhybuJclJoOG4XQCTjKt3SC', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user1', '030148302352', '385 Trần Duy Hưng, Đà Nẵng', 'Đà Nẵng', 0, 'ACTIVE', '2026-12-01 12:11:36', '2026-12-01 12:59:20', '2026-11-22 15:43:31', '2026-12-01 05:59:20'),
(2, NULL, 'Vũ Xuân Bình', 'manager1@kietnhanauto.vn', '0902000001', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user2', '039517257793', '297 Nguyễn Văn Cừ, Cần Thơ', 'Cần Thơ', 0, 'ACTIVE', '2026-06-08 09:00:00', '2026-11-20 08:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(3, NULL, 'Trần Văn Long', 'manager2@kietnhanauto.vn', '0902000002', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user3', '023144987214', '183 Võ Văn Kiệt, Cần Thơ', 'Cần Thơ', 0, 'ACTIVE', '2026-09-17 09:00:00', '2026-11-19 20:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(4, NULL, 'Hồ Văn Dương', 'manager3@kietnhanauto.vn', '0902000003', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user4', '095948432494', '354 Nguyễn Văn Linh, Đà Nẵng', 'Đà Nẵng', 0, 'ACTIVE', '2026-08-21 09:00:00', '2026-11-17 23:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(5, NULL, 'Ngô Ngọc Huy', 'manager4@kietnhanauto.vn', '0902000004', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user5', '089530333730', '164 Nguyễn Văn Linh, Đà Nẵng', 'Đà Nẵng', 0, 'ACTIVE', '2026-08-20 09:00:00', '2026-11-17 16:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(6, NULL, 'Lý Quốc Long', 'manager5@kietnhanauto.vn', '0902000005', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user6', '024500717063', '372 Trần Duy Hưng, Đà Nẵng', 'Đà Nẵng', 0, 'ACTIVE', '2026-10-11 09:00:00', '2026-11-20 07:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(7, NULL, 'Đỗ Anh Bình', 'sales01@kietnhanauto.vn', '0903000001', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user7', '039671292644', '228 Võ Văn Kiệt, Đà Nẵng', 'Đà Nẵng', 0, 'ACTIVE', '2026-10-22 09:00:00', '2026-11-17 09:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(8, NULL, 'Võ Phương Huy', 'sales02@kietnhanauto.vn', '0903000002', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user8', '029650215876', '57 Lê Duẩn, Bình Dương', 'Bình Dương', 0, 'ACTIVE', '2026-07-26 09:00:00', '2026-11-19 05:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(9, NULL, 'Lý Anh Khoa', 'sales03@kietnhanauto.vn', '0903000003', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user9', '067912897786', '350 Võ Văn Kiệt, Bình Dương', 'Bình Dương', 0, 'ACTIVE', '2026-07-03 09:00:00', '2026-11-19 00:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(10, NULL, 'Hoàng Đức Tâm', 'sales04@kietnhanauto.vn', '0903000004', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user10', '069795462807', '348 Lê Lợi, TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', 0, 'ACTIVE', '2026-10-31 09:00:00', '2026-11-20 06:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(11, NULL, 'Đỗ Hữu Huy', 'sales05@kietnhanauto.vn', '0903000005', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user11', '041475613361', '73 Lê Lợi, TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', 0, 'ACTIVE', '2026-10-26 09:00:00', '2026-11-19 08:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(12, NULL, 'Ngô Hữu Trang', 'sales06@kietnhanauto.vn', '0903000006', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user12', '071381597511', '173 Lê Duẩn, Hà Nội', 'Hà Nội', 0, 'ACTIVE', '2026-07-19 09:00:00', '2026-11-17 11:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(13, NULL, 'Võ Hữu Trang', 'sales07@kietnhanauto.vn', '0903000007', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user13', '091882398559', '158 Cách Mạng Tháng 8, Hà Nội', 'Hà Nội', 0, 'ACTIVE', '2026-09-20 09:00:00', '2026-11-20 06:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(14, NULL, 'Lý Quốc Quân', 'sales08@kietnhanauto.vn', '0903000008', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user14', '054948719241', '217 Lê Lợi, Hải Phòng', 'Hải Phòng', 0, 'ACTIVE', '2026-07-17 09:00:00', '2026-11-20 05:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(15, NULL, 'Hồ Anh Khánh', 'sales09@kietnhanauto.vn', '0903000009', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user15', '011552179685', '374 Võ Văn Kiệt, Bình Dương', 'Bình Dương', 0, 'ACTIVE', '2026-10-08 09:00:00', '2026-11-19 15:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(16, NULL, 'Trần Thị Vy', 'sales10@kietnhanauto.vn', '0903000010', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user16', '075688879534', '348 Nguyễn Văn Cừ, Bình Dương', 'Bình Dương', 0, 'ACTIVE', '2026-06-25 09:00:00', '2026-11-18 08:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(17, NULL, 'Đỗ Ngọc Dương', 'inspector01@kietnhanauto.vn', '0904000001', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user17', '048519857286', '416 Lê Duẩn, Đồng Nai', 'Đồng Nai', 0, 'ACTIVE', '2026-09-01 09:00:00', '2026-11-20 06:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(18, NULL, 'Huỳnh Thanh Thảo', 'inspector02@kietnhanauto.vn', '0904000002', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user18', '041233040343', '33 Cách Mạng Tháng 8, Cần Thơ', 'Cần Thơ', 0, 'ACTIVE', '2026-07-17 09:00:00', '2026-11-18 00:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(19, NULL, 'Hồ Anh Dương', 'inspector03@kietnhanauto.vn', '0904000003', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user19', '076299449085', '308 Phạm Văn Đồng, Đà Nẵng', 'Đà Nẵng', 0, 'ACTIVE', '2026-06-11 09:00:00', '2026-11-19 06:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(20, NULL, 'Hoàng Phương Phúc', 'inspector04@kietnhanauto.vn', '0904000004', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user20', '016695202835', '245 Võ Văn Kiệt, Cần Thơ', 'Cần Thơ', 0, 'ACTIVE', '2026-08-17 09:00:00', '2026-11-20 08:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(21, 4, 'Phan Ngọc Tuấn', 'khachhang01@gmail.com', '0910000021', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user21', '048410134627', '188 Nguyễn Văn Cừ, Đà Nẵng', 'Đà Nẵng', 4644, 'ACTIVE', '2026-09-29 09:00:00', '2026-11-19 15:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(22, 2, 'Bùi Gia Phúc', 'khachhang02@gmail.com', '0910000022', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user22', '039565785087', '368 Cách Mạng Tháng 8, Hà Nội', 'Hà Nội', 1975, 'ACTIVE', '2026-09-06 09:00:00', '2026-11-17 16:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(23, 1, 'Dương Hữu Sơn', 'khachhang03@gmail.com', '0910000023', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user23', '076399294414', '235 Nguyễn Văn Cừ, Đà Nẵng', 'Đà Nẵng', 3, 'ACTIVE', '2026-09-22 09:00:00', '2026-11-17 16:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(24, 3, 'Đỗ Đức Hùng', 'khachhang04@gmail.com', '0910000024', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user24', '087836030453', '191 Cầu Giấy, Hải Phòng', 'Hải Phòng', 3178, 'ACTIVE', '2026-10-20 09:00:00', '2026-11-18 21:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(25, 1, 'Ngô Xuân Dương', 'khachhang05@gmail.com', '0910000025', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user25', '019631524272', '81 Lê Duẩn, Đồng Nai', 'Đồng Nai', 302, 'ACTIVE', '2026-07-09 09:00:00', '2026-11-18 02:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(26, 1, 'Ngô Thị Thảo', 'khachhang06@gmail.com', '0910000026', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user26', '039172212165', '283 Cầu Giấy, Đồng Nai', 'Đồng Nai', 717, 'ACTIVE', '2026-10-20 09:00:00', '2026-11-19 15:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(27, 3, 'Phạm Đức Dương', 'khachhang07@gmail.com', '0910000027', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user27', '069903257500', '236 Cách Mạng Tháng 8, Bình Dương', 'Bình Dương', 3363, 'ACTIVE', '2026-05-25 09:00:00', '2026-11-18 02:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(28, 4, 'Đặng Quốc Vy', 'khachhang08@gmail.com', '0910000028', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user28', '035842102921', '93 Nguyễn Văn Linh, TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', 4857, 'ACTIVE', '2026-09-30 09:00:00', '2026-11-18 06:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(29, 2, 'Huỳnh Phương Bình', 'khachhang09@gmail.com', '0910000029', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user29', '018561197185', '254 Nguyễn Văn Linh, Bình Dương', 'Bình Dương', 1814, 'ACTIVE', '2026-06-25 09:00:00', '2026-11-18 22:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(30, 1, 'Hoàng Hữu Nhi', 'khachhang10@gmail.com', '0910000030', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user30', '080348765175', '381 Phạm Văn Đồng, Hà Nội', 'Hà Nội', 96, 'ACTIVE', '2026-11-07 09:00:00', '2026-11-19 19:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(31, 3, 'Bùi Thị Kiệt', 'khachhang11@gmail.com', '0910000031', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user31', '011619564659', '305 Nguyễn Huệ, Cần Thơ', 'Cần Thơ', 3104, 'ACTIVE', '2026-08-11 09:00:00', '2026-11-19 21:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(32, 2, 'Ngô Anh Tuấn', 'khachhang12@gmail.com', '0910000032', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user32', '069775722559', '439 Nguyễn Huệ, Đồng Nai', 'Đồng Nai', 1845, 'ACTIVE', '2026-06-29 09:00:00', '2026-11-19 13:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(33, 1, 'Lê Thị Bình', 'khachhang13@gmail.com', '0910000033', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user33', '013364200849', '260 Trần Duy Hưng, Bình Dương', 'Bình Dương', 771, 'ACTIVE', '2026-07-12 09:00:00', '2026-11-17 10:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(34, 1, 'Dương Quốc Huy', 'khachhang14@gmail.com', '0910000034', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user34', '096961895038', '424 Nguyễn Huệ, Cần Thơ', 'Cần Thơ', 448, 'ACTIVE', '2026-10-13 09:00:00', '2026-11-19 18:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(35, 4, 'Huỳnh Xuân Sơn', 'khachhang15@gmail.com', '0910000035', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user35', '078366790683', '199 Cầu Giấy, Cần Thơ', 'Cần Thơ', 5057, 'ACTIVE', '2026-10-19 09:00:00', '2026-11-18 18:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(36, 2, 'Ngô Phương Long', 'khachhang16@gmail.com', '0910000036', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user36', '052310753759', '12 Phạm Văn Đồng, TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', 1904, 'ACTIVE', '2026-08-10 09:00:00', '2026-11-20 00:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(37, 1, 'Lý Gia Khánh', 'khachhang17@gmail.com', '0910000037', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user37', '025294986835', '88 Trần Duy Hưng, Đồng Nai', 'Đồng Nai', 9, 'ACTIVE', '2026-10-20 09:00:00', '2026-11-20 06:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(38, 1, 'Ngô Xuân Phúc', 'khachhang18@gmail.com', '0910000038', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user38', '034140377958', '165 Trần Duy Hưng, Hải Phòng', 'Hải Phòng', 825, 'ACTIVE', '2026-06-30 09:00:00', '2026-11-19 03:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(39, 2, 'Nguyễn Ngọc Trang', 'khachhang19@gmail.com', '0910000039', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user39', '087242603745', '85 Cách Mạng Tháng 8, Hải Phòng', 'Hải Phòng', 1614, 'ACTIVE', '2026-10-24 09:00:00', '2026-11-19 06:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(40, 1, 'Vũ Ngọc Hùng', 'khachhang20@gmail.com', '0910000040', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user40', '033969037684', '95 Cầu Giấy, Hải Phòng', 'Hải Phòng', 263, 'ACTIVE', '2026-09-01 09:00:00', '2026-11-17 19:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(41, 1, 'Ngô Quốc Bình', 'khachhang21@gmail.com', '0910000041', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user41', '018572264598', '121 Nguyễn Huệ, Hải Phòng', 'Hải Phòng', 655, 'ACTIVE', '2026-09-23 09:00:00', '2026-11-17 11:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(42, 4, 'Trần Đức Sơn', 'khachhang22@gmail.com', '0910000042', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user42', '036649270575', '171 Nguyễn Văn Cừ, TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', 5038, 'ACTIVE', '2026-09-26 09:00:00', '2026-11-18 01:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(43, 2, 'Hoàng Hữu Khánh', 'khachhang23@gmail.com', '0910000043', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user43', '069241028953', '83 Phạm Văn Đồng, Hải Phòng', 'Hải Phòng', 2247, 'ACTIVE', '2026-06-26 09:00:00', '2026-11-17 09:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(44, 1, 'Đặng Văn Dũng', 'khachhang24@gmail.com', '0910000044', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user44', '047706160462', '401 Lê Lợi, TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', 803, 'ACTIVE', '2026-08-02 09:00:00', '2026-11-18 19:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(45, 4, 'Phạm Văn Linh', 'khachhang25@gmail.com', '0910000045', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user45', '017187182414', '82 Phạm Văn Đồng, Bình Dương', 'Bình Dương', 4523, 'ACTIVE', '2026-10-31 09:00:00', '2026-11-18 12:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(46, 3, 'Đặng Văn Khoa', 'khachhang26@gmail.com', '0910000046', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user46', '023161689399', '424 Nguyễn Văn Linh, Đà Nẵng', 'Đà Nẵng', 3561, 'ACTIVE', '2026-07-07 09:00:00', '2026-11-18 19:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(47, 3, 'Lý Ngọc Linh', 'khachhang27@gmail.com', '0910000047', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user47', '066605815726', '403 Cách Mạng Tháng 8, Đà Nẵng', 'Đà Nẵng', 3887, 'ACTIVE', '2026-10-08 09:00:00', '2026-11-20 06:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(48, 1, 'Phan Thanh Vy', 'khachhang28@gmail.com', '0910000048', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user48', '079688273741', '166 Cách Mạng Tháng 8, TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', 611, 'ACTIVE', '2026-07-09 09:00:00', '2026-11-18 14:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(49, 2, 'Nguyễn Ngọc Bình', 'khachhang29@gmail.com', '0910000049', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user49', '043617134247', '388 Phạm Văn Đồng, Đà Nẵng', 'Đà Nẵng', 2080, 'ACTIVE', '2026-11-05 09:00:00', '2026-11-18 04:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(50, 1, 'Trần Gia Vy', 'khachhang30@gmail.com', '0910000050', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, 'https://api.dicebear.com/7.x/initials/svg?seed=user50', '026978462562', '430 Lê Lợi, Đồng Nai', 'Đồng Nai', 14, 'ACTIVE', '2026-08-10 09:00:00', '2026-11-18 23:00:00', '2026-11-22 15:43:31', '2026-11-22 15:43:31'),
(51, NULL, 'Nguyễn Thành Nhân Test', 'nhan.test01@gmail.com', '0988111222', '$2y$12$qzs4ZibN9mt47mN0Na1lY.6fupQlVsmSXWSjHy1740euuFRwobUoC', NULL, NULL, NULL, NULL, '123 Võ Văn Ngân, Thủ Đức', 'TP. Hồ Chí Minh', 0, 'ACTIVE', NULL, NULL, '2026-12-01 05:47:52', '2026-12-01 05:47:52'),
(52, NULL, 'Trần Thị Bình', 'member.test.0846759@gmail.com', '0980846759', '$2y$12$gi9c4ZgdDluTbaMXMpbS1uSzjYsuXcET0phMZOjS4isM8.XpwPN76', NULL, NULL, NULL, NULL, '123 Võ Văn Ngân, Thủ Đức', 'TP. Hồ Chí Minh', 0, 'ACTIVE', NULL, '2026-12-07 08:07:40', '2026-12-07 01:07:33', '2026-12-07 01:07:40'),
(53, NULL, 'Test Mail User', 'mikmana01@gmail.com', '0909123456', '$2y$12$h1Bk.ORW0kpGRn/RHLwXyO3E3g7R8YKb1u6305K4pPMMKM9.WslcS', NULL, NULL, NULL, NULL, NULL, NULL, 0, 'ACTIVE', NULL, '2026-12-07 13:15:49', '2026-12-07 03:17:16', '2026-12-07 06:15:49'),
(54, NULL, 'Trần Thị Bình', 'member.test.9155546@gmail.com', '0989155546', '$2y$12$XGCwXgM1AMFinw8BfwTvLuH4AAbkrVDQSJaRtkWxXG3afac5LyLIK', NULL, NULL, NULL, NULL, '123 Võ Văn Ngân, Thủ Đức', 'TP. Hồ Chí Minh', 0, 'ACTIVE', NULL, '2026-12-07 10:29:01', '2026-12-07 03:25:56', '2026-12-07 03:29:01');

INSERT INTO `user_roles` (`id`, `user_id`, `role_id`, `assigned_at`) VALUES
(1, 1, 1, '2026-11-22 15:43:31'),
(2, 2, 2, '2026-11-22 15:43:31'),
(3, 3, 2, '2026-11-22 15:43:31'),
(4, 4, 2, '2026-11-22 15:43:31'),
(5, 5, 2, '2026-11-22 15:43:31'),
(6, 6, 2, '2026-11-22 15:43:31'),
(7, 7, 3, '2026-11-22 15:43:31'),
(8, 8, 3, '2026-11-22 15:43:31'),
(9, 9, 3, '2026-11-22 15:43:31'),
(10, 10, 3, '2026-11-22 15:43:31'),
(11, 11, 3, '2026-11-22 15:43:31'),
(12, 12, 3, '2026-11-22 15:43:31'),
(13, 13, 3, '2026-11-22 15:43:31'),
(14, 14, 3, '2026-11-22 15:43:31'),
(15, 15, 3, '2026-11-22 15:43:31'),
(16, 16, 3, '2026-11-22 15:43:31'),
(17, 17, 4, '2026-11-22 15:43:31'),
(18, 18, 4, '2026-11-22 15:43:31'),
(19, 19, 4, '2026-11-22 15:43:31'),
(20, 20, 4, '2026-11-22 15:43:31'),
(21, 21, 5, '2026-11-22 15:43:31'),
(22, 22, 5, '2026-11-22 15:43:31'),
(23, 23, 5, '2026-11-22 15:43:31'),
(24, 24, 5, '2026-11-22 15:43:31'),
(25, 25, 5, '2026-11-22 15:43:31'),
(26, 26, 5, '2026-11-22 15:43:31'),
(27, 27, 5, '2026-11-22 15:43:31'),
(28, 28, 5, '2026-11-22 15:43:31'),
(29, 29, 5, '2026-11-22 15:43:31'),
(30, 30, 5, '2026-11-22 15:43:31'),
(31, 31, 5, '2026-11-22 15:43:31'),
(32, 32, 5, '2026-11-22 15:43:31'),
(33, 33, 5, '2026-11-22 15:43:31'),
(34, 34, 5, '2026-11-22 15:43:31'),
(35, 35, 5, '2026-11-22 15:43:31'),
(36, 36, 5, '2026-11-22 15:43:31'),
(37, 37, 5, '2026-11-22 15:43:31'),
(38, 38, 5, '2026-11-22 15:43:31'),
(39, 39, 5, '2026-11-22 15:43:31'),
(40, 40, 5, '2026-11-22 15:43:31'),
(41, 41, 5, '2026-11-22 15:43:31'),
(42, 42, 5, '2026-11-22 15:43:31'),
(43, 43, 5, '2026-11-22 15:43:31'),
(44, 44, 5, '2026-11-22 15:43:31'),
(45, 45, 5, '2026-11-22 15:43:31'),
(46, 46, 5, '2026-11-22 15:43:31'),
(47, 47, 5, '2026-11-22 15:43:31'),
(48, 48, 5, '2026-11-22 15:43:31'),
(49, 49, 5, '2026-11-22 15:43:31'),
(50, 50, 5, '2026-11-22 15:43:31'),
(51, 51, 5, '2026-12-01 12:47:52'),
(52, 52, 5, '2026-12-07 08:07:34'),
(53, 53, 5, '2026-12-07 10:17:16'),
(54, 54, 5, '2026-12-07 10:25:56');

COMMIT;

-- Khóa ngoại nội bộ

ALTER TABLE `audit_logs`
  ADD CONSTRAINT `fk_audit_logs_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE `users`
  ADD CONSTRAINT `fk_users_membership_tier` FOREIGN KEY (`membership_tier_id`) REFERENCES `membership_tiers` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE `user_roles`
  ADD CONSTRAINT `fk_user_roles_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_user_roles_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
