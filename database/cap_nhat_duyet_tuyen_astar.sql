-- Chọn CSDL UEDMate đang dùng trong phpMyAdmin rồi chạy một lần.
-- Chỉ tạo hai bảng mới nếu chưa có. Không xóa hoặc sửa dữ liệu cũ.
CREATE TABLE IF NOT EXISTS `astar_reviews` (
  `graph_hash` CHAR(64) NOT NULL,
  `edge_id` VARCHAR(64) NOT NULL,
  `status` ENUM('ok','blocked') NOT NULL,
  `reviewed_by` BIGINT UNSIGNED NOT NULL,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`graph_hash`, `edge_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `astar_publication` (
  `id` TINYINT UNSIGNED NOT NULL,
  `graph_hash` CHAR(64) NOT NULL,
  `graph_json` MEDIUMTEXT NOT NULL,
  `published_by` BIGINT UNSIGNED NOT NULL,
  `published_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
