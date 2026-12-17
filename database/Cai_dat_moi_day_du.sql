-- UEDMate: cài đặt MỚI đầy đủ, bao gồm dữ liệu ảnh, bảng duyệt tuyến và lộ trình 2026.
-- KHÔNG dùng tệp này để cập nhật CSDL có sẵn.

-- UEDMate: MySQL/MariaDB cho XAMPP / phpMyAdmin
-- CSDL mới riêng biệt; KHÔNG import đè cơ sở dữ liệu cũ.
-- Chạy lại chỉ bổ sung seed còn thiếu, không xóa dữ liệu và không ghi đè bản ghi.
-- Sơ đồ, tọa độ, giấy tờ và quy trình dưới đây là MINH HỌA.
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS `uedmate_mysql` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `uedmate_mysql`;

CREATE TABLE IF NOT EXISTS `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `email` VARCHAR(190) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`), UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `profiles` (
  `id` BIGINT UNSIGNED NOT NULL,
  `full_name` VARCHAR(150) NOT NULL,
  `role` ENUM('student','admin') NOT NULL DEFAULT 'student',
  `faculty` VARCHAR(150) DEFAULT NULL,
  `course_year` VARCHAR(40) DEFAULT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `fk_profiles_user` FOREIGN KEY (`id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `locations` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(50) NOT NULL,
  `name` VARCHAR(180) NOT NULL,
  `floor` VARCHAR(100) DEFAULT NULL,
  `description` TEXT DEFAULT NULL,
  `coord_x` DECIMAL(8,2) DEFAULT NULL,
  `coord_y` DECIMAL(8,2) DEFAULT NULL,
  `image_url` VARCHAR(1000) DEFAULT NULL,
  PRIMARY KEY (`id`), UNIQUE KEY `uq_locations_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `departments` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `location_id` BIGINT UNSIGNED DEFAULT NULL,
  `name` VARCHAR(180) NOT NULL,
  `short_name` VARCHAR(80) DEFAULT NULL,
  `functions` TEXT DEFAULT NULL,
  `working_hours` VARCHAR(255) DEFAULT NULL,
  `contact_info` TEXT DEFAULT NULL,
  `image_url` VARCHAR(1000) DEFAULT NULL,
  PRIMARY KEY (`id`), UNIQUE KEY `uq_departments_name` (`name`),
  KEY `idx_departments_location` (`location_id`),
  CONSTRAINT `fk_departments_location` FOREIGN KEY (`location_id`) REFERENCES `locations` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `department_images` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `department_id` BIGINT UNSIGNED NOT NULL,
  `image_url` VARCHAR(1000) NOT NULL,
  `caption` VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`), KEY `idx_dept_images_department` (`department_id`),
  CONSTRAINT `fk_dept_images_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `procedures` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(180) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `order_index` INT NOT NULL DEFAULT 0,
  `image_url` VARCHAR(1000) DEFAULT NULL,
  PRIMARY KEY (`id`), UNIQUE KEY `uq_procedures_title` (`title`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `procedure_images` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `procedure_id` BIGINT UNSIGNED NOT NULL,
  `image_url` VARCHAR(1000) NOT NULL,
  `caption` VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`), KEY `idx_proc_images_procedure` (`procedure_id`),
  CONSTRAINT `fk_proc_images_procedure` FOREIGN KEY (`procedure_id`) REFERENCES `procedures` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `procedure_steps` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `procedure_id` BIGINT UNSIGNED NOT NULL,
  `department_id` BIGINT UNSIGNED DEFAULT NULL,
  `step_number` INT UNSIGNED NOT NULL,
  `title` VARCHAR(200) NOT NULL,
  `instructions` TEXT DEFAULT NULL,
  `required_documents` LONGTEXT NOT NULL,
  `note` TEXT DEFAULT NULL,
  `image_url` VARCHAR(1000) DEFAULT NULL,
  PRIMARY KEY (`id`), UNIQUE KEY `uq_procedure_step` (`procedure_id`,`step_number`),
  KEY `idx_step_department` (`department_id`),
  CONSTRAINT `fk_steps_procedure` FOREIGN KEY (`procedure_id`) REFERENCES `procedures` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_steps_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `student_progress` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT UNSIGNED NOT NULL,
  `step_id` BIGINT UNSIGNED NOT NULL,
  `status` ENUM('not_started','in_progress','completed') NOT NULL DEFAULT 'not_started',
  `checked_docs` LONGTEXT NOT NULL,
  `completed_at` DATETIME DEFAULT NULL,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`), UNIQUE KEY `uq_student_step` (`student_id`,`step_id`),
  KEY `idx_progress_step` (`step_id`),
  CONSTRAINT `fk_progress_profile` FOREIGN KEY (`student_id`) REFERENCES `profiles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_progress_step` FOREIGN KEY (`step_id`) REFERENCES `procedure_steps` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `dormitories` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `area_name` VARCHAR(180) NOT NULL,
  `room_type` VARCHAR(180) DEFAULT NULL,
  `price_per_month` DECIMAL(12,0) DEFAULT NULL,
  `capacity` INT UNSIGNED DEFAULT NULL,
  `amenities` TEXT DEFAULT NULL,
  `registration_guide` TEXT DEFAULT NULL,
  `location_id` BIGINT UNSIGNED DEFAULT NULL,
  `image_url` VARCHAR(1000) DEFAULT NULL,
  PRIMARY KEY (`id`), UNIQUE KEY `uq_dormitories_name` (`area_name`), KEY `idx_dorm_location` (`location_id`),
  CONSTRAINT `fk_dorm_location` FOREIGN KEY (`location_id`) REFERENCES `locations` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `academic_terms` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `term` VARCHAR(180) NOT NULL,
  `category` VARCHAR(120) DEFAULT NULL,
  `definition` TEXT NOT NULL,
  `example` TEXT DEFAULT NULL,
  PRIMARY KEY (`id`), UNIQUE KEY `uq_academic_term` (`term`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Giới hạn thử đăng nhập; chỉ lưu mã băm, không lưu mật khẩu hay IP ở dạng thô.
CREATE TABLE IF NOT EXISTS `login_attempts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `attempt_key` CHAR(64) NOT NULL,
  `attempted_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`), KEY `idx_attempt_key_time` (`attempt_key`,`attempted_at`), KEY `idx_attempted_at` (`attempted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

UPDATE departments AS old_dept
LEFT JOIN departments AS full_dept ON full_dept.name = 'Phòng Đào tạo và Bảo đảm chất lượng'
SET old_dept.name = 'Phòng Đào tạo và Bảo đảm chất lượng'
WHERE old_dept.name = 'Phòng Đào tạo' AND full_dept.id IS NULL;

-- Tên đơn vị đối chiếu từ website của Trường; mọi điểm ghim chỉ là minh họa.
INSERT IGNORE INTO `locations` (`code`,`name`,`floor`,`description`,`coord_x`,`coord_y`) VALUES
('KHU-A','Khu A',NULL,'Vị trí minh họa; cần đối chiếu với sơ đồ chính thức.',250,235),
('KHU-B','Khu B',NULL,'Vị trí minh họa; cần đối chiếu với sơ đồ chính thức.',600,235),
('KHU-C','Khu C',NULL,'Vị trí minh họa; cần đối chiếu với sơ đồ chính thức.',940,235),
('HANH-CHINH','Khu hành chính / Tòa nhà Khai Trí',NULL,'Ghim chỉ minh họa. Phòng CTSV: Phòng 102, Tòa nhà Khai Trí; cần xác minh lối vào.',260,520),
('THU-VIEN','Thư viện',NULL,'Vị trí minh họa; kiểm tra địa chỉ tại website Thư viện.',600,510),
('KTX','Khu ký túc xá',NULL,'Vị trí minh họa, không sử dụng để dẫn đường thực tế.',940,535);

INSERT IGNORE INTO `departments` (`location_id`,`name`,`short_name`,`functions`,`working_hours`,`contact_info`) VALUES
((SELECT `id` FROM `locations` WHERE `code`='KHU-A' LIMIT 1),'Phòng Đào tạo và Bảo đảm chất lượng','PĐT','Tổ chức, quản lý và hỗ trợ hoạt động đào tạo. Ghim vị trí chỉ minh họa.',NULL,'https://daotao.ued.udn.vn/'),
((SELECT `id` FROM `locations` WHERE `code`='HANH-CHINH' LIMIT 1),'Phòng Công tác Sinh viên','CTSV','Quản lý, hỗ trợ và phát triển người học theo chức năng của đơn vị.',NULL,'Phòng 102, Tòa nhà Khai Trí. Điện thoại: 0236 3841 323 (máy lẻ 116). https://ued.udn.vn/'),
((SELECT `id` FROM `locations` WHERE `code`='KHU-A' LIMIT 1),'Phòng Kế hoạch - Tài chính','KH-TC','Tham mưu, quản lý công tác kế hoạch và tài chính của Trường. Ghim chỉ minh họa.',NULL,'Email: phongkhtc@ued.udn.vn. https://khtc.ued.udn.vn/'),
((SELECT `id` FROM `locations` WHERE `code`='THU-VIEN' LIMIT 1),'Thư viện','TV','Phục vụ tài liệu, học liệu và hỗ trợ nhu cầu đọc, học tập, nghiên cứu.',NULL,'https://lrel.ued.udn.vn/'),
((SELECT `id` FROM `locations` WHERE `code`='KTX' LIMIT 1),'Bộ phận hỗ trợ ký túc xá','KTX','Đầu mối minh họa; kiểm tra thông báo nội trú của Trường.',NULL,'https://ued.udn.vn/nguoi-hoc-new/ktx/');

INSERT IGNORE INTO `procedures` (`title`,`description`,`order_index`) VALUES
('Nhập học trực tiếp','DỮ LIỆU MINH HỌA: Kiểm tra hướng dẫn nhập học chính thức trước khi thực hiện.',1),
('Đăng ký ký túc xá','DỮ LIỆU MINH HỌA: Điều kiện, hồ sơ và thời gian theo thông báo của Trường.',2),
('Làm thẻ sinh viên','DỮ LIỆU MINH HỌA: Liên hệ đơn vị phụ trách để được hướng dẫn hiện hành.',3);

INSERT IGNORE INTO `procedure_steps` (`procedure_id`,`department_id`,`step_number`,`title`,`instructions`,`required_documents`,`note`) VALUES
((SELECT `id` FROM `procedures` WHERE `title`='Nhập học trực tiếp' LIMIT 1),(SELECT `id` FROM `departments` WHERE `name`='Phòng Đào tạo và Bảo đảm chất lượng' LIMIT 1),1,'Kiểm tra hướng dẫn nhập học','Đọc thông báo dành cho khóa tuyển sinh của bạn và xác nhận thời gian, địa điểm, hồ sơ.','["Giấy tờ theo thông báo nhập học"]','Bước và giấy tờ minh họa; phải đối chiếu thông báo chính thức.'),
((SELECT `id` FROM `procedures` WHERE `title`='Nhập học trực tiếp' LIMIT 1),(SELECT `id` FROM `departments` WHERE `name`='Phòng Công tác Sinh viên' LIMIT 1),2,'Liên hệ nộp hồ sơ','Liên hệ đầu mối theo hướng dẫn chính thức và chuẩn bị hồ sơ tương ứng.','["Hồ sơ theo hướng dẫn của Trường"]','Bước và giấy tờ minh họa; phải đối chiếu thông báo chính thức.'),
((SELECT `id` FROM `procedures` WHERE `title`='Nhập học trực tiếp' LIMIT 1),(SELECT `id` FROM `departments` WHERE `name`='Phòng Kế hoạch - Tài chính' LIMIT 1),3,'Kiểm tra nghĩa vụ tài chính','Xem thông báo học phí và cách xác nhận thanh toán do Trường ban hành.','["Thông tin nộp tiền hoặc minh chứng theo yêu cầu"]','Bước và giấy tờ minh họa; phải đối chiếu thông báo chính thức.'),
((SELECT `id` FROM `procedures` WHERE `title`='Đăng ký ký túc xá' LIMIT 1),(SELECT `id` FROM `departments` WHERE `name`='Bộ phận hỗ trợ ký túc xá' LIMIT 1),1,'Xem điều kiện đăng ký','Theo dõi thông báo nội trú để kiểm tra đối tượng, thời hạn và các bước.','["Thông tin đăng ký theo thông báo"]','Bước và giấy tờ minh họa; phải đối chiếu thông báo chính thức.'),
((SELECT `id` FROM `procedures` WHERE `title`='Đăng ký ký túc xá' LIMIT 1),(SELECT `id` FROM `departments` WHERE `name`='Bộ phận hỗ trợ ký túc xá' LIMIT 1),2,'Nộp thông tin đăng ký','Nộp thông tin theo phương thức được Trường công bố và chờ kết quả.','["Hồ sơ nội trú theo hướng dẫn"]','Bước và giấy tờ minh họa; phải đối chiếu thông báo chính thức.'),
((SELECT `id` FROM `procedures` WHERE `title`='Làm thẻ sinh viên' LIMIT 1),(SELECT `id` FROM `departments` WHERE `name`='Phòng Công tác Sinh viên' LIMIT 1),1,'Tìm hiểu hướng dẫn làm thẻ','Liên hệ đơn vị được Trường chỉ định và theo dõi thông báo mới nhất.','["Thông tin hoặc ảnh theo hướng dẫn"]','Bước và giấy tờ minh họa; phải đối chiếu thông báo chính thức.');

INSERT IGNORE INTO `dormitories` (`area_name`,`room_type`,`price_per_month`,`capacity`,`amenities`,`registration_guide`,`location_id`) VALUES
('Thanh Xuân','Cập nhật theo thông báo',NULL,NULL,'Thông tin phòng và tiện ích: liên hệ Trường để xác minh.','Xem thông báo tại https://ued.udn.vn/nguoi-hoc-new/ktx/',(SELECT `id` FROM `locations` WHERE `code`='KTX' LIMIT 1)),
('Kết Nối','Cập nhật theo thông báo',NULL,NULL,'Thông tin phòng và tiện ích: liên hệ Trường để xác minh.','Xem thông báo tại https://ued.udn.vn/nguoi-hoc-new/ktx/',(SELECT `id` FROM `locations` WHERE `code`='KTX' LIMIT 1)),
('Nghĩa Tình','Cập nhật theo thông báo',NULL,NULL,'Thông tin phòng và tiện ích: liên hệ Trường để xác minh.','Xem thông báo tại https://ued.udn.vn/nguoi-hoc-new/ktx/',(SELECT `id` FROM `locations` WHERE `code`='KTX' LIMIT 1));

INSERT IGNORE INTO `academic_terms` (`term`,`category`,`definition`,`example`) VALUES
('Tín chỉ','Tín chỉ','Đơn vị biểu thị khối lượng học tập của học phần.','Một học phần có thể có 2 hoặc 3 tín chỉ tùy chương trình.'),
('Học phần','Tín chỉ','Đơn vị kiến thức trong chương trình đào tạo, thường tổ chức trong một học kỳ.','Đăng ký học phần theo kế hoạch của ngành.'),
('Điểm chữ','Điểm số','Cách biểu thị kết quả học tập bằng các mức chữ theo quy chế áp dụng.','Theo dõi bảng quy đổi điểm của Trường.'),
('Điểm trung bình học kỳ','Điểm số','Điểm trung bình có trọng số tín chỉ của học phần được tính trong học kỳ.','Học phần nhiều tín chỉ ảnh hưởng lớn hơn đến điểm trung bình.'),
('Điểm trung bình tích lũy','Điểm số','Điểm trung bình có trọng số tín chỉ của học phần được tính đến thời điểm xét.','Tham khảo quy định của Trường về học lại và cải thiện điểm.'),
('Học phí','Học phí','Khoản kinh phí người học phải đóng theo mức thu và quy định áp dụng.','Xem thông báo của năm học và chương trình đang theo học.'),
('Cảnh báo học vụ','Cảnh báo học vụ','Thông báo khi kết quả hoặc tiến độ thuộc trường hợp cảnh báo theo quy chế.','Liên hệ cố vấn học tập và xem quy chế hiện hành.'),
('Cố vấn học tập','Hỗ trợ','Giảng viên hỗ trợ sinh viên lập kế hoạch và giải quyết vấn đề học tập.','Trao đổi khi cần lựa chọn học phần phù hợp.');

-- Ảnh khảo sát đã đối chiếu theo biển phòng và sơ đồ tòa.
-- Với bản đang chạy, chọn đúng CSDL UEDMate trong phpMyAdmin trước khi nhập tệp này.
SET NAMES utf8mb4;
START TRANSACTION;


INSERT IGNORE INTO locations (code, name, floor, description, image_url) VALUES
('B2', 'Tòa Sáng Tạo (B2)', NULL, 'Sơ đồ các phòng từ tầng 1 đến tầng 3.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-105', 'Phòng thí nghiệm Open PCR Lab', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 105', 'uploads/22130d42390d67369575ef0cd2b1f268d6ba17e9.jpg'),
('B2-106', 'Phòng thí nghiệm Sinh học phân tử', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 106', 'uploads/ae960915c78aa5f4d8fa665c6df68a1bc7c51c43.jpg'),
('B2-107', 'Phòng thí nghiệm Công nghệ tảo', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 107', 'uploads/fe5d7128155de136ceb4117446f4d9d06844f4b0.jpg'),
('B2-108', 'Phòng giống động vật phù du', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 108', 'uploads/a6414580a4a828b07c02a29f0ceda83f7049bbed.jpg'),
('B3', 'Giảng đường Khám Phá (B3)', NULL, 'Sơ đồ các phòng từ tầng 1 đến tầng 5.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-106', 'Văn phòng Khoa Lý – Hóa', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 106 — Trên cửa ghi số 106. Biển bên cạnh ghi Phó trưởng khoa và Thư ký khoa.', 'uploads/715618277ec12ff927ffcd77f3caab60689c8f0e.jpg'),
('B3-TRUONG-KHOA-LY-HOA', 'Phòng Trưởng khoa Lý – Hóa', 'Tầng 1', 'Khám Phá (B3) · Tầng 1', 'uploads/0f9eb759b1fc760274248db81f43fa747c817ece.jpg'),
('B3-207', 'Phòng thí nghiệm Khoa học tự nhiên và STEM', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 207', 'uploads/d1a209bab38151c611ebec3c66b93a6ee8f7dd6d.jpg'),
('B3-208', 'Phòng thí nghiệm Vật lý phổ thông', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 208', 'uploads/5503c598403205bf22d57510d1f73025c1dd6c06.jpg'),
('B3-307', 'Phòng thí nghiệm Điện, Từ và Quang', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 307', 'uploads/bda49b4aba8dbb2b7330b6410f094d58053ae9bc.jpg'),
('B3-308', 'Phòng thí nghiệm Cơ và Nhiệt', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 308', 'uploads/8de89da4afc7e4c490704caac25a60a91c9b4a56.jpg'),
('B3-407', 'Phòng thực hành Vật lý kỹ thuật 1', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 407', 'uploads/bab3132dde16ebfb4642714e3c15198703988d66.jpg'),
('B3-408', 'Phòng thực hành Vật lý kỹ thuật 2', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 408', 'uploads/c61d312b5aa3b05dd93610e864ad4ce5b565ceed.jpg'),
('B3-508A', 'Phòng thí nghiệm Hóa tính toán', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 508.A', 'uploads/7b0891064b609afbf302d22bd23e31b6f9aae418.jpg'),
('A5', 'Tòa Khuê Văn (A5)', NULL, 'Sơ đồ các phòng từ tầng 1 đến tầng 5.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-TT-CNTT-HLS', 'Trung tâm Công nghệ thông tin và Học liệu số', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1', 'uploads/68d4a7ac1fdf91771abe7d1bef9473c2320332ea.jpg'),
('A5-VP-TOAN-TIN', 'Văn phòng Khoa Toán – Tin', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2', 'uploads/9eb99d97a9f4663ed75d677de9cca33d25428baa.jpg'),
('A5-VP-GDTH-MN', 'Văn phòng Khoa Giáo dục Tiểu học – Mầm non', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2', 'uploads/5871085ec0e96a7412ddfc57f05eb0539779b5dc.jpg'),
('A5-VP-SU-DIA-CT', 'Văn phòng Khoa Sử – Địa – Chính trị', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2', 'uploads/381eddad44172828a9553de2f918a3528f25a29e.jpg'),
('A5-VP-NGU-VAN-TT', 'Văn phòng Khoa Ngữ văn – Truyền thông', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2', 'uploads/ee9329dc732c19246ab99651454466dece14b055.jpg'),
('A5-301', 'Phòng Studio', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 3.01 — Biển trên cửa ghi “Multimedia Lab A5-301”.', 'uploads/bcf2f55ef299204227cca1e3ddd11cb7cb5a4310.jpg'),
('A5-302', 'Phòng Sản xuất học liệu', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 3.02', 'uploads/8329aa8e119ec480155a263ed9705af6c3aa2585.jpg'),
('A5-309', 'Phòng làm việc giảng viên', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 3.09', 'uploads/36016a10da9023bd52a9dc7fb259134006280961.jpg'),
('A5-GD-TT-TIENG-VIET', 'Phòng Giám đốc Trung tâm Tiếng Việt và Văn hóa Việt', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4', 'uploads/073bd5e9563d0caf28f074ef091bb9c3712233c5.jpg'),
('A5-HOI-TRUONG-HUU-NGHI', 'Hội trường Hữu Nghị', 'Tầng 5', 'Khuê Văn (A5) · Tầng 5', 'uploads/8eaa77471afdca683664c3f0ea22295ab1b50582.jpg'),
('A6', 'Giảng đường Đoàn Kết (A6)', NULL, 'Sơ đồ các phòng từ tầng 1 đến tầng 5.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-TT-TIENG-VIET', 'Trung tâm Tiếng Việt và Văn hóa Việt', 'Tầng 1', 'Đoàn Kết (A6) · Tầng 1', 'uploads/223eb99705fa7017f419da5ab5679ac8a71b9c55.jpg'),
('A6-HOI-TRUONG-DAT-QUANG', 'Hội trường Đất Quảng', 'Tầng 2', 'Đoàn Kết (A6) · Tầng 2', 'uploads/822ffae4293fafa59e12331c4a38f0483991df1f.jpg'),
('KHAI-SANG', 'Tòa Khai Sáng', NULL, 'Sơ đồ các phòng từ tầng 1 đến tầng 3.', 'uploads/a33e76a7236c169ec833f33dc6bb14c764d7216c.jpg'),
('B1', 'Giảng đường Khát Vọng (B1)', NULL, 'Sơ đồ các phòng từ tầng 1 đến tầng 3.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('SAN-BONG-DA', 'Sân bóng đá', NULL, 'Khuôn viên', 'uploads/eb3ab0cff1cc98c684a5b0bff6e433d50b53c11d.jpg');

UPDATE locations SET image_url = 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' WHERE code = 'B2' AND name = 'Tòa Sáng Tạo (B2)' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/22130d42390d67369575ef0cd2b1f268d6ba17e9.jpg' WHERE code = 'B2-105' AND name = 'Phòng thí nghiệm Open PCR Lab' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/ae960915c78aa5f4d8fa665c6df68a1bc7c51c43.jpg' WHERE code = 'B2-106' AND name = 'Phòng thí nghiệm Sinh học phân tử' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/fe5d7128155de136ceb4117446f4d9d06844f4b0.jpg' WHERE code = 'B2-107' AND name = 'Phòng thí nghiệm Công nghệ tảo' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/a6414580a4a828b07c02a29f0ceda83f7049bbed.jpg' WHERE code = 'B2-108' AND name = 'Phòng giống động vật phù du' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' WHERE code = 'B3' AND name = 'Giảng đường Khám Phá (B3)' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/715618277ec12ff927ffcd77f3caab60689c8f0e.jpg' WHERE code = 'B3-106' AND name = 'Văn phòng Khoa Lý – Hóa' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/0f9eb759b1fc760274248db81f43fa747c817ece.jpg' WHERE code = 'B3-TRUONG-KHOA-LY-HOA' AND name = 'Phòng Trưởng khoa Lý – Hóa' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/d1a209bab38151c611ebec3c66b93a6ee8f7dd6d.jpg' WHERE code = 'B3-207' AND name = 'Phòng thí nghiệm Khoa học tự nhiên và STEM' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/5503c598403205bf22d57510d1f73025c1dd6c06.jpg' WHERE code = 'B3-208' AND name = 'Phòng thí nghiệm Vật lý phổ thông' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/bda49b4aba8dbb2b7330b6410f094d58053ae9bc.jpg' WHERE code = 'B3-307' AND name = 'Phòng thí nghiệm Điện, Từ và Quang' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/8de89da4afc7e4c490704caac25a60a91c9b4a56.jpg' WHERE code = 'B3-308' AND name = 'Phòng thí nghiệm Cơ và Nhiệt' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/bab3132dde16ebfb4642714e3c15198703988d66.jpg' WHERE code = 'B3-407' AND name = 'Phòng thực hành Vật lý kỹ thuật 1' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/c61d312b5aa3b05dd93610e864ad4ce5b565ceed.jpg' WHERE code = 'B3-408' AND name = 'Phòng thực hành Vật lý kỹ thuật 2' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/7b0891064b609afbf302d22bd23e31b6f9aae418.jpg' WHERE code = 'B3-508A' AND name = 'Phòng thí nghiệm Hóa tính toán' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' WHERE code = 'A5' AND name = 'Tòa Khuê Văn (A5)' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/68d4a7ac1fdf91771abe7d1bef9473c2320332ea.jpg' WHERE code = 'A5-TT-CNTT-HLS' AND name = 'Trung tâm Công nghệ thông tin và Học liệu số' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/9eb99d97a9f4663ed75d677de9cca33d25428baa.jpg' WHERE code = 'A5-VP-TOAN-TIN' AND name = 'Văn phòng Khoa Toán – Tin' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/5871085ec0e96a7412ddfc57f05eb0539779b5dc.jpg' WHERE code = 'A5-VP-GDTH-MN' AND name = 'Văn phòng Khoa Giáo dục Tiểu học – Mầm non' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/381eddad44172828a9553de2f918a3528f25a29e.jpg' WHERE code = 'A5-VP-SU-DIA-CT' AND name = 'Văn phòng Khoa Sử – Địa – Chính trị' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/ee9329dc732c19246ab99651454466dece14b055.jpg' WHERE code = 'A5-VP-NGU-VAN-TT' AND name = 'Văn phòng Khoa Ngữ văn – Truyền thông' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/bcf2f55ef299204227cca1e3ddd11cb7cb5a4310.jpg' WHERE code = 'A5-301' AND name = 'Phòng Studio' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/8329aa8e119ec480155a263ed9705af6c3aa2585.jpg' WHERE code = 'A5-302' AND name = 'Phòng Sản xuất học liệu' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/36016a10da9023bd52a9dc7fb259134006280961.jpg' WHERE code = 'A5-309' AND name = 'Phòng làm việc giảng viên' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/073bd5e9563d0caf28f074ef091bb9c3712233c5.jpg' WHERE code = 'A5-GD-TT-TIENG-VIET' AND name = 'Phòng Giám đốc Trung tâm Tiếng Việt và Văn hóa Việt' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/8eaa77471afdca683664c3f0ea22295ab1b50582.jpg' WHERE code = 'A5-HOI-TRUONG-HUU-NGHI' AND name = 'Hội trường Hữu Nghị' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' WHERE code = 'A6' AND name = 'Giảng đường Đoàn Kết (A6)' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/223eb99705fa7017f419da5ab5679ac8a71b9c55.jpg' WHERE code = 'A6-TT-TIENG-VIET' AND name = 'Trung tâm Tiếng Việt và Văn hóa Việt' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/822ffae4293fafa59e12331c4a38f0483991df1f.jpg' WHERE code = 'A6-HOI-TRUONG-DAT-QUANG' AND name = 'Hội trường Đất Quảng' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/a33e76a7236c169ec833f33dc6bb14c764d7216c.jpg' WHERE code = 'KHAI-SANG' AND name = 'Tòa Khai Sáng' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' WHERE code = 'B1' AND name = 'Giảng đường Khát Vọng (B1)' AND (image_url IS NULL OR image_url = '');

UPDATE locations SET image_url = 'uploads/eb3ab0cff1cc98c684a5b0bff6e433d50b53c11d.jpg' WHERE code = 'SAN-BONG-DA' AND name = 'Sân bóng đá' AND (image_url IS NULL OR image_url = '');

INSERT IGNORE INTO departments (location_id, name, image_url) VALUES ((SELECT id FROM locations WHERE code = 'B3-106' AND name = 'Văn phòng Khoa Lý – Hóa' LIMIT 1), 'Văn phòng Khoa Lý – Hóa', 'uploads/715618277ec12ff927ffcd77f3caab60689c8f0e.jpg');

UPDATE departments SET image_url = 'uploads/715618277ec12ff927ffcd77f3caab60689c8f0e.jpg' WHERE name = 'Văn phòng Khoa Lý – Hóa' AND (image_url IS NULL OR image_url = '');

INSERT IGNORE INTO departments (location_id, name, image_url) VALUES ((SELECT id FROM locations WHERE code = 'A5-TT-CNTT-HLS' AND name = 'Trung tâm Công nghệ thông tin và Học liệu số' LIMIT 1), 'Trung tâm Công nghệ thông tin và Học liệu số', 'uploads/68d4a7ac1fdf91771abe7d1bef9473c2320332ea.jpg');

UPDATE departments SET image_url = 'uploads/68d4a7ac1fdf91771abe7d1bef9473c2320332ea.jpg' WHERE name = 'Trung tâm Công nghệ thông tin và Học liệu số' AND (image_url IS NULL OR image_url = '');

INSERT IGNORE INTO departments (location_id, name, image_url) VALUES ((SELECT id FROM locations WHERE code = 'A5-VP-TOAN-TIN' AND name = 'Văn phòng Khoa Toán – Tin' LIMIT 1), 'Văn phòng Khoa Toán – Tin', 'uploads/9eb99d97a9f4663ed75d677de9cca33d25428baa.jpg');

UPDATE departments SET image_url = 'uploads/9eb99d97a9f4663ed75d677de9cca33d25428baa.jpg' WHERE name = 'Văn phòng Khoa Toán – Tin' AND (image_url IS NULL OR image_url = '');

INSERT IGNORE INTO departments (location_id, name, image_url) VALUES ((SELECT id FROM locations WHERE code = 'A5-VP-GDTH-MN' AND name = 'Văn phòng Khoa Giáo dục Tiểu học – Mầm non' LIMIT 1), 'Văn phòng Khoa Giáo dục Tiểu học – Mầm non', 'uploads/5871085ec0e96a7412ddfc57f05eb0539779b5dc.jpg');

UPDATE departments SET image_url = 'uploads/5871085ec0e96a7412ddfc57f05eb0539779b5dc.jpg' WHERE name = 'Văn phòng Khoa Giáo dục Tiểu học – Mầm non' AND (image_url IS NULL OR image_url = '');

INSERT IGNORE INTO departments (location_id, name, image_url) VALUES ((SELECT id FROM locations WHERE code = 'A5-VP-SU-DIA-CT' AND name = 'Văn phòng Khoa Sử – Địa – Chính trị' LIMIT 1), 'Văn phòng Khoa Sử – Địa – Chính trị', 'uploads/381eddad44172828a9553de2f918a3528f25a29e.jpg');

UPDATE departments SET image_url = 'uploads/381eddad44172828a9553de2f918a3528f25a29e.jpg' WHERE name = 'Văn phòng Khoa Sử – Địa – Chính trị' AND (image_url IS NULL OR image_url = '');

INSERT IGNORE INTO departments (location_id, name, image_url) VALUES ((SELECT id FROM locations WHERE code = 'A5-VP-NGU-VAN-TT' AND name = 'Văn phòng Khoa Ngữ văn – Truyền thông' LIMIT 1), 'Văn phòng Khoa Ngữ văn – Truyền thông', 'uploads/ee9329dc732c19246ab99651454466dece14b055.jpg');

UPDATE departments SET image_url = 'uploads/ee9329dc732c19246ab99651454466dece14b055.jpg' WHERE name = 'Văn phòng Khoa Ngữ văn – Truyền thông' AND (image_url IS NULL OR image_url = '');

INSERT IGNORE INTO departments (location_id, name, image_url) VALUES ((SELECT id FROM locations WHERE code = 'A6-TT-TIENG-VIET' AND name = 'Trung tâm Tiếng Việt và Văn hóa Việt' LIMIT 1), 'Trung tâm Tiếng Việt và Văn hóa Việt', 'uploads/223eb99705fa7017f419da5ab5679ac8a71b9c55.jpg');

UPDATE departments SET image_url = 'uploads/223eb99705fa7017f419da5ab5679ac8a71b9c55.jpg' WHERE name = 'Trung tâm Tiếng Việt và Văn hóa Việt' AND (image_url IS NULL OR image_url = '');

INSERT IGNORE INTO departments (location_id, name, image_url) VALUES (NULL, 'Văn phòng Đoàn Thanh niên – Hội Sinh viên', 'uploads/e1c339162e5924cfcbed847829ca9f448f75d40a.jpg');

UPDATE departments SET image_url = 'uploads/e1c339162e5924cfcbed847829ca9f448f75d40a.jpg' WHERE name = 'Văn phòng Đoàn Thanh niên – Hội Sinh viên' AND (image_url IS NULL OR image_url = '');

INSERT IGNORE INTO departments (location_id, name, image_url) VALUES (NULL, 'Văn phòng Công đoàn', 'uploads/bd6825019fceb52c515d03417192334fa7f031cd.jpg');

UPDATE departments SET image_url = 'uploads/bd6825019fceb52c515d03417192334fa7f031cd.jpg' WHERE name = 'Văn phòng Công đoàn' AND (image_url IS NULL OR image_url = '');

SELECT id FROM departments WHERE name = 'Phòng Kế hoạch - Tài chính' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/a33e76a7236c169ec833f33dc6bb14c764d7216c.jpg', 'Sơ đồ tòa Khai Sáng có ghi Phòng Kế hoạch – Tài chính ở tầng 1 và tầng 3.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/a33e76a7236c169ec833f33dc6bb14c764d7216c.jpg'
WHERE d.name = 'Phòng Kế hoạch - Tài chính' AND i.id IS NULL;

-- Bổ sung các phòng đọc được từ sơ đồ và ảnh khảo sát.
UPDATE departments AS old_dept
LEFT JOIN departments AS full_dept ON full_dept.name = 'Phòng Đào tạo và Bảo đảm chất lượng'
SET old_dept.name = 'Phòng Đào tạo và Bảo đảm chất lượng'
WHERE old_dept.name = 'Phòng Đào tạo' AND full_dept.id IS NULL;

INSERT IGNORE INTO locations (code, name, floor, description, image_url) VALUES
('KHAI-SANG', 'Tòa Khai Sáng', NULL, 'Sơ đồ các tầng của tòa Khai Sáng (A).', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('A1', 'Giảng đường Khai Tâm (A1)', NULL, 'Sơ đồ các tầng của tòa Khai Tâm (A1).', 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg'),
('A2', 'Tòa Khai Trí (A2)', NULL, 'Sơ đồ các tầng của tòa Khai Trí (A2).', 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'),
('A5', 'Tòa Khuê Văn (A5)', NULL, 'Sơ đồ các tầng của tòa Khuê Văn (A5).', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A6', 'Giảng đường Đoàn Kết (A6)', NULL, 'Sơ đồ các tầng của tòa Đoàn Kết (A6).', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('B1', 'Giảng đường Khát Vọng (B1)', NULL, 'Sơ đồ các tầng của tòa Khát Vọng (B1).', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B2', 'Tòa Sáng Tạo (B2)', NULL, 'Sơ đồ các tầng của tòa Sáng Tạo (B2).', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B3', 'Giảng đường Khám Phá (B3)', NULL, 'Sơ đồ các tầng của tòa Khám Phá (B3).', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('C4', 'Tòa Sắc Màu (C4)', NULL, 'Sơ đồ các tầng của tòa Sắc Màu (C4).', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('KS-PHO-KHTC', 'Phó trưởng phòng Kế hoạch – Tài chính', 'Tầng 1', 'Khai Sáng (A) · Tầng 1. Dãy trên, ô đầu tiên sau cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-TT-DICH-VU', 'Trung tâm Dịch vụ tổng hợp và Sự kiện', 'Tầng 1', 'Khai Sáng (A) · Tầng 1. Dãy trên, giữa phòng Phó trưởng phòng Kế hoạch – Tài chính và Phòng Kế hoạch – Tài chính. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-KHTC-T1', 'Phòng Kế hoạch – Tài chính', 'Tầng 1', 'Khai Sáng (A) · Tầng 1. Dãy trên, giữa Trung tâm Dịch vụ tổng hợp và Sự kiện và Tổ Công tác Đảng – Đoàn thể.', 'uploads/1ad512e6872415bc8560f58b204c315881476732.jpg'),
('KS-TO-DANG-DOAN', 'Tổ Công tác Đảng – Đoàn thể', 'Tầng 1', 'Khai Sáng (A) · Tầng 1. Cuối dãy trên bên phải, cạnh Phòng Kế hoạch – Tài chính.', 'uploads/59e3519bc7cd3f9d7529490702cd856e5f8ade48.jpg'),
('KS-TO-CHUC-HANH-CHINH', 'Phòng Tổ chức – Hành chính', 'Tầng 1', 'Khai Sáng (A) · Tầng 1. Hai gian liền nhau ở dãy dưới, giữa khu vệ sinh bên trái và cầu thang bên phải.', 'uploads/211617d2e4dd1afdb69e4b019fc692ad25e65161.jpg'),
('KS-PHO-TCHC', 'Phó trưởng phòng Tổ chức – Hành chính', 'Tầng 2', 'Khai Sáng (A) · Tầng 2. Dãy trên, giữa cầu thang trái và Phòng Hiệu trưởng. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-HIEU-TRUONG', 'Phòng Hiệu trưởng', 'Tầng 2', 'Khai Sáng (A) · Tầng 2. Giữa dãy trên, giữa phòng Phó trưởng phòng Tổ chức – Hành chính và phòng Phó hiệu trưởng. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-PHO-HT-T2', 'Các phòng Phó hiệu trưởng', 'Tầng 2', 'Khai Sáng (A) · Tầng 2. Ba gian. Một gian ở cuối dãy trên bên phải, hai gian liền nhau ở dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-KHTC-T3', 'Phòng Kế hoạch – Tài chính', 'Tầng 3', 'Khai Sáng (A) · Tầng 3. Dãy trên, giữa cầu thang trái và Văn phòng Quản lý dự án. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-QUAN-LY-DU-AN', 'Văn phòng Quản lý dự án – Phòng Cơ sở vật chất', 'Tầng 3', 'Khai Sáng (A) · Tầng 3. Dãy trên, giữa Phòng Kế hoạch – Tài chính và Phòng Cơ sở vật chất. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-CSVC', 'Phòng Cơ sở vật chất', 'Tầng 3', 'Khai Sáng (A) · Tầng 3. Dãy trên, giữa Văn phòng Quản lý dự án và phòng Trưởng phòng Kế hoạch – Tài chính. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-TRUONG-KHTC', 'Trưởng phòng Kế hoạch – Tài chính', 'Tầng 3', 'Khai Sáng (A) · Tầng 3. Cuối dãy trên bên phải, cạnh Phòng Cơ sở vật chất. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-TRUONG-TCHC', 'Trưởng phòng Tổ chức – Hành chính', 'Tầng 3', 'Khai Sáng (A) · Tầng 3. Dãy dưới, bên trái phòng Trưởng phòng Cơ sở vật chất. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-TRUONG-CSVC', 'Trưởng phòng Cơ sở vật chất', 'Tầng 3', 'Khai Sáng (A) · Tầng 3. Dãy dưới, giữa phòng Trưởng phòng Tổ chức – Hành chính và Phó hiệu trưởng. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-PHO-HT-T3', 'Phòng Phó hiệu trưởng', 'Tầng 3', 'Khai Sáng (A) · Tầng 3. Dãy dưới, ngay bên trái cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('A1-101', 'Phòng học', 'Tầng 1', 'Khai Tâm (A1) · Tầng 1 · Phòng 101. Bên trái cầu thang giữa tòa. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg'),
('A1-102', 'Phòng học', 'Tầng 1', 'Khai Tâm (A1) · Tầng 1 · Phòng 102. Ngay bên phải cầu thang, tiếp giáp phòng 103. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg'),
('A1-103', 'Phòng học', 'Tầng 1', 'Khai Tâm (A1) · Tầng 1 · Phòng 103. Cuối dãy bên phải, kế phòng 102. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg'),
('A1-201', 'Phòng học', 'Tầng 2', 'Khai Tâm (A1) · Tầng 2 · Phòng 201. Đầu trái sơ đồ, cạnh phòng nước giáo viên 202. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg'),
('A1-202', 'Phòng nước giáo viên', 'Tầng 2', 'Khai Tâm (A1) · Tầng 2 · Phòng 202. Giữa phòng học 201 và cầu thang. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg'),
('A1-203', 'Phòng học', 'Tầng 2', 'Khai Tâm (A1) · Tầng 2 · Phòng 203. Ngay bên phải cầu thang, cạnh 204. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg'),
('A1-204', 'Phòng học', 'Tầng 2', 'Khai Tâm (A1) · Tầng 2 · Phòng 204. Cuối dãy bên phải, kế phòng 203. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg'),
('A2-102', 'Phòng Công tác Sinh viên', 'Tầng 1', 'Khai Trí (A2) · Tầng 1 · Phòng 102. Cánh trái, kế phòng Phó trưởng phòng CTSV. Số 102 theo địa chỉ do Trường công bố.', 'uploads/c3632341d8522ee365e9d7a6ee45a0ef64549e44.jpg'),
('A2-PHO-CTSV', 'Phó trưởng phòng Công tác sinh viên', 'Tầng 1', 'Khai Trí (A2) · Tầng 1. Ô liền bên trái cầu thang, cạnh Phòng Công tác Sinh viên. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'),
('A2-KH-HTQT-T1', 'Phòng Khoa học và Hợp tác quốc tế', 'Tầng 1', 'Khai Trí (A2) · Tầng 1. Bên phải cầu thang, phía đối diện cụm Công tác sinh viên.', 'uploads/01eb9cc4771e80e32bb51d6271e4fcd155d9df27.jpg'),
('A2-201', 'Phòng Đào tạo và Bảo đảm chất lượng', 'Tầng 2', 'Khai Trí (A2) · Tầng 2 · Phòng 201. Tên đơn vị có ở hai đầu tầng 2. Số 201 đọc được trên ảnh cửa. Sơ đồ không đánh số riêng cho hai đầu.', 'uploads/fdf922832294aa3dc3785f1c0a15c24381d8b5d0.jpg'),
('A2-PHO-DAO-TAO', 'Phó trưởng phòng Đào tạo và Bảo đảm chất lượng', 'Tầng 2', 'Khai Trí (A2) · Tầng 2. Cụm bên trái cầu thang, giữa Phòng Đào tạo và phòng Trưởng phòng. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'),
('A2-TRUONG-DAO-TAO', 'Trưởng phòng Đào tạo và Bảo đảm chất lượng', 'Tầng 2', 'Khai Trí (A2) · Tầng 2. Ngay bên trái cầu thang, kế phòng Phó trưởng phòng. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'),
('A2-KH-HTQT-T3', 'Phòng Khoa học và Hợp tác quốc tế', 'Tầng 3', 'Khai Trí (A2) · Tầng 3. Đầu trái sơ đồ, cạnh phòng Giám đốc Trung tâm Học tập suốt đời. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'),
('A2-GD-HOC-SUOT-DOI', 'Giám đốc Trung tâm Học tập suốt đời', 'Tầng 3', 'Khai Trí (A2) · Tầng 3. Giữa Phòng Khoa học và Hợp tác quốc tế và Trung tâm Học tập suốt đời. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'),
('A2-TT-HOC-SUOT-DOI', 'Trung tâm Học tập suốt đời', 'Tầng 3', 'Khai Trí (A2) · Tầng 3. Ngay bên trái cầu thang, kế phòng Giám đốc trung tâm. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'),
('A2-TRUONG-KH-HTQT', 'Trưởng phòng Khoa học và Hợp tác quốc tế', 'Tầng 3', 'Khai Trí (A2) · Tầng 3. Ngay bên phải cầu thang, cạnh phòng Trưởng phòng CTSV. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'),
('A2-TRUONG-CTSV', 'Trưởng phòng Công tác sinh viên', 'Tầng 3', 'Khai Trí (A2) · Tầng 3. Cuối dãy bên phải, cạnh phòng Trưởng phòng Khoa học và Hợp tác quốc tế. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'),
('A5-101', 'Phòng làm việc', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1 · Phòng 101. Dãy dưới, đầu trái, cạnh 102. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-102', 'Phòng làm việc', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1 · Phòng 102. Dãy dưới, đầu trái, cạnh 101. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-103', 'Phòng làm việc', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1 · Phòng 103. Dãy trên, đầu trái, cạnh 104. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-104', 'Phòng làm việc', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1 · Phòng 104. Dãy trên, giữa 103 và cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-105', 'Phòng họp Hải Hòa', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1 · Phòng 105. Ngay bên phải cầu thang trái, cạnh 106. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-106', 'Phòng họp Hòa Bình', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1 · Phòng 106. Giữa các phòng họp 105 và 107. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-107', 'Phòng họp Hạnh Phúc', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1 · Phòng 107. Giữa các phòng 106 và 108. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-108', 'Văn phòng Công đoàn', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1 · Phòng 108. Ngay bên trái cầu thang phải, cạnh 107. Trên bảng là “Phòng họp 108”. Biển cửa và địa chỉ Trường công bố xác nhận Văn phòng Công đoàn.', 'uploads/bd6825019fceb52c515d03417192334fa7f031cd.jpg'),
('A5-TT-CNTT-HLS', 'Trung tâm Công nghệ thông tin và Học liệu số', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1. Hai ô ở phía bên phải cầu thang phải, ở hai phía hành lang.', 'uploads/68d4a7ac1fdf91771abe7d1bef9473c2320332ea.jpg'),
('A5-VP-SU-DIA-CT', 'Văn phòng Khoa Sử – Địa – Chính trị', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2 · Phòng 204. Dãy trên, ngoài cùng bên trái cạnh Văn phòng Khoa Ngữ văn – Truyền thông.', 'uploads/381eddad44172828a9553de2f918a3528f25a29e.jpg'),
('A5-VP-NGU-VAN-TT', 'Văn phòng Khoa Ngữ văn – Truyền thông', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2. Dãy trên, giữa Văn phòng Khoa Sử – Địa – Chính trị và cầu thang trái.', 'uploads/ee9329dc732c19246ab99651454466dece14b055.jpg'),
('A5-VP-GDTH-MN', 'Văn phòng Khoa Giáo dục Tiểu học – Mầm non', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2. Dãy trên, giữa cầu thang phải và Văn phòng Khoa Toán – Tin.', 'uploads/5871085ec0e96a7412ddfc57f05eb0539779b5dc.jpg'),
('A5-VP-TOAN-TIN', 'Văn phòng Khoa Toán – Tin', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2. Dãy trên, ngoài cùng bên phải, cạnh Văn phòng Khoa Giáo dục Tiểu học – Mầm non.', 'uploads/9eb99d97a9f4663ed75d677de9cca33d25428baa.jpg'),
('A5-TRUONG-SU-DIA-CT', 'Trưởng khoa Sử – Địa – Chính trị', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2. Ô ngoài cùng bên trái dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-TRUONG-NGU-VAN-TT', 'Trưởng khoa Ngữ văn – Truyền thông', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2. Dãy dưới, kế phòng họp 201. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-TRUONG-GDTH-MN', 'Trưởng khoa Giáo dục Tiểu học – Mầm non', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2. Dãy dưới, bên phải phòng họp 215. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-TRUONG-TOAN-TIN', 'Trưởng khoa Toán – Tin', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2. Ô ngoài cùng bên phải dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-201', 'Phòng họp', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2 · Phòng 201. Dãy dưới, gần cầu thang trái, cạnh phòng Trưởng khoa Ngữ văn – Truyền thông. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-206', 'Phòng 206', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2 · Phòng 206. Phòng đầu sau cầu thang trái, liền kề 207. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-207', 'Phòng 207', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2 · Phòng 207. Dãy trên, giữa phòng 206 và 208. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-208', 'Phòng 208', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2 · Phòng 208. Dãy trên, giữa phòng 207 và 209. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-209', 'Phòng 209', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2 · Phòng 209. Dãy trên, giữa phòng 208 và 210. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-210', 'Phòng 210', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2 · Phòng 210. Phòng cuối trước cầu thang phải, liền kề 209. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-215', 'Phòng họp', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2 · Phòng 215. Dãy dưới, gần cầu thang phải, cạnh phòng Trưởng khoa Giáo dục Tiểu học – Mầm non. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-301', 'Phòng Studio', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 301. Dãy dưới cạnh cầu thang trái, kế Phòng Sản xuất học liệu.', 'uploads/bcf2f55ef299204227cca1e3ddd11cb7cb5a4310.jpg'),
('A5-302', 'Phòng Sản xuất học liệu', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 302. Ở đầu trái của tầng, kế Studio 301. Cửa ghi 3.02.', 'uploads/8329aa8e119ec480155a263ed9705af6c3aa2585.jpg'),
('A5-303', 'Phòng hội thảo', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 303. Dãy trên, ngay sau cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-304', 'Phòng máy tính', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 304. Dãy trên, giữa 303 và 305. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-305', 'Phòng máy tính', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 305. Dãy trên, giữa 304 và 306. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-306', 'Phòng học', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 306. Dãy trên, giữa 305 và 307. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-307', 'Phòng học', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 307. Dãy trên, sát cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-308', 'Phòng học', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 308. Ở đầu phải của tầng, cạnh cầu thang. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-309', 'Phòng làm việc giảng viên', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 309. Dãy dưới, giữa phòng 310 và 308. Cửa ghi 3.09.', 'uploads/36016a10da9023bd52a9dc7fb259134006280961.jpg'),
('A5-310', 'Phòng nước giáo viên / Phục vụ giảng đường', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3 · Phòng 310. Sơ đồ ghi phòng nước giáo viên, cạnh 309. Ảnh cửa 3.10 tại khu vực này ghi “Phục vụ giảng đường”. Ảnh cửa được ghép theo các dấu hiệu mô tả trong album.', 'uploads/1ccf898e9ae172f2c208fba3b6043e61b62222df.jpg'),
('A5-401', 'Phòng học', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4 · Phòng 401. Dãy dưới sát cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-402', 'Phòng học', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4 · Phòng 402. Ô ngoài cùng bên trái, sát cầu thang trái. Ảnh 4.02 được ghép theo số phòng và kiểu cửa. Ảnh cửa được ghép theo các dấu hiệu mô tả trong album.', 'uploads/fad87691ef5d1c54dc1febec8b62a865b1c518e0.jpg'),
('A5-403', 'Phòng học', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4 · Phòng 403. Dãy trên, ngay bên phải cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-404A', 'Phòng học', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4 · Phòng 404A. Dãy trên, giữa 403 và 404B. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-404B', 'Phòng học', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4 · Phòng 404B. Dãy trên, giữa 404A và 404C. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-404C', 'Phòng học', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4 · Phòng 404C. Dãy trên, bên phải 404B. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-406', 'Phòng học', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4 · Phòng 406. Dãy trên, ngoài cùng bên phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-407', 'Phòng học', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4 · Phòng 407. Dãy dưới, ngoài cùng bên phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-408', 'Phòng học', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4 · Phòng 408. Dãy dưới, sát 407, phía cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-GD-TT-TIENG-VIET', 'Phòng Giám đốc Trung tâm Tiếng Việt và Văn hóa Việt', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4. Giữa 404C và cầu thang phải, ở dãy trên.', 'uploads/073bd5e9563d0caf28f074ef091bb9c3712233c5.jpg'),
('A5-HOI-TRUONG-HUU-NGHI', 'Hội trường Hữu Nghị', 'Tầng 5', 'Khuê Văn (A5) · Tầng 5. Không gian lớn giữa tầng 5. Sảnh giải lao ở phía bên phải.', 'uploads/8eaa77471afdca683664c3f0ea22295ab1b50582.jpg'),
('A5-SANH-GIAI-LAO', 'Sảnh giải lao', 'Tầng 5', 'Khuê Văn (A5) · Tầng 5. Bên phải Hội trường Hữu Nghị, cạnh cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A6-TT-TIENG-VIET', 'Trung tâm Tiếng Việt và Văn hóa Việt', 'Tầng 1', 'Đoàn Kết (A6) · Tầng 1. Ở đầu trái, sát cầu thang trái theo sơ đồ A6.', 'uploads/223eb99705fa7017f419da5ab5679ac8a71b9c55.jpg'),
('A6-TU-HOC', 'Khu vực tự học', 'Tầng 1', 'Đoàn Kết (A6) · Tầng 1. Không gian lớn ở giữa, giữa hai cụm cầu thang. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-TIN-HOC-DGNL', 'Trung tâm Tin học và Đánh giá năng lực', 'Tầng 1', 'Đoàn Kết (A6) · Tầng 1. Ở đầu phải, cạnh cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-DOAN-HOI', 'Văn phòng Đoàn Thanh niên – Hội Sinh viên', 'Tầng 1', 'Đoàn Kết (A6) · Tầng 1. Tầng 1 theo trang liên hệ của Đoàn và Hội. Nhận diện bằng chữ trên cửa kính.', 'uploads/e1c339162e5924cfcbed847829ca9f448f75d40a.jpg'),
('A6-101', 'Phòng thiết bị', 'Tầng 1', 'Đoàn Kết (A6) · Tầng 1 · Phòng 101. Cánh phải, phía trên Trung tâm Tin học và Đánh giá năng lực trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-201', 'Phòng 201', 'Tầng 2', 'Đoàn Kết (A6) · Tầng 2 · Phòng 201. Ở đầu trái, cạnh cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-301', 'Phòng 301', 'Tầng 3', 'Đoàn Kết (A6) · Tầng 3 · Phòng 301. Ở đầu trái, cạnh cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-401', 'Phòng 401', 'Tầng 4', 'Đoàn Kết (A6) · Tầng 4 · Phòng 401. Ở đầu trái, cạnh cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-501', 'Phòng 501', 'Tầng 5', 'Đoàn Kết (A6) · Tầng 5 · Phòng 501. Ở đầu trái, cạnh cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-HOI-TRUONG-DAT-QUANG', 'Hội trường Đất Quảng', 'Tầng 2', 'Đoàn Kết (A6) · Tầng 2. Không gian lớn ở giữa tầng 2, bên phải phòng 201.', 'uploads/822ffae4293fafa59e12331c4a38f0483991df1f.jpg'),
('A6-302', 'Hội trường', 'Tầng 3', 'Đoàn Kết (A6) · Tầng 3 · Phòng 302. Giữa tầng 3, bên phải phòng 301. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-402', 'Phòng học', 'Tầng 4', 'Đoàn Kết (A6) · Tầng 4 · Phòng 402. Một trong hai phòng lớn ở giữa tầng, bên trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-403', 'Phòng học', 'Tầng 4', 'Đoàn Kết (A6) · Tầng 4 · Phòng 403. Một trong hai phòng lớn ở giữa tầng, bên phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-502', 'Phòng học', 'Tầng 5', 'Đoàn Kết (A6) · Tầng 5 · Phòng 502. Một trong hai phòng lớn ở giữa tầng, bên trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-503', 'Phòng học', 'Tầng 5', 'Đoàn Kết (A6) · Tầng 5 · Phòng 503. Một trong hai phòng lớn ở giữa tầng, bên phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-NUOC-GV', 'Phòng nước giáo viên', 'Tầng 4', 'Đoàn Kết (A6) · Tầng 4 · Phòng 401. Ô nhỏ bên phải phòng 403, cạnh WC nam. Trên bảng, ô này và phòng đầu trái đều mang số 401. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-504', 'Phòng chuyên đề', 'Tầng 5', 'Đoàn Kết (A6) · Tầng 5 · Phòng 504. Cánh phải, giữa phòng 503 và WC nam. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('B1-PHUC-VU', 'Phục vụ giảng đường', 'Tầng 1', 'Khát Vọng (B1) · Tầng 1. Giữa cầu thang đầu trái và phòng 102. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-102', 'Phòng 102', 'Tầng 1', 'Khát Vọng (B1) · Tầng 1 · Phòng 102. Phòng đầu dãy sau điểm Phục vụ giảng đường. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-103', 'Phòng 103', 'Tầng 1', 'Khát Vọng (B1) · Tầng 1 · Phòng 103. Trong dãy phòng, giữa 102 và 104. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-104', 'Phòng 104', 'Tầng 1', 'Khát Vọng (B1) · Tầng 1 · Phòng 104. Trong dãy phòng, giữa 103 và 105. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-105', 'Phòng 105', 'Tầng 1', 'Khát Vọng (B1) · Tầng 1 · Phòng 105. Trong dãy phòng, giữa 104 và 106. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-106', 'Phòng 106', 'Tầng 1', 'Khát Vọng (B1) · Tầng 1 · Phòng 106. Trong dãy phòng, giữa 105 và 107. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-107', 'Phòng làm việc giảng viên', 'Tầng 1', 'Khát Vọng (B1) · Tầng 1 · Phòng 107. Cuối dãy, giữa 106 và khu vệ sinh bên phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-201', 'Phòng 201', 'Tầng 2', 'Khát Vọng (B1) · Tầng 2 · Phòng 201. Phòng đầu dãy, ngay bên phải cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-202', 'Phòng 202', 'Tầng 2', 'Khát Vọng (B1) · Tầng 2 · Phòng 202. Trong dãy phòng, giữa 201 và 203. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-203', 'Phòng 203', 'Tầng 2', 'Khát Vọng (B1) · Tầng 2 · Phòng 203. Trong dãy phòng, giữa 202 và 204. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-204', 'Phòng 204', 'Tầng 2', 'Khát Vọng (B1) · Tầng 2 · Phòng 204. Trong dãy phòng, giữa 203 và 205. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-205', 'Phòng 205', 'Tầng 2', 'Khát Vọng (B1) · Tầng 2 · Phòng 205. Trong dãy phòng, giữa 204 và 206. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-206', 'Phòng 206', 'Tầng 2', 'Khát Vọng (B1) · Tầng 2 · Phòng 206. Trong dãy phòng, giữa 205 và 207. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-207', 'Phòng 207', 'Tầng 2', 'Khát Vọng (B1) · Tầng 2 · Phòng 207. Cuối dãy, giữa 206 và khu vệ sinh bên phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-301', 'Phòng 301', 'Tầng 3', 'Khát Vọng (B1) · Tầng 3 · Phòng 301. Phòng đầu dãy, ngay bên phải cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-302', 'Phòng 302', 'Tầng 3', 'Khát Vọng (B1) · Tầng 3 · Phòng 302. Trong dãy phòng, giữa 301 và 303. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-303', 'Phòng 303', 'Tầng 3', 'Khát Vọng (B1) · Tầng 3 · Phòng 303. Trong dãy phòng, giữa 302 và 304. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-304', 'Phòng 304', 'Tầng 3', 'Khát Vọng (B1) · Tầng 3 · Phòng 304. Trong dãy phòng, giữa 303 và 305. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-305', 'Phòng 305', 'Tầng 3', 'Khát Vọng (B1) · Tầng 3 · Phòng 305. Trong dãy phòng, giữa 304 và 306. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-306', 'Phòng 306', 'Tầng 3', 'Khát Vọng (B1) · Tầng 3 · Phòng 306. Trong dãy phòng, giữa 305 và 307. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-307', 'Phòng 307', 'Tầng 3', 'Khát Vọng (B1) · Tầng 3 · Phòng 307. Cuối dãy, giữa 306 và khu vệ sinh bên phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-CAN-TIN', 'Căn tin Highlands', 'Tầng 1', 'Khát Vọng (B1) · Tầng 1. Ở cuối bên phải sơ đồ tầng 1, sau cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B2-VP-SINH-NN-MT', 'Văn phòng Khoa Sinh – Nông nghiệp – Môi trường', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1. Đầu trái của dãy, cạnh phòng Trưởng khoa. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-TRUONG-SINH-NN-MT', 'Trưởng khoa Sinh – Nông nghiệp – Môi trường', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1. Giữa Văn phòng khoa và phòng 102. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-DOI-MOI-SANG-TAO', 'Trung tâm Đổi mới sáng tạo và Khởi nghiệp', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1. Ô ở giữa phía dưới hành lang trên bảng. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-102', 'Phòng thí nghiệm Công nghệ môi trường', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 102. Bên trái cầu thang, cạnh phòng 103. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-103', 'Phòng thí nghiệm Công nghệ sinh học thực vật', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 103. Ngay bên trái cầu thang. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-104', 'Phòng thí nghiệm Hợp chất tự nhiên và dược liệu', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 104. Bên phải cầu thang, cạnh 105. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-105', 'Phòng thí nghiệm Open PCR Lab', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 105. Giữa 104 và phòng Công nghệ sinh học tế bào.', 'uploads/22130d42390d67369575ef0cd2b1f268d6ba17e9.jpg'),
('B2-106', 'Phòng thí nghiệm Sinh học phân tử', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 106. Trong dãy bên phải, trước 107.', 'uploads/ae960915c78aa5f4d8fa665c6df68a1bc7c51c43.jpg'),
('B2-107', 'Phòng thí nghiệm Công nghệ tảo', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 107. Giữa phòng 106 và 108.', 'uploads/fe5d7128155de136ceb4117446f4d9d06844f4b0.jpg'),
('B2-108', 'Phòng giống động vật phù du', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1 · Phòng 108. Ô cuối dãy bên phải cạnh 107.', 'uploads/a6414580a4a828b07c02a29f0ceda83f7049bbed.jpg'),
('B2-CNSH-TE-BAO', 'Phòng thí nghiệm Công nghệ sinh học tế bào', 'Tầng 1', 'Sáng Tạo (B2) · Tầng 1. Giữa phòng 105 và 106. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-201A', 'Phòng thí nghiệm Hóa hữu cơ – Hợp chất thiên nhiên', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2 · Phòng 201.A. Bên trái cầu thang, cạnh 201.B. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-201B', 'Phòng thí nghiệm Sắc ký', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2 · Phòng 201.B. Giữa 201.A và 202.A. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-202A', 'Phòng thí nghiệm Tổng hợp hữu cơ', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2 · Phòng 202.A. Giữa 201.B và 202.B. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-202B', 'Phòng thí nghiệm Quang phổ', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2 · Phòng 202.B. Giữa 202.A và 203. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-203', 'Phòng thí nghiệm Xử lý mẫu', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2 · Phòng 203. Ngay bên trái cầu thang. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-204', 'Phòng thí nghiệm Hóa phân tích', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2 · Phòng 204. Bên phải cầu thang, cạnh 205. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-205', 'Phòng thí nghiệm Hóa vô cơ', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2 · Phòng 205. Giữa 204 và 206. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-206', 'Phòng thí nghiệm Hóa lí – Phương pháp giảng dạy hóa học', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2 · Phòng 206. Cuối dãy bên phải, sau 205. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-TU-HOC', 'Khu tự học', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2. Ở giữa, phía dưới hành lang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-301', 'Văn phòng hợp tác Khoa Sinh – Nông nghiệp – Môi trường và Hội Động vật học Frankfurt', 'Tầng 3', 'Sáng Tạo (B2) · Tầng 3 · Phòng 301. Đầu trái của dãy, cạnh 302. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-302', 'Phòng thí nghiệm Hóa đại cương', 'Tầng 3', 'Sáng Tạo (B2) · Tầng 3 · Phòng 302. Giữa phòng 301 và 303. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-303', 'Phòng thí nghiệm Dữ liệu không gian môi trường', 'Tầng 3', 'Sáng Tạo (B2) · Tầng 3 · Phòng 303. Giữa phòng 302 và 304. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-304', 'Phòng thí nghiệm Công nghệ vi sinh', 'Tầng 3', 'Sáng Tạo (B2) · Tầng 3 · Phòng 304. Bên trái cầu thang. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-305', 'Phòng thí nghiệm Công nghệ sau thu hoạch', 'Tầng 3', 'Sáng Tạo (B2) · Tầng 3 · Phòng 305. Bên phải cầu thang. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-306', 'Phòng thí nghiệm Hữu cơ – Hóa dược', 'Tầng 3', 'Sáng Tạo (B2) · Tầng 3 · Phòng 306. Giữa 305 và 307. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-307', 'Phòng thí nghiệm Công nghệ nấm', 'Tầng 3', 'Sáng Tạo (B2) · Tầng 3 · Phòng 307. Giữa 306 và 308. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-308', 'Phòng thí nghiệm Sinh học đại cương và phương pháp giảng dạy', 'Tầng 3', 'Sáng Tạo (B2) · Tầng 3 · Phòng 308. Phía phải của dãy, cạnh 307. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B3-101', 'Phòng học', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 101. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-102', 'Phòng học', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 102. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-103', 'Phòng học', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 103. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-104', 'Phòng học', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 104. Dãy trên cạnh phòng 105. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-105', 'Phòng học', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 105. Dãy trên, bên phải phòng 104. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-201', 'Phòng học', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 201. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-202', 'Phòng học', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 202. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-203', 'Phòng học', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 203. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-204', 'Phòng học', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 204. Dãy trên cạnh phòng 205. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-205', 'Phòng học', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 205. Dãy trên, bên phải phòng 204. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-206', 'Phòng học', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 206. Cánh phải nối dài, tiếp sau phòng 203. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-202B', 'Phòng học', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 202B. Ô nhỏ ở phía trên phòng 202, cạnh cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-301', 'Phòng học', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 301. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-302', 'Phòng học', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 302. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-303', 'Phòng học', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 303. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-304', 'Phòng học', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 304. Dãy trên cạnh phòng 305. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-305', 'Phòng học', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 305. Dãy trên, bên phải phòng 304. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-306', 'Phòng học', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 306. Cánh phải nối dài, tiếp sau phòng 303. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-401', 'Phòng học', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 401. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-402', 'Phòng học', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 402. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-403', 'Phòng học', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 403. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-404', 'Phòng học', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 404. Dãy trên cạnh phòng 405. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-405', 'Phòng học', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 405. Dãy trên, bên phải phòng 404. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-406', 'Phòng học', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 406. Cánh phải nối dài, tiếp sau phòng 403. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-402B', 'Phòng học', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 402B. Ô nhỏ ở phía trên phòng 402, cạnh cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-501', 'Phòng học', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 501. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-502', 'Phòng học', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 502. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-503', 'Phòng học', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 503. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-504', 'Phòng học', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 504. Dãy trên cạnh phòng 505. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-505', 'Phòng học', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 505. Dãy trên, bên phải phòng 504. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-506', 'Phòng học', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 506. Cánh phải nối dài, tiếp sau phòng 503. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-502B', 'Phòng học', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 502B. Ô nhỏ ở phía trên phòng 502, cạnh cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-TRUONG-KHOA-LY-HOA', 'Phòng Trưởng khoa Lý – Hóa', 'Tầng 1', 'Khám Phá (B3) · Tầng 1. Cánh phải, giữa phòng 103 và Văn phòng Khoa Lý – Hóa.', 'uploads/0f9eb759b1fc760274248db81f43fa747c817ece.jpg'),
('B3-106', 'Văn phòng Khoa Lý – Hóa', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 106. Cánh phải, sát phòng Trưởng khoa Lý – Hóa. Số 106 đọc trên cửa.', 'uploads/715618277ec12ff927ffcd77f3caab60689c8f0e.jpg'),
('B3-TU-HOC', 'Phòng Tự học và Cố vấn học tập', 'Tầng 1', 'Khám Phá (B3) · Tầng 1. Bảng ghi “Phòng tự học và giáo viên đồng hành”, cạnh cầu thang cánh phải và phòng 108.B. Biển cửa ghi “Phòng Tự học và Cố vấn học tập”. Ảnh cửa được ghép theo các dấu hiệu mô tả trong album.', 'uploads/59ea2da0b7d96cdbceb64cc5797783b78ae8c881.jpg'),
('B3-107A', 'Phòng thí nghiệm Chế tạo và xử lý vật liệu', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 107.A. Dãy trên cánh phải, cạnh Văn phòng Khoa Lý – Hóa. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-107B', 'Phòng thí nghiệm Đặc trưng vật liệu 01', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 107.B. Cạnh phòng 107.A, đầu phải dãy trên. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-108B', 'Phòng thí nghiệm Đặc trưng vật liệu 02', 'Tầng 1', 'Khám Phá (B3) · Tầng 1 · Phòng 108.B. Cuối cánh phải dãy dưới, cạnh phòng tự học. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-207', 'Phòng thí nghiệm Khoa học tự nhiên và STEM', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 207. Cánh phải nối dài, ở cuối dãy có phòng 206.', 'uploads/d1a209bab38151c611ebec3c66b93a6ee8f7dd6d.jpg'),
('B3-208', 'Phòng thí nghiệm Vật lý phổ thông', 'Tầng 2', 'Khám Phá (B3) · Tầng 2 · Phòng 208. Cánh phải nối dài, cạnh cầu thang cuối dãy.', 'uploads/5503c598403205bf22d57510d1f73025c1dd6c06.jpg'),
('B3-307', 'Phòng thí nghiệm Điện, Từ và Quang', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 307. Cánh phải nối dài, ở cuối dãy có phòng 306.', 'uploads/bda49b4aba8dbb2b7330b6410f094d58053ae9bc.jpg'),
('B3-308', 'Phòng thí nghiệm Cơ và Nhiệt', 'Tầng 3', 'Khám Phá (B3) · Tầng 3 · Phòng 308. Cánh phải nối dài, cạnh cầu thang cuối dãy.', 'uploads/8de89da4afc7e4c490704caac25a60a91c9b4a56.jpg'),
('B3-407', 'Phòng thực hành Vật lý kỹ thuật 1', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 407. Cánh phải nối dài, ở cuối dãy có phòng 406.', 'uploads/bab3132dde16ebfb4642714e3c15198703988d66.jpg'),
('B3-408', 'Phòng thực hành Vật lý kỹ thuật 2', 'Tầng 4', 'Khám Phá (B3) · Tầng 4 · Phòng 408. Cánh phải nối dài, cạnh cầu thang cuối dãy.', 'uploads/c61d312b5aa3b05dd93610e864ad4ce5b565ceed.jpg'),
('B3-NUOC-GV', 'Phòng nước giáo viên', 'Tầng 3', 'Khám Phá (B3) · Tầng 3. Ô nhỏ ở phía trên phòng 302, kế cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-507', 'Phòng học', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 507. Cánh phải nối dài, cạnh phòng 506. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-508A', 'Phòng thí nghiệm Hóa tính toán', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 508.A. Cánh phải của tầng 5, giữa cầu thang cuối dãy và phòng 508.B.', 'uploads/7b0891064b609afbf302d22bd23e31b6f9aae418.jpg'),
('B3-508B', 'Phòng thí nghiệm Điện hóa – Vật liệu', 'Tầng 5', 'Khám Phá (B3) · Tầng 5 · Phòng 508.B. Cánh phải, cạnh phòng 508.A. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('C3-102', 'Cửa 102 tại mặt tiền Khoa Tâm lý – Giáo dục – Công tác xã hội', 'Tầng 1', 'Cân Bằng (C3) · Tầng 1 · Phòng 102. Cửa kính bên trái dưới biển khoa trong ảnh. Biển 102 không cho biết chức năng của phòng.', 'uploads/2540bfe066a030141317536f0160c71f57190f82.jpg'),
('C3-103', 'Khoa Tâm lý – Giáo dục – Công tác xã hội', 'Tầng 1', 'Cân Bằng (C3) · Tầng 1 · Phòng 103. Trường công bố địa chỉ liên hệ tại phòng 103, tòa Cân Bằng. Ảnh kèm là mặt tiền của khoa, thấy cửa 102.', 'uploads/2540bfe066a030141317536f0160c71f57190f82.jpg'),
('C4-VP-KHOA', 'Văn phòng Khoa Giáo dục Nghệ thuật và Thể chất', 'Tầng 1', 'Sắc Màu (C4) · Tầng 1. Bên trái sảnh vào trên sơ đồ, phía dưới phòng 102.', 'uploads/b96794ca86d172b79ff509ec163e455cc4ef83a9.jpg'),
('C4-TRUONG-KHOA', 'Văn phòng Trưởng khoa Giáo dục Nghệ thuật và Thể chất', 'Tầng 1', 'Sắc Màu (C4) · Tầng 1. Ngay bên phải sảnh vào, phía dưới cầu thang. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('C4-101', 'Phòng học Mỹ thuật 1', 'Tầng 1', 'Sắc Màu (C4) · Tầng 1 · Phòng 101. Bên phải hành lang, sát cầu thang. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('C4-102', 'Phòng thực hành Âm nhạc', 'Tầng 1', 'Sắc Màu (C4) · Tầng 1 · Phòng 102. Bên trái hành lang, phía trên Văn phòng khoa. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('C4-WC', 'WC nam và WC nữ', 'Tầng 1', 'Sắc Màu (C4) · Tầng 1. Cuối hành lang giữa phòng 102 và 101. Theo chiều đọc sơ đồ, WC nam bên trái và WC nữ bên phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('C4-201', 'Phòng thực hành Âm nhạc 3', 'Tầng 2', 'Sắc Màu (C4) · Tầng 2 · Phòng 201. Ô dưới cùng bên phải, sát cầu thang và phía đối diện phòng 202. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('C4-202', 'Phòng thực hành Âm nhạc 2', 'Tầng 2', 'Sắc Màu (C4) · Tầng 2 · Phòng 202. Phòng lớn ở bên trái hành lang, phía dưới 204. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('C4-203', 'Phòng thực hành Âm nhạc 4', 'Tầng 2', 'Sắc Màu (C4) · Tầng 2 · Phòng 203. Bên phải hành lang, sát phía trên cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('C4-204', 'Phòng thực hành Mỹ thuật 2', 'Tầng 2', 'Sắc Màu (C4) · Tầng 2 · Phòng 204. Ô phía trên bên trái, liền kề 205 và phía trên 202. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('C4-205', 'Phòng thực hành Âm nhạc 5', 'Tầng 2', 'Sắc Màu (C4) · Tầng 2 · Phòng 205. Ở phía trên sơ đồ, ngay bên phải 204. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'),
('TX-LOI-VAO', 'Tòa Thanh Xuân', NULL, 'Ký túc xá Thanh Xuân. Lối vào khu ký túc xá có biển Thanh Xuân trên cột hồng, bên trái chân cầu thang.', 'uploads/b56d216a33ffdc555c3bced8f3830b895ca315a6.jpg'),
('KN-LOI-VAO', 'Tòa Kết Nối', NULL, 'Ký túc xá Kết Nối. Biển Kết Nối trên cột hồng ở sảnh có cầu thang.', 'uploads/f72017bc947ae4f60f0ef6d60799298b04f563b9.jpg'),
('NT-LOI-VAO', 'Tòa Nghĩa Tình', NULL, 'Ký túc xá Nghĩa Tình. Sảnh có biển Nghĩa Tình trên cột, cạnh cửa 109 và cầu thang.', 'uploads/a7c10db1f57ec04c52b54e949402af5d00d4a9d4.jpg'),
('NT-109', 'Phòng 109', 'Tầng 1', 'Ký túc xá Nghĩa Tình · Tầng 1 · Phòng 109. Ngay bên phải cột mang biển Nghĩa Tình khi nhìn từ ngoài vào.', 'uploads/a7c10db1f57ec04c52b54e949402af5d00d4a9d4.jpg'),
('TDTT-NHA-TAP', 'Nhà tập thể dục thể thao đa năng', NULL, 'Nhà tập thể dục thể thao đa năng. Biển tên ở mép mái ngay trên sảnh vào của nhà tập.', 'uploads/8bb405b438e4d0c6a9817e85980384c05eb236c4.jpg'),
('KS-WC-T1', 'Khu vệ sinh', 'Tầng 1', 'Khai Sáng (A) · Tầng 1. Hai ô WC ở đầu trái dãy dưới của sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-WC-T2', 'Khu vệ sinh', 'Tầng 2', 'Khai Sáng (A) · Tầng 2. Hai ô WC ở đầu trái dãy dưới của sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('KS-WC-T3', 'Khu vệ sinh', 'Tầng 3', 'Khai Sáng (A) · Tầng 3. Hai ô WC ở đầu trái dãy dưới của sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'),
('B1-WC-T1', 'Khu vệ sinh', 'Tầng 1', 'Khát Vọng (B1) · Tầng 1. Hai đầu dãy đều có WC nam và WC nữ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-WC-T2', 'Khu vệ sinh', 'Tầng 2', 'Khát Vọng (B1) · Tầng 2. Hai đầu dãy đều có WC nam và WC nữ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B1-WC-T3', 'Khu vệ sinh', 'Tầng 3', 'Khát Vọng (B1) · Tầng 3. Hai đầu dãy đều có WC nam và WC nữ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg'),
('B3-WC-T1', 'Khu vệ sinh', 'Tầng 1', 'Khám Phá (B3) · Tầng 1. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-WC-T2', 'Khu vệ sinh', 'Tầng 2', 'Khám Phá (B3) · Tầng 2. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-WC-T3', 'Khu vệ sinh', 'Tầng 3', 'Khám Phá (B3) · Tầng 3. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-WC-T4', 'Khu vệ sinh', 'Tầng 4', 'Khám Phá (B3) · Tầng 4. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('B3-WC-T5', 'Khu vệ sinh', 'Tầng 5', 'Khám Phá (B3) · Tầng 5. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg'),
('A5-WC-T1', 'Khu vệ sinh', 'Tầng 1', 'Khuê Văn (A5) · Tầng 1. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-WC-T2', 'Khu vệ sinh', 'Tầng 2', 'Khuê Văn (A5) · Tầng 2. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-WC-T3', 'Khu vệ sinh', 'Tầng 3', 'Khuê Văn (A5) · Tầng 3. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-WC-T4', 'Khu vệ sinh', 'Tầng 4', 'Khuê Văn (A5) · Tầng 4. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A5-WC-T5', 'Khu vệ sinh', 'Tầng 5', 'Khuê Văn (A5) · Tầng 5. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'),
('A6-WC-T2', 'Khu vệ sinh', 'Tầng 2', 'Đoàn Kết (A6) · Tầng 2. Ở cánh phải, gần cụm cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-WC-T3', 'Khu vệ sinh', 'Tầng 3', 'Đoàn Kết (A6) · Tầng 3. Ở cánh phải, gần cụm cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-WC-T4', 'Khu vệ sinh', 'Tầng 4', 'Đoàn Kết (A6) · Tầng 4. Ở cánh phải, gần cụm cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('A6-WC-T5', 'Khu vệ sinh', 'Tầng 5', 'Đoàn Kết (A6) · Tầng 5. Ở cánh phải, gần cụm cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg'),
('B2-WC-T2', 'Khu vệ sinh', 'Tầng 2', 'Sáng Tạo (B2) · Tầng 2. WC nữ ở đầu trái, WC nam ở đầu phải. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg'),
('B2-WC-T3', 'WC nữ', 'Tầng 3', 'Sáng Tạo (B2) · Tầng 3. Đầu trái sơ đồ, cạnh phòng 301. Ảnh kèm là sơ đồ tầng của tòa.', 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg');

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 3.' THEN 'Sơ đồ các tầng của tòa Khai Sáng (A).' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') OR image_url = 'uploads/a33e76a7236c169ec833f33dc6bb14c764d7216c.jpg' THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END
WHERE code = 'KHAI-SANG' AND name = 'Tòa Khai Sáng' AND ((description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 3.' OR (image_url IS NULL OR image_url = '') OR image_url = 'uploads/a33e76a7236c169ec833f33dc6bb14c764d7216c.jpg');

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sơ đồ các tầng của tòa Khai Tâm (A1).' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg' ELSE image_url END
WHERE code = 'A1' AND name = 'Giảng đường Khai Tâm (A1)' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sơ đồ các tầng của tòa Khai Trí (A2).' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg' ELSE image_url END
WHERE code = 'A2' AND name = 'Tòa Khai Trí (A2)' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 5.' THEN 'Sơ đồ các tầng của tòa Khuê Văn (A5).' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END
WHERE code = 'A5' AND name = 'Tòa Khuê Văn (A5)' AND ((description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 5.' OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 5.' THEN 'Sơ đồ các tầng của tòa Đoàn Kết (A6).' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END
WHERE code = 'A6' AND name = 'Giảng đường Đoàn Kết (A6)' AND ((description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 5.' OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 3.' THEN 'Sơ đồ các tầng của tòa Khát Vọng (B1).' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END
WHERE code = 'B1' AND name = 'Giảng đường Khát Vọng (B1)' AND ((description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 3.' OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 3.' THEN 'Sơ đồ các tầng của tòa Sáng Tạo (B2).' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END
WHERE code = 'B2' AND name = 'Tòa Sáng Tạo (B2)' AND ((description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 3.' OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 5.' THEN 'Sơ đồ các tầng của tòa Khám Phá (B3).' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END
WHERE code = 'B3' AND name = 'Giảng đường Khám Phá (B3)' AND ((description IS NULL OR description = '') OR description = 'Sơ đồ các phòng từ tầng 1 đến tầng 5.' OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sơ đồ các tầng của tòa Sắc Màu (C4).' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END
WHERE code = 'C4' AND name = 'Tòa Sắc Màu (C4)' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 1. Dãy trên, ô đầu tiên sau cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'KS-PHO-KHTC' AND name = 'Phó trưởng phòng Kế hoạch – Tài chính' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 1. Dãy trên, giữa phòng Phó trưởng phòng Kế hoạch – Tài chính và Phòng Kế hoạch – Tài chính. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'KS-TT-DICH-VU' AND name = 'Trung tâm Dịch vụ tổng hợp và Sự kiện' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 1. Dãy trên, giữa Trung tâm Dịch vụ tổng hợp và Sự kiện và Tổ Công tác Đảng – Đoàn thể.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/1ad512e6872415bc8560f58b204c315881476732.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'KS-KHTC-T1' AND name = 'Phòng Kế hoạch – Tài chính' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 1. Cuối dãy trên bên phải, cạnh Phòng Kế hoạch – Tài chính.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/59e3519bc7cd3f9d7529490702cd856e5f8ade48.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'KS-TO-DANG-DOAN' AND name = 'Tổ Công tác Đảng – Đoàn thể' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 1. Hai gian liền nhau ở dãy dưới, giữa khu vệ sinh bên trái và cầu thang bên phải.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/211617d2e4dd1afdb69e4b019fc692ad25e65161.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'KS-TO-CHUC-HANH-CHINH' AND name = 'Phòng Tổ chức – Hành chính' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 2. Dãy trên, giữa cầu thang trái và Phòng Hiệu trưởng. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'KS-PHO-TCHC' AND name = 'Phó trưởng phòng Tổ chức – Hành chính' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 2. Giữa dãy trên, giữa phòng Phó trưởng phòng Tổ chức – Hành chính và phòng Phó hiệu trưởng. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'KS-HIEU-TRUONG' AND name = 'Phòng Hiệu trưởng' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 2. Ba gian. Một gian ở cuối dãy trên bên phải, hai gian liền nhau ở dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'KS-PHO-HT-T2' AND name = 'Các phòng Phó hiệu trưởng' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 3. Dãy trên, giữa cầu thang trái và Văn phòng Quản lý dự án. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'KS-KHTC-T3' AND name = 'Phòng Kế hoạch – Tài chính' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 3. Dãy trên, giữa Phòng Kế hoạch – Tài chính và Phòng Cơ sở vật chất. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'KS-QUAN-LY-DU-AN' AND name = 'Văn phòng Quản lý dự án – Phòng Cơ sở vật chất' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 3. Dãy trên, giữa Văn phòng Quản lý dự án và phòng Trưởng phòng Kế hoạch – Tài chính. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'KS-CSVC' AND name = 'Phòng Cơ sở vật chất' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 3. Cuối dãy trên bên phải, cạnh Phòng Cơ sở vật chất. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'KS-TRUONG-KHTC' AND name = 'Trưởng phòng Kế hoạch – Tài chính' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 3. Dãy dưới, bên trái phòng Trưởng phòng Cơ sở vật chất. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'KS-TRUONG-TCHC' AND name = 'Trưởng phòng Tổ chức – Hành chính' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 3. Dãy dưới, giữa phòng Trưởng phòng Tổ chức – Hành chính và Phó hiệu trưởng. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'KS-TRUONG-CSVC' AND name = 'Trưởng phòng Cơ sở vật chất' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 3. Dãy dưới, ngay bên trái cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'KS-PHO-HT-T3' AND name = 'Phòng Phó hiệu trưởng' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Tâm (A1) · Tầng 1 · Phòng 101. Bên trái cầu thang giữa tòa. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A1-101' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Tâm (A1) · Tầng 1 · Phòng 102. Ngay bên phải cầu thang, tiếp giáp phòng 103. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A1-102' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Tâm (A1) · Tầng 1 · Phòng 103. Cuối dãy bên phải, kế phòng 102. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A1-103' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Tâm (A1) · Tầng 2 · Phòng 201. Đầu trái sơ đồ, cạnh phòng nước giáo viên 202. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A1-201' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Tâm (A1) · Tầng 2 · Phòng 202. Giữa phòng học 201 và cầu thang. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A1-202' AND name = 'Phòng nước giáo viên' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Tâm (A1) · Tầng 2 · Phòng 203. Ngay bên phải cầu thang, cạnh 204. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A1-203' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Tâm (A1) · Tầng 2 · Phòng 204. Cuối dãy bên phải, kế phòng 203. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c0ad36f7cf60a2b9f02b4b46b8d4aa78c3a57283.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A1-204' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 1 · Phòng 102. Cánh trái, kế phòng Phó trưởng phòng CTSV. Số 102 theo địa chỉ do Trường công bố.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c3632341d8522ee365e9d7a6ee45a0ef64549e44.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A2-102' AND name = 'Phòng Công tác Sinh viên' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 1. Ô liền bên trái cầu thang, cạnh Phòng Công tác Sinh viên. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A2-PHO-CTSV' AND name = 'Phó trưởng phòng Công tác sinh viên' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 1. Bên phải cầu thang, phía đối diện cụm Công tác sinh viên.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/01eb9cc4771e80e32bb51d6271e4fcd155d9df27.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A2-KH-HTQT-T1' AND name = 'Phòng Khoa học và Hợp tác quốc tế' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 2 · Phòng 201. Tên đơn vị có ở hai đầu tầng 2. Số 201 đọc được trên ảnh cửa. Sơ đồ không đánh số riêng cho hai đầu.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/fdf922832294aa3dc3785f1c0a15c24381d8b5d0.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A2-201' AND name = 'Phòng Đào tạo và Bảo đảm chất lượng' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 2. Cụm bên trái cầu thang, giữa Phòng Đào tạo và phòng Trưởng phòng. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A2-PHO-DAO-TAO' AND name = 'Phó trưởng phòng Đào tạo và Bảo đảm chất lượng' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 2. Ngay bên trái cầu thang, kế phòng Phó trưởng phòng. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A2-TRUONG-DAO-TAO' AND name = 'Trưởng phòng Đào tạo và Bảo đảm chất lượng' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 3. Đầu trái sơ đồ, cạnh phòng Giám đốc Trung tâm Học tập suốt đời. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A2-KH-HTQT-T3' AND name = 'Phòng Khoa học và Hợp tác quốc tế' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 3. Giữa Phòng Khoa học và Hợp tác quốc tế và Trung tâm Học tập suốt đời. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A2-GD-HOC-SUOT-DOI' AND name = 'Giám đốc Trung tâm Học tập suốt đời' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 3. Ngay bên trái cầu thang, kế phòng Giám đốc trung tâm. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A2-TT-HOC-SUOT-DOI' AND name = 'Trung tâm Học tập suốt đời' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 3. Ngay bên phải cầu thang, cạnh phòng Trưởng phòng CTSV. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A2-TRUONG-KH-HTQT' AND name = 'Trưởng phòng Khoa học và Hợp tác quốc tế' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Trí (A2) · Tầng 3. Cuối dãy bên phải, cạnh phòng Trưởng phòng Khoa học và Hợp tác quốc tế. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A2-TRUONG-CTSV' AND name = 'Trưởng phòng Công tác sinh viên' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 1 · Phòng 101. Dãy dưới, đầu trái, cạnh 102. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-101' AND name = 'Phòng làm việc' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 1 · Phòng 102. Dãy dưới, đầu trái, cạnh 101. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-102' AND name = 'Phòng làm việc' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 1 · Phòng 103. Dãy trên, đầu trái, cạnh 104. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-103' AND name = 'Phòng làm việc' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 1 · Phòng 104. Dãy trên, giữa 103 và cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-104' AND name = 'Phòng làm việc' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 1 · Phòng 105. Ngay bên phải cầu thang trái, cạnh 106. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-105' AND name = 'Phòng họp Hải Hòa' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 1 · Phòng 106. Giữa các phòng họp 105 và 107. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-106' AND name = 'Phòng họp Hòa Bình' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 1 · Phòng 107. Giữa các phòng 106 và 108. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-107' AND name = 'Phòng họp Hạnh Phúc' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 1 · Phòng 108. Ngay bên trái cầu thang phải, cạnh 107. Trên bảng là “Phòng họp 108”. Biển cửa và địa chỉ Trường công bố xác nhận Văn phòng Công đoàn.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/bd6825019fceb52c515d03417192334fa7f031cd.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-108' AND name = 'Văn phòng Công đoàn' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 1' THEN 'Khuê Văn (A5) · Tầng 1. Hai ô ở phía bên phải cầu thang phải, ở hai phía hành lang.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/68d4a7ac1fdf91771abe7d1bef9473c2320332ea.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-TT-CNTT-HLS' AND name = 'Trung tâm Công nghệ thông tin và Học liệu số' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 1' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 2' THEN 'Khuê Văn (A5) · Tầng 2 · Phòng 204. Dãy trên, ngoài cùng bên trái cạnh Văn phòng Khoa Ngữ văn – Truyền thông.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/381eddad44172828a9553de2f918a3528f25a29e.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-VP-SU-DIA-CT' AND name = 'Văn phòng Khoa Sử – Địa – Chính trị' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 2' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 2' THEN 'Khuê Văn (A5) · Tầng 2. Dãy trên, giữa Văn phòng Khoa Sử – Địa – Chính trị và cầu thang trái.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/ee9329dc732c19246ab99651454466dece14b055.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-VP-NGU-VAN-TT' AND name = 'Văn phòng Khoa Ngữ văn – Truyền thông' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 2' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 2' THEN 'Khuê Văn (A5) · Tầng 2. Dãy trên, giữa cầu thang phải và Văn phòng Khoa Toán – Tin.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/5871085ec0e96a7412ddfc57f05eb0539779b5dc.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-VP-GDTH-MN' AND name = 'Văn phòng Khoa Giáo dục Tiểu học – Mầm non' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 2' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 2' THEN 'Khuê Văn (A5) · Tầng 2. Dãy trên, ngoài cùng bên phải, cạnh Văn phòng Khoa Giáo dục Tiểu học – Mầm non.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/9eb99d97a9f4663ed75d677de9cca33d25428baa.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-VP-TOAN-TIN' AND name = 'Văn phòng Khoa Toán – Tin' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 2' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2. Ô ngoài cùng bên trái dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-TRUONG-SU-DIA-CT' AND name = 'Trưởng khoa Sử – Địa – Chính trị' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2. Dãy dưới, kế phòng họp 201. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-TRUONG-NGU-VAN-TT' AND name = 'Trưởng khoa Ngữ văn – Truyền thông' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2. Dãy dưới, bên phải phòng họp 215. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-TRUONG-GDTH-MN' AND name = 'Trưởng khoa Giáo dục Tiểu học – Mầm non' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2. Ô ngoài cùng bên phải dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-TRUONG-TOAN-TIN' AND name = 'Trưởng khoa Toán – Tin' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2 · Phòng 201. Dãy dưới, gần cầu thang trái, cạnh phòng Trưởng khoa Ngữ văn – Truyền thông. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-201' AND name = 'Phòng họp' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2 · Phòng 206. Phòng đầu sau cầu thang trái, liền kề 207. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-206' AND name = 'Phòng 206' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2 · Phòng 207. Dãy trên, giữa phòng 206 và 208. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-207' AND name = 'Phòng 207' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2 · Phòng 208. Dãy trên, giữa phòng 207 và 209. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-208' AND name = 'Phòng 208' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2 · Phòng 209. Dãy trên, giữa phòng 208 và 210. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-209' AND name = 'Phòng 209' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2 · Phòng 210. Phòng cuối trước cầu thang phải, liền kề 209. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-210' AND name = 'Phòng 210' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2 · Phòng 215. Dãy dưới, gần cầu thang phải, cạnh phòng Trưởng khoa Giáo dục Tiểu học – Mầm non. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-215' AND name = 'Phòng họp' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 3 · Phòng 3.01 — Biển trên cửa ghi “Multimedia Lab A5-301”.' THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 301. Dãy dưới cạnh cầu thang trái, kế Phòng Sản xuất học liệu.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/bcf2f55ef299204227cca1e3ddd11cb7cb5a4310.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-301' AND name = 'Phòng Studio' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 3 · Phòng 3.01 — Biển trên cửa ghi “Multimedia Lab A5-301”.' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 3 · Phòng 3.02' THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 302. Ở đầu trái của tầng, kế Studio 301. Cửa ghi 3.02.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8329aa8e119ec480155a263ed9705af6c3aa2585.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-302' AND name = 'Phòng Sản xuất học liệu' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 3 · Phòng 3.02' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 303. Dãy trên, ngay sau cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-303' AND name = 'Phòng hội thảo' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 304. Dãy trên, giữa 303 và 305. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-304' AND name = 'Phòng máy tính' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 305. Dãy trên, giữa 304 và 306. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-305' AND name = 'Phòng máy tính' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 306. Dãy trên, giữa 305 và 307. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-306' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 307. Dãy trên, sát cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-307' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 308. Ở đầu phải của tầng, cạnh cầu thang. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-308' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 3 · Phòng 3.09' THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 309. Dãy dưới, giữa phòng 310 và 308. Cửa ghi 3.09.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/36016a10da9023bd52a9dc7fb259134006280961.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-309' AND name = 'Phòng làm việc giảng viên' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 3 · Phòng 3.09' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 3 · Phòng 310. Sơ đồ ghi phòng nước giáo viên, cạnh 309. Ảnh cửa 3.10 tại khu vực này ghi “Phục vụ giảng đường”. Ảnh cửa được ghép theo các dấu hiệu mô tả trong album.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/1ccf898e9ae172f2c208fba3b6043e61b62222df.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-310' AND name = 'Phòng nước giáo viên / Phục vụ giảng đường' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4 · Phòng 401. Dãy dưới sát cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-401' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4 · Phòng 402. Ô ngoài cùng bên trái, sát cầu thang trái. Ảnh 4.02 được ghép theo số phòng và kiểu cửa. Ảnh cửa được ghép theo các dấu hiệu mô tả trong album.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/fad87691ef5d1c54dc1febec8b62a865b1c518e0.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-402' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4 · Phòng 403. Dãy trên, ngay bên phải cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-403' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4 · Phòng 404A. Dãy trên, giữa 403 và 404B. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-404A' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4 · Phòng 404B. Dãy trên, giữa 404A và 404C. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-404B' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4 · Phòng 404C. Dãy trên, bên phải 404B. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-404C' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4 · Phòng 406. Dãy trên, ngoài cùng bên phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-406' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4 · Phòng 407. Dãy dưới, ngoài cùng bên phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-407' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4 · Phòng 408. Dãy dưới, sát 407, phía cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-408' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 4' THEN 'Khuê Văn (A5) · Tầng 4. Giữa 404C và cầu thang phải, ở dãy trên.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/073bd5e9563d0caf28f074ef091bb9c3712233c5.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-GD-TT-TIENG-VIET' AND name = 'Phòng Giám đốc Trung tâm Tiếng Việt và Văn hóa Việt' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 4' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 5' THEN 'Khuê Văn (A5) · Tầng 5. Không gian lớn giữa tầng 5. Sảnh giải lao ở phía bên phải.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8eaa77471afdca683664c3f0ea22295ab1b50582.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'A5-HOI-TRUONG-HUU-NGHI' AND name = 'Hội trường Hữu Nghị' AND ((description IS NULL OR description = '') OR description = 'Khuê Văn (A5) · Tầng 5' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 5. Bên phải Hội trường Hữu Nghị, cạnh cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'A5-SANH-GIAI-LAO' AND name = 'Sảnh giải lao' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Đoàn Kết (A6) · Tầng 1' THEN 'Đoàn Kết (A6) · Tầng 1. Ở đầu trái, sát cầu thang trái theo sơ đồ A6.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/223eb99705fa7017f419da5ab5679ac8a71b9c55.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A6-TT-TIENG-VIET' AND name = 'Trung tâm Tiếng Việt và Văn hóa Việt' AND ((description IS NULL OR description = '') OR description = 'Đoàn Kết (A6) · Tầng 1' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 1. Không gian lớn ở giữa, giữa hai cụm cầu thang. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A6-TU-HOC' AND name = 'Khu vực tự học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 1. Ở đầu phải, cạnh cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A6-TIN-HOC-DGNL' AND name = 'Trung tâm Tin học và Đánh giá năng lực' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 1. Tầng 1 theo trang liên hệ của Đoàn và Hội. Nhận diện bằng chữ trên cửa kính.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e1c339162e5924cfcbed847829ca9f448f75d40a.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A6-DOAN-HOI' AND name = 'Văn phòng Đoàn Thanh niên – Hội Sinh viên' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 1 · Phòng 101. Cánh phải, phía trên Trung tâm Tin học và Đánh giá năng lực trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A6-101' AND name = 'Phòng thiết bị' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 2 · Phòng 201. Ở đầu trái, cạnh cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A6-201' AND name = 'Phòng 201' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 3 · Phòng 301. Ở đầu trái, cạnh cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A6-301' AND name = 'Phòng 301' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 4 · Phòng 401. Ở đầu trái, cạnh cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A6-401' AND name = 'Phòng 401' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 5 · Phòng 501. Ở đầu trái, cạnh cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'A6-501' AND name = 'Phòng 501' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Đoàn Kết (A6) · Tầng 2' THEN 'Đoàn Kết (A6) · Tầng 2. Không gian lớn ở giữa tầng 2, bên phải phòng 201.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/822ffae4293fafa59e12331c4a38f0483991df1f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A6-HOI-TRUONG-DAT-QUANG' AND name = 'Hội trường Đất Quảng' AND ((description IS NULL OR description = '') OR description = 'Đoàn Kết (A6) · Tầng 2' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 3 · Phòng 302. Giữa tầng 3, bên phải phòng 301. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A6-302' AND name = 'Hội trường' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 4 · Phòng 402. Một trong hai phòng lớn ở giữa tầng, bên trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A6-402' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 4 · Phòng 403. Một trong hai phòng lớn ở giữa tầng, bên phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A6-403' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 5 · Phòng 502. Một trong hai phòng lớn ở giữa tầng, bên trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'A6-502' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 5 · Phòng 503. Một trong hai phòng lớn ở giữa tầng, bên phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'A6-503' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 4 · Phòng 401. Ô nhỏ bên phải phòng 403, cạnh WC nam. Trên bảng, ô này và phòng đầu trái đều mang số 401. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A6-NUOC-GV' AND name = 'Phòng nước giáo viên' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 5 · Phòng 504. Cánh phải, giữa phòng 503 và WC nam. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'A6-504' AND name = 'Phòng chuyên đề' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 1. Giữa cầu thang đầu trái và phòng 102. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B1-PHUC-VU' AND name = 'Phục vụ giảng đường' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 1 · Phòng 102. Phòng đầu dãy sau điểm Phục vụ giảng đường. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B1-102' AND name = 'Phòng 102' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 1 · Phòng 103. Trong dãy phòng, giữa 102 và 104. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B1-103' AND name = 'Phòng 103' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 1 · Phòng 104. Trong dãy phòng, giữa 103 và 105. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B1-104' AND name = 'Phòng 104' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 1 · Phòng 105. Trong dãy phòng, giữa 104 và 106. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B1-105' AND name = 'Phòng 105' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 1 · Phòng 106. Trong dãy phòng, giữa 105 và 107. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B1-106' AND name = 'Phòng 106' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 1 · Phòng 107. Cuối dãy, giữa 106 và khu vệ sinh bên phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B1-107' AND name = 'Phòng làm việc giảng viên' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 2 · Phòng 201. Phòng đầu dãy, ngay bên phải cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B1-201' AND name = 'Phòng 201' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 2 · Phòng 202. Trong dãy phòng, giữa 201 và 203. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B1-202' AND name = 'Phòng 202' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 2 · Phòng 203. Trong dãy phòng, giữa 202 và 204. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B1-203' AND name = 'Phòng 203' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 2 · Phòng 204. Trong dãy phòng, giữa 203 và 205. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B1-204' AND name = 'Phòng 204' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 2 · Phòng 205. Trong dãy phòng, giữa 204 và 206. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B1-205' AND name = 'Phòng 205' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 2 · Phòng 206. Trong dãy phòng, giữa 205 và 207. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B1-206' AND name = 'Phòng 206' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 2 · Phòng 207. Cuối dãy, giữa 206 và khu vệ sinh bên phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B1-207' AND name = 'Phòng 207' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 3 · Phòng 301. Phòng đầu dãy, ngay bên phải cầu thang trái. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B1-301' AND name = 'Phòng 301' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 3 · Phòng 302. Trong dãy phòng, giữa 301 và 303. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B1-302' AND name = 'Phòng 302' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 3 · Phòng 303. Trong dãy phòng, giữa 302 và 304. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B1-303' AND name = 'Phòng 303' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 3 · Phòng 304. Trong dãy phòng, giữa 303 và 305. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B1-304' AND name = 'Phòng 304' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 3 · Phòng 305. Trong dãy phòng, giữa 304 và 306. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B1-305' AND name = 'Phòng 305' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 3 · Phòng 306. Trong dãy phòng, giữa 305 và 307. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B1-306' AND name = 'Phòng 306' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 3 · Phòng 307. Cuối dãy, giữa 306 và khu vệ sinh bên phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B1-307' AND name = 'Phòng 307' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 1. Ở cuối bên phải sơ đồ tầng 1, sau cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B1-CAN-TIN' AND name = 'Căn tin Highlands' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 1. Đầu trái của dãy, cạnh phòng Trưởng khoa. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-VP-SINH-NN-MT' AND name = 'Văn phòng Khoa Sinh – Nông nghiệp – Môi trường' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 1. Giữa Văn phòng khoa và phòng 102. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-TRUONG-SINH-NN-MT' AND name = 'Trưởng khoa Sinh – Nông nghiệp – Môi trường' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 1. Ô ở giữa phía dưới hành lang trên bảng. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-DOI-MOI-SANG-TAO' AND name = 'Trung tâm Đổi mới sáng tạo và Khởi nghiệp' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 1 · Phòng 102. Bên trái cầu thang, cạnh phòng 103. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-102' AND name = 'Phòng thí nghiệm Công nghệ môi trường' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 1 · Phòng 103. Ngay bên trái cầu thang. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-103' AND name = 'Phòng thí nghiệm Công nghệ sinh học thực vật' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 1 · Phòng 104. Bên phải cầu thang, cạnh 105. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-104' AND name = 'Phòng thí nghiệm Hợp chất tự nhiên và dược liệu' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sáng Tạo (B2) · Tầng 1 · Phòng 105' THEN 'Sáng Tạo (B2) · Tầng 1 · Phòng 105. Giữa 104 và phòng Công nghệ sinh học tế bào.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/22130d42390d67369575ef0cd2b1f268d6ba17e9.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-105' AND name = 'Phòng thí nghiệm Open PCR Lab' AND ((description IS NULL OR description = '') OR description = 'Sáng Tạo (B2) · Tầng 1 · Phòng 105' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sáng Tạo (B2) · Tầng 1 · Phòng 106' THEN 'Sáng Tạo (B2) · Tầng 1 · Phòng 106. Trong dãy bên phải, trước 107.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/ae960915c78aa5f4d8fa665c6df68a1bc7c51c43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-106' AND name = 'Phòng thí nghiệm Sinh học phân tử' AND ((description IS NULL OR description = '') OR description = 'Sáng Tạo (B2) · Tầng 1 · Phòng 106' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sáng Tạo (B2) · Tầng 1 · Phòng 107' THEN 'Sáng Tạo (B2) · Tầng 1 · Phòng 107. Giữa phòng 106 và 108.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/fe5d7128155de136ceb4117446f4d9d06844f4b0.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-107' AND name = 'Phòng thí nghiệm Công nghệ tảo' AND ((description IS NULL OR description = '') OR description = 'Sáng Tạo (B2) · Tầng 1 · Phòng 107' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Sáng Tạo (B2) · Tầng 1 · Phòng 108' THEN 'Sáng Tạo (B2) · Tầng 1 · Phòng 108. Ô cuối dãy bên phải cạnh 107.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/a6414580a4a828b07c02a29f0ceda83f7049bbed.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-108' AND name = 'Phòng giống động vật phù du' AND ((description IS NULL OR description = '') OR description = 'Sáng Tạo (B2) · Tầng 1 · Phòng 108' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 1. Giữa phòng 105 và 106. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B2-CNSH-TE-BAO' AND name = 'Phòng thí nghiệm Công nghệ sinh học tế bào' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2 · Phòng 201.A. Bên trái cầu thang, cạnh 201.B. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-201A' AND name = 'Phòng thí nghiệm Hóa hữu cơ – Hợp chất thiên nhiên' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2 · Phòng 201.B. Giữa 201.A và 202.A. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-201B' AND name = 'Phòng thí nghiệm Sắc ký' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2 · Phòng 202.A. Giữa 201.B và 202.B. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-202A' AND name = 'Phòng thí nghiệm Tổng hợp hữu cơ' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2 · Phòng 202.B. Giữa 202.A và 203. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-202B' AND name = 'Phòng thí nghiệm Quang phổ' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2 · Phòng 203. Ngay bên trái cầu thang. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-203' AND name = 'Phòng thí nghiệm Xử lý mẫu' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2 · Phòng 204. Bên phải cầu thang, cạnh 205. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-204' AND name = 'Phòng thí nghiệm Hóa phân tích' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2 · Phòng 205. Giữa 204 và 206. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-205' AND name = 'Phòng thí nghiệm Hóa vô cơ' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2 · Phòng 206. Cuối dãy bên phải, sau 205. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-206' AND name = 'Phòng thí nghiệm Hóa lí – Phương pháp giảng dạy hóa học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2. Ở giữa, phía dưới hành lang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-TU-HOC' AND name = 'Khu tự học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 3 · Phòng 301. Đầu trái của dãy, cạnh 302. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B2-301' AND name = 'Văn phòng hợp tác Khoa Sinh – Nông nghiệp – Môi trường và Hội Động vật học Frankfurt' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 3 · Phòng 302. Giữa phòng 301 và 303. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B2-302' AND name = 'Phòng thí nghiệm Hóa đại cương' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 3 · Phòng 303. Giữa phòng 302 và 304. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B2-303' AND name = 'Phòng thí nghiệm Dữ liệu không gian môi trường' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 3 · Phòng 304. Bên trái cầu thang. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B2-304' AND name = 'Phòng thí nghiệm Công nghệ vi sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 3 · Phòng 305. Bên phải cầu thang. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B2-305' AND name = 'Phòng thí nghiệm Công nghệ sau thu hoạch' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 3 · Phòng 306. Giữa 305 và 307. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B2-306' AND name = 'Phòng thí nghiệm Hữu cơ – Hóa dược' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 3 · Phòng 307. Giữa 306 và 308. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B2-307' AND name = 'Phòng thí nghiệm Công nghệ nấm' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 3 · Phòng 308. Phía phải của dãy, cạnh 307. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B2-308' AND name = 'Phòng thí nghiệm Sinh học đại cương và phương pháp giảng dạy' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1 · Phòng 101. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-101' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1 · Phòng 102. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-102' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1 · Phòng 103. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-103' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1 · Phòng 104. Dãy trên cạnh phòng 105. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-104' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1 · Phòng 105. Dãy trên, bên phải phòng 104. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-105' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 2 · Phòng 201. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-201' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 2 · Phòng 202. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-202' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 2 · Phòng 203. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-203' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 2 · Phòng 204. Dãy trên cạnh phòng 205. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-204' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 2 · Phòng 205. Dãy trên, bên phải phòng 204. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-205' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 2 · Phòng 206. Cánh phải nối dài, tiếp sau phòng 203. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-206' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 2 · Phòng 202B. Ô nhỏ ở phía trên phòng 202, cạnh cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-202B' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 3 · Phòng 301. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-301' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 3 · Phòng 302. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-302' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 3 · Phòng 303. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-303' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 3 · Phòng 304. Dãy trên cạnh phòng 305. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-304' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 3 · Phòng 305. Dãy trên, bên phải phòng 304. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-305' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 3 · Phòng 306. Cánh phải nối dài, tiếp sau phòng 303. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-306' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 4 · Phòng 401. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-401' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 4 · Phòng 402. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-402' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 4 · Phòng 403. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-403' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 4 · Phòng 404. Dãy trên cạnh phòng 405. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-404' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 4 · Phòng 405. Dãy trên, bên phải phòng 404. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-405' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 4 · Phòng 406. Cánh phải nối dài, tiếp sau phòng 403. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-406' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 4 · Phòng 402B. Ô nhỏ ở phía trên phòng 402, cạnh cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-402B' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5 · Phòng 501. Đầu trái, phía cầu thang cong. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-501' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5 · Phòng 502. Khối bên trái cầu thang giữa, dưới cụm vệ sinh trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-502' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5 · Phòng 503. Ngay bên phải cầu thang giữa, dãy dưới. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-503' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5 · Phòng 504. Dãy trên cạnh phòng 505. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-504' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5 · Phòng 505. Dãy trên, bên phải phòng 504. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-505' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5 · Phòng 506. Cánh phải nối dài, tiếp sau phòng 503. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-506' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5 · Phòng 502B. Ô nhỏ ở phía trên phòng 502, cạnh cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-502B' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 1' THEN 'Khám Phá (B3) · Tầng 1. Cánh phải, giữa phòng 103 và Văn phòng Khoa Lý – Hóa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/0f9eb759b1fc760274248db81f43fa747c817ece.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-TRUONG-KHOA-LY-HOA' AND name = 'Phòng Trưởng khoa Lý – Hóa' AND ((description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 1' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 1 · Phòng 106 — Trên cửa ghi số 106. Biển bên cạnh ghi Phó trưởng khoa và Thư ký khoa.' THEN 'Khám Phá (B3) · Tầng 1 · Phòng 106. Cánh phải, sát phòng Trưởng khoa Lý – Hóa. Số 106 đọc trên cửa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/715618277ec12ff927ffcd77f3caab60689c8f0e.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-106' AND name = 'Văn phòng Khoa Lý – Hóa' AND ((description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 1 · Phòng 106 — Trên cửa ghi số 106. Biển bên cạnh ghi Phó trưởng khoa và Thư ký khoa.' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1. Bảng ghi “Phòng tự học và giáo viên đồng hành”, cạnh cầu thang cánh phải và phòng 108.B. Biển cửa ghi “Phòng Tự học và Cố vấn học tập”. Ảnh cửa được ghép theo các dấu hiệu mô tả trong album.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/59ea2da0b7d96cdbceb64cc5797783b78ae8c881.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-TU-HOC' AND name = 'Phòng Tự học và Cố vấn học tập' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1 · Phòng 107.A. Dãy trên cánh phải, cạnh Văn phòng Khoa Lý – Hóa. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-107A' AND name = 'Phòng thí nghiệm Chế tạo và xử lý vật liệu' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1 · Phòng 107.B. Cạnh phòng 107.A, đầu phải dãy trên. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-107B' AND name = 'Phòng thí nghiệm Đặc trưng vật liệu 01' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1 · Phòng 108.B. Cuối cánh phải dãy dưới, cạnh phòng tự học. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-108B' AND name = 'Phòng thí nghiệm Đặc trưng vật liệu 02' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 2 · Phòng 207' THEN 'Khám Phá (B3) · Tầng 2 · Phòng 207. Cánh phải nối dài, ở cuối dãy có phòng 206.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/d1a209bab38151c611ebec3c66b93a6ee8f7dd6d.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-207' AND name = 'Phòng thí nghiệm Khoa học tự nhiên và STEM' AND ((description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 2 · Phòng 207' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 2 · Phòng 208' THEN 'Khám Phá (B3) · Tầng 2 · Phòng 208. Cánh phải nối dài, cạnh cầu thang cuối dãy.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/5503c598403205bf22d57510d1f73025c1dd6c06.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-208' AND name = 'Phòng thí nghiệm Vật lý phổ thông' AND ((description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 2 · Phòng 208' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 3 · Phòng 307' THEN 'Khám Phá (B3) · Tầng 3 · Phòng 307. Cánh phải nối dài, ở cuối dãy có phòng 306.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/bda49b4aba8dbb2b7330b6410f094d58053ae9bc.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-307' AND name = 'Phòng thí nghiệm Điện, Từ và Quang' AND ((description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 3 · Phòng 307' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 3 · Phòng 308' THEN 'Khám Phá (B3) · Tầng 3 · Phòng 308. Cánh phải nối dài, cạnh cầu thang cuối dãy.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8de89da4afc7e4c490704caac25a60a91c9b4a56.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-308' AND name = 'Phòng thí nghiệm Cơ và Nhiệt' AND ((description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 3 · Phòng 308' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 4 · Phòng 407' THEN 'Khám Phá (B3) · Tầng 4 · Phòng 407. Cánh phải nối dài, ở cuối dãy có phòng 406.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/bab3132dde16ebfb4642714e3c15198703988d66.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-407' AND name = 'Phòng thực hành Vật lý kỹ thuật 1' AND ((description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 4 · Phòng 407' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 4 · Phòng 408' THEN 'Khám Phá (B3) · Tầng 4 · Phòng 408. Cánh phải nối dài, cạnh cầu thang cuối dãy.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/c61d312b5aa3b05dd93610e864ad4ce5b565ceed.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-408' AND name = 'Phòng thực hành Vật lý kỹ thuật 2' AND ((description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 4 · Phòng 408' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 3. Ô nhỏ ở phía trên phòng 302, kế cụm vệ sinh. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-NUOC-GV' AND name = 'Phòng nước giáo viên' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5 · Phòng 507. Cánh phải nối dài, cạnh phòng 506. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-507' AND name = 'Phòng học' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 5 · Phòng 508.A' THEN 'Khám Phá (B3) · Tầng 5 · Phòng 508.A. Cánh phải của tầng 5, giữa cầu thang cuối dãy và phòng 508.B.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/7b0891064b609afbf302d22bd23e31b6f9aae418.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-508A' AND name = 'Phòng thí nghiệm Hóa tính toán' AND ((description IS NULL OR description = '') OR description = 'Khám Phá (B3) · Tầng 5 · Phòng 508.A' OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5 · Phòng 508.B. Cánh phải, cạnh phòng 508.A. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-508B' AND name = 'Phòng thí nghiệm Điện hóa – Vật liệu' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Cân Bằng (C3) · Tầng 1 · Phòng 102. Cửa kính bên trái dưới biển khoa trong ảnh. Biển 102 không cho biết chức năng của phòng.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/2540bfe066a030141317536f0160c71f57190f82.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'C3-102' AND name = 'Cửa 102 tại mặt tiền Khoa Tâm lý – Giáo dục – Công tác xã hội' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Cân Bằng (C3) · Tầng 1 · Phòng 103. Trường công bố địa chỉ liên hệ tại phòng 103, tòa Cân Bằng. Ảnh kèm là mặt tiền của khoa, thấy cửa 102.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/2540bfe066a030141317536f0160c71f57190f82.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'C3-103' AND name = 'Khoa Tâm lý – Giáo dục – Công tác xã hội' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 1. Bên trái sảnh vào trên sơ đồ, phía dưới phòng 102.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/b96794ca86d172b79ff509ec163e455cc4ef83a9.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'C4-VP-KHOA' AND name = 'Văn phòng Khoa Giáo dục Nghệ thuật và Thể chất' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 1. Ngay bên phải sảnh vào, phía dưới cầu thang. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'C4-TRUONG-KHOA' AND name = 'Văn phòng Trưởng khoa Giáo dục Nghệ thuật và Thể chất' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 1 · Phòng 101. Bên phải hành lang, sát cầu thang. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'C4-101' AND name = 'Phòng học Mỹ thuật 1' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 1 · Phòng 102. Bên trái hành lang, phía trên Văn phòng khoa. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'C4-102' AND name = 'Phòng thực hành Âm nhạc' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 1. Cuối hành lang giữa phòng 102 và 101. Theo chiều đọc sơ đồ, WC nam bên trái và WC nữ bên phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'C4-WC' AND name = 'WC nam và WC nữ' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 2 · Phòng 201. Ô dưới cùng bên phải, sát cầu thang và phía đối diện phòng 202. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'C4-201' AND name = 'Phòng thực hành Âm nhạc 3' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 2 · Phòng 202. Phòng lớn ở bên trái hành lang, phía dưới 204. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'C4-202' AND name = 'Phòng thực hành Âm nhạc 2' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 2 · Phòng 203. Bên phải hành lang, sát phía trên cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'C4-203' AND name = 'Phòng thực hành Âm nhạc 4' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 2 · Phòng 204. Ô phía trên bên trái, liền kề 205 và phía trên 202. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'C4-204' AND name = 'Phòng thực hành Mỹ thuật 2' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sắc Màu (C4) · Tầng 2 · Phòng 205. Ở phía trên sơ đồ, ngay bên phải 204. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'C4-205' AND name = 'Phòng thực hành Âm nhạc 5' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Ký túc xá Thanh Xuân. Lối vào khu ký túc xá có biển Thanh Xuân trên cột hồng, bên trái chân cầu thang.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/b56d216a33ffdc555c3bced8f3830b895ca315a6.jpg' ELSE image_url END
WHERE code = 'TX-LOI-VAO' AND name = 'Tòa Thanh Xuân' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Ký túc xá Kết Nối. Biển Kết Nối trên cột hồng ở sảnh có cầu thang.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/f72017bc947ae4f60f0ef6d60799298b04f563b9.jpg' ELSE image_url END
WHERE code = 'KN-LOI-VAO' AND name = 'Tòa Kết Nối' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Ký túc xá Nghĩa Tình. Sảnh có biển Nghĩa Tình trên cột, cạnh cửa 109 và cầu thang.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/a7c10db1f57ec04c52b54e949402af5d00d4a9d4.jpg' ELSE image_url END
WHERE code = 'NT-LOI-VAO' AND name = 'Tòa Nghĩa Tình' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Ký túc xá Nghĩa Tình · Tầng 1 · Phòng 109. Ngay bên phải cột mang biển Nghĩa Tình khi nhìn từ ngoài vào.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/a7c10db1f57ec04c52b54e949402af5d00d4a9d4.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'NT-109' AND name = 'Phòng 109' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Nhà tập thể dục thể thao đa năng. Biển tên ở mép mái ngay trên sảnh vào của nhà tập.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8bb405b438e4d0c6a9817e85980384c05eb236c4.jpg' ELSE image_url END
WHERE code = 'TDTT-NHA-TAP' AND name = 'Nhà tập thể dục thể thao đa năng' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 1. Hai ô WC ở đầu trái dãy dưới của sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'KS-WC-T1' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 2. Hai ô WC ở đầu trái dãy dưới của sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'KS-WC-T2' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khai Sáng (A) · Tầng 3. Hai ô WC ở đầu trái dãy dưới của sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'KS-WC-T3' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 1. Hai đầu dãy đều có WC nam và WC nữ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B1-WC-T1' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 2. Hai đầu dãy đều có WC nam và WC nữ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B1-WC-T2' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khát Vọng (B1) · Tầng 3. Hai đầu dãy đều có WC nam và WC nữ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/8545745dc20b17a531faad6733782657e39a4856.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B1-WC-T3' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 1. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'B3-WC-T1' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 2. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B3-WC-T2' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 3. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B3-WC-T3' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 4. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'B3-WC-T4' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khám Phá (B3) · Tầng 5. Cụm WC nam, nữ ở phía trên phòng có số tận cùng 02 trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/3570b0da512db9a5925dbc277b71668d467bec43.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'B3-WC-T5' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 1. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 1' ELSE floor END
WHERE code = 'A5-WC-T1' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 2. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A5-WC-T2' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 3. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A5-WC-T3' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 4. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A5-WC-T4' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Khuê Văn (A5) · Tầng 5. Ký hiệu WC nằm ở khu vực hai cầu thang trên sơ đồ. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'A5-WC-T5' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 2. Ở cánh phải, gần cụm cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'A6-WC-T2' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 3. Ở cánh phải, gần cụm cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'A6-WC-T3' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 4. Ở cánh phải, gần cụm cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 4' ELSE floor END
WHERE code = 'A6-WC-T4' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Đoàn Kết (A6) · Tầng 5. Ở cánh phải, gần cụm cầu thang phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/826ac932d3dac839f03cbb75641a76047f85d78f.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 5' ELSE floor END
WHERE code = 'A6-WC-T5' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 2. WC nữ ở đầu trái, WC nam ở đầu phải. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 2' ELSE floor END
WHERE code = 'B2-WC-T2' AND name = 'Khu vệ sinh' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

UPDATE locations SET description = CASE WHEN (description IS NULL OR description = '') THEN 'Sáng Tạo (B2) · Tầng 3. Đầu trái sơ đồ, cạnh phòng 301. Ảnh kèm là sơ đồ tầng của tòa.' ELSE description END,
    image_url = CASE WHEN (image_url IS NULL OR image_url = '') THEN 'uploads/e2aac7e8a33682f19ebaf29fcbe594e6141bbab2.jpg' ELSE image_url END,
    floor = CASE WHEN (floor IS NULL OR floor = '') THEN 'Tầng 3' ELSE floor END
WHERE code = 'B2-WC-T3' AND name = 'WC nữ' AND ((description IS NULL OR description = '') OR (image_url IS NULL OR image_url = '') OR (floor IS NULL OR floor = ''));

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'A2-201' AND name = 'Phòng Đào tạo và Bảo đảm chất lượng' LIMIT 1),'Phòng Đào tạo và Bảo đảm chất lượng','uploads/fdf922832294aa3dc3785f1c0a15c24381d8b5d0.jpg','PĐT');

UPDATE departments SET image_url='uploads/fdf922832294aa3dc3785f1c0a15c24381d8b5d0.jpg' WHERE name='Phòng Đào tạo và Bảo đảm chất lượng' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'A2-201' AND name = 'Phòng Đào tạo và Bảo đảm chất lượng' LIMIT 1) WHERE name='Phòng Đào tạo và Bảo đảm chất lượng' AND (location_id IS NULL OR location_id=(SELECT id FROM locations WHERE code = 'KHU-A' AND name = 'Khu A' LIMIT 1)) AND (SELECT id FROM locations WHERE code = 'A2-201' AND name = 'Phòng Đào tạo và Bảo đảm chất lượng' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'A2-102' AND name = 'Phòng Công tác Sinh viên' LIMIT 1),'Phòng Công tác Sinh viên','uploads/c3632341d8522ee365e9d7a6ee45a0ef64549e44.jpg','CTSV');

UPDATE departments SET image_url='uploads/c3632341d8522ee365e9d7a6ee45a0ef64549e44.jpg' WHERE name='Phòng Công tác Sinh viên' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'A2-102' AND name = 'Phòng Công tác Sinh viên' LIMIT 1) WHERE name='Phòng Công tác Sinh viên' AND (location_id IS NULL OR location_id=(SELECT id FROM locations WHERE code = 'HANH-CHINH' AND name = 'Khu hành chính / Tòa nhà Khai Trí' LIMIT 1)) AND (SELECT id FROM locations WHERE code = 'A2-102' AND name = 'Phòng Công tác Sinh viên' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'KS-KHTC-T1' AND name = 'Phòng Kế hoạch – Tài chính' LIMIT 1),'Phòng Kế hoạch - Tài chính','uploads/1ad512e6872415bc8560f58b204c315881476732.jpg','KH-TC');

UPDATE departments SET image_url='uploads/1ad512e6872415bc8560f58b204c315881476732.jpg' WHERE name='Phòng Kế hoạch - Tài chính' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'KS-KHTC-T1' AND name = 'Phòng Kế hoạch – Tài chính' LIMIT 1) WHERE name='Phòng Kế hoạch - Tài chính' AND (location_id IS NULL OR location_id=(SELECT id FROM locations WHERE code = 'KHU-A' AND name = 'Khu A' LIMIT 1)) AND (SELECT id FROM locations WHERE code = 'KS-KHTC-T1' AND name = 'Phòng Kế hoạch – Tài chính' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'KS-TO-CHUC-HANH-CHINH' AND name = 'Phòng Tổ chức – Hành chính' LIMIT 1),'Phòng Tổ chức – Hành chính','uploads/211617d2e4dd1afdb69e4b019fc692ad25e65161.jpg','TC-HC');

UPDATE departments SET image_url='uploads/211617d2e4dd1afdb69e4b019fc692ad25e65161.jpg' WHERE name='Phòng Tổ chức – Hành chính' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'KS-TO-CHUC-HANH-CHINH' AND name = 'Phòng Tổ chức – Hành chính' LIMIT 1) WHERE name='Phòng Tổ chức – Hành chính' AND (location_id IS NULL) AND (SELECT id FROM locations WHERE code = 'KS-TO-CHUC-HANH-CHINH' AND name = 'Phòng Tổ chức – Hành chính' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'KS-TO-DANG-DOAN' AND name = 'Tổ Công tác Đảng – Đoàn thể' LIMIT 1),'Tổ Công tác Đảng – Đoàn thể','uploads/59e3519bc7cd3f9d7529490702cd856e5f8ade48.jpg',NULL);

UPDATE departments SET image_url='uploads/59e3519bc7cd3f9d7529490702cd856e5f8ade48.jpg' WHERE name='Tổ Công tác Đảng – Đoàn thể' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'KS-TO-DANG-DOAN' AND name = 'Tổ Công tác Đảng – Đoàn thể' LIMIT 1) WHERE name='Tổ Công tác Đảng – Đoàn thể' AND (location_id IS NULL) AND (SELECT id FROM locations WHERE code = 'KS-TO-DANG-DOAN' AND name = 'Tổ Công tác Đảng – Đoàn thể' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'A2-KH-HTQT-T1' AND name = 'Phòng Khoa học và Hợp tác quốc tế' LIMIT 1),'Phòng Khoa học và Hợp tác quốc tế','uploads/01eb9cc4771e80e32bb51d6271e4fcd155d9df27.jpg','KH-HTQT');

UPDATE departments SET image_url='uploads/01eb9cc4771e80e32bb51d6271e4fcd155d9df27.jpg' WHERE name='Phòng Khoa học và Hợp tác quốc tế' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'A2-KH-HTQT-T1' AND name = 'Phòng Khoa học và Hợp tác quốc tế' LIMIT 1) WHERE name='Phòng Khoa học và Hợp tác quốc tế' AND (location_id IS NULL) AND (SELECT id FROM locations WHERE code = 'A2-KH-HTQT-T1' AND name = 'Phòng Khoa học và Hợp tác quốc tế' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'C4-VP-KHOA' AND name = 'Văn phòng Khoa Giáo dục Nghệ thuật và Thể chất' LIMIT 1),'Khoa Giáo dục Nghệ thuật và Thể chất','uploads/b96794ca86d172b79ff509ec163e455cc4ef83a9.jpg','GDNT-TC');

UPDATE departments SET image_url='uploads/b96794ca86d172b79ff509ec163e455cc4ef83a9.jpg' WHERE name='Khoa Giáo dục Nghệ thuật và Thể chất' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'C4-VP-KHOA' AND name = 'Văn phòng Khoa Giáo dục Nghệ thuật và Thể chất' LIMIT 1) WHERE name='Khoa Giáo dục Nghệ thuật và Thể chất' AND (location_id IS NULL) AND (SELECT id FROM locations WHERE code = 'C4-VP-KHOA' AND name = 'Văn phòng Khoa Giáo dục Nghệ thuật và Thể chất' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'C3-103' AND name = 'Khoa Tâm lý – Giáo dục – Công tác xã hội' LIMIT 1),'Khoa Tâm lý – Giáo dục – Công tác xã hội','uploads/2540bfe066a030141317536f0160c71f57190f82.jpg','TL-GD-CTXH');

UPDATE departments SET image_url='uploads/2540bfe066a030141317536f0160c71f57190f82.jpg' WHERE name='Khoa Tâm lý – Giáo dục – Công tác xã hội' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'C3-103' AND name = 'Khoa Tâm lý – Giáo dục – Công tác xã hội' LIMIT 1) WHERE name='Khoa Tâm lý – Giáo dục – Công tác xã hội' AND (location_id IS NULL) AND (SELECT id FROM locations WHERE code = 'C3-103' AND name = 'Khoa Tâm lý – Giáo dục – Công tác xã hội' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'A6-DOAN-HOI' AND name = 'Văn phòng Đoàn Thanh niên – Hội Sinh viên' LIMIT 1),'Văn phòng Đoàn Thanh niên – Hội Sinh viên','uploads/e1c339162e5924cfcbed847829ca9f448f75d40a.jpg',NULL);

UPDATE departments SET image_url='uploads/e1c339162e5924cfcbed847829ca9f448f75d40a.jpg' WHERE name='Văn phòng Đoàn Thanh niên – Hội Sinh viên' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'A6-DOAN-HOI' AND name = 'Văn phòng Đoàn Thanh niên – Hội Sinh viên' LIMIT 1) WHERE name='Văn phòng Đoàn Thanh niên – Hội Sinh viên' AND (location_id IS NULL) AND (SELECT id FROM locations WHERE code = 'A6-DOAN-HOI' AND name = 'Văn phòng Đoàn Thanh niên – Hội Sinh viên' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO departments (location_id,name,image_url,short_name) VALUES ((SELECT id FROM locations WHERE code = 'A5-108' AND name = 'Văn phòng Công đoàn' LIMIT 1),'Văn phòng Công đoàn','uploads/bd6825019fceb52c515d03417192334fa7f031cd.jpg',NULL);

UPDATE departments SET image_url='uploads/bd6825019fceb52c515d03417192334fa7f031cd.jpg' WHERE name='Văn phòng Công đoàn' AND (image_url IS NULL OR image_url = '');

UPDATE departments SET location_id=(SELECT id FROM locations WHERE code = 'A5-108' AND name = 'Văn phòng Công đoàn' LIMIT 1) WHERE name='Văn phòng Công đoàn' AND (location_id IS NULL) AND (SELECT id FROM locations WHERE code = 'A5-108' AND name = 'Văn phòng Công đoàn' LIMIT 1) IS NOT NULL;

SELECT id FROM departments WHERE name = 'Phòng Đào tạo và Bảo đảm chất lượng' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/6f3d57119e2a63011714c4f2ce173502b0390e6e.jpg', 'Một cửa khác mang biển Phòng Đào tạo và Bảo đảm chất lượng ở hành lang tầng 2.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/6f3d57119e2a63011714c4f2ce173502b0390e6e.jpg'
WHERE d.name = 'Phòng Đào tạo và Bảo đảm chất lượng' AND i.id IS NULL;

SELECT id FROM departments WHERE name = 'Phòng Đào tạo và Bảo đảm chất lượng' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg', 'Sơ đồ A2, Phòng Đào tạo và Bảo đảm chất lượng ở tầng 2.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'
WHERE d.name = 'Phòng Đào tạo và Bảo đảm chất lượng' AND i.id IS NULL;

SELECT id FROM departments WHERE name = 'Phòng Công tác Sinh viên' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg', 'Sơ đồ A2, Phòng Công tác Sinh viên ở tầng 1.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'
WHERE d.name = 'Phòng Công tác Sinh viên' AND i.id IS NULL;

SELECT id FROM departments WHERE name = 'Phòng Khoa học và Hợp tác quốc tế' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg', 'Sơ đồ A2 ghi tên phòng ở tầng 1 và tầng 3.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/0e4e2c8c3281408645a3f3af67c3bb4f794797ef.jpg'
WHERE d.name = 'Phòng Khoa học và Hợp tác quốc tế' AND i.id IS NULL;

SELECT id FROM departments WHERE name = 'Phòng Tổ chức – Hành chính' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg', 'Sơ đồ tòa Khai Sáng, hai gian tại tầng 1.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'
WHERE d.name = 'Phòng Tổ chức – Hành chính' AND i.id IS NULL;

SELECT id FROM departments WHERE name = 'Tổ Công tác Đảng – Đoàn thể' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg', 'Sơ đồ tòa Khai Sáng, tầng 1.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/75e3e4eb151fc257ea82e04282012f35ab952c7b.jpg'
WHERE d.name = 'Tổ Công tác Đảng – Đoàn thể' AND i.id IS NULL;

SELECT id FROM departments WHERE name = 'Khoa Giáo dục Nghệ thuật và Thể chất' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg', 'Sơ đồ tòa Sắc Màu C4.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/78b6d2e1c06bc00cac7c715bc79c3c063716e9cf.jpg'
WHERE d.name = 'Khoa Giáo dục Nghệ thuật và Thể chất' AND i.id IS NULL;

SELECT id FROM departments WHERE name = 'Văn phòng Công đoàn' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg', 'Sơ đồ A5, phòng 108 ở tầng 1.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/e046886f205ed88444dd911974e69de3ad2c6270.jpg'
WHERE d.name = 'Văn phòng Công đoàn' AND i.id IS NULL;

INSERT IGNORE INTO dormitories (area_name,location_id,image_url) VALUES ('Thanh Xuân',(SELECT id FROM locations WHERE code = 'TX-LOI-VAO' AND name = 'Tòa Thanh Xuân' LIMIT 1),'uploads/b56d216a33ffdc555c3bced8f3830b895ca315a6.jpg');

UPDATE dormitories SET image_url='uploads/b56d216a33ffdc555c3bced8f3830b895ca315a6.jpg' WHERE area_name='Thanh Xuân' AND (image_url IS NULL OR image_url = '');

UPDATE dormitories SET location_id=(SELECT id FROM locations WHERE code = 'TX-LOI-VAO' AND name = 'Tòa Thanh Xuân' LIMIT 1) WHERE area_name='Thanh Xuân' AND (location_id IS NULL OR location_id=(SELECT id FROM locations WHERE code = 'KTX' AND name = 'Khu ký túc xá' LIMIT 1)) AND (SELECT id FROM locations WHERE code = 'TX-LOI-VAO' AND name = 'Tòa Thanh Xuân' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO dormitories (area_name,location_id,image_url) VALUES ('Kết Nối',(SELECT id FROM locations WHERE code = 'KN-LOI-VAO' AND name = 'Tòa Kết Nối' LIMIT 1),'uploads/f72017bc947ae4f60f0ef6d60799298b04f563b9.jpg');

UPDATE dormitories SET image_url='uploads/f72017bc947ae4f60f0ef6d60799298b04f563b9.jpg' WHERE area_name='Kết Nối' AND (image_url IS NULL OR image_url = '');

UPDATE dormitories SET location_id=(SELECT id FROM locations WHERE code = 'KN-LOI-VAO' AND name = 'Tòa Kết Nối' LIMIT 1) WHERE area_name='Kết Nối' AND (location_id IS NULL OR location_id=(SELECT id FROM locations WHERE code = 'KTX' AND name = 'Khu ký túc xá' LIMIT 1)) AND (SELECT id FROM locations WHERE code = 'KN-LOI-VAO' AND name = 'Tòa Kết Nối' LIMIT 1) IS NOT NULL;

INSERT IGNORE INTO dormitories (area_name,location_id,image_url) VALUES ('Nghĩa Tình',(SELECT id FROM locations WHERE code = 'NT-LOI-VAO' AND name = 'Tòa Nghĩa Tình' LIMIT 1),'uploads/a7c10db1f57ec04c52b54e949402af5d00d4a9d4.jpg');

UPDATE dormitories SET image_url='uploads/a7c10db1f57ec04c52b54e949402af5d00d4a9d4.jpg' WHERE area_name='Nghĩa Tình' AND (image_url IS NULL OR image_url = '');

UPDATE dormitories SET location_id=(SELECT id FROM locations WHERE code = 'NT-LOI-VAO' AND name = 'Tòa Nghĩa Tình' LIMIT 1) WHERE area_name='Nghĩa Tình' AND (location_id IS NULL OR location_id=(SELECT id FROM locations WHERE code = 'KTX' AND name = 'Khu ký túc xá' LIMIT 1)) AND (SELECT id FROM locations WHERE code = 'NT-LOI-VAO' AND name = 'Tòa Nghĩa Tình' LIMIT 1) IS NOT NULL;

-- Thêm ảnh sơ đồ sau khi phòng đã tồn tại; không tạo ảnh trùng khi nhập lại.
SELECT id FROM departments WHERE name = 'Phòng Kế hoạch - Tài chính' FOR UPDATE;
INSERT INTO department_images (department_id, image_url, caption)
SELECT d.id, 'uploads/a33e76a7236c169ec833f33dc6bb14c764d7216c.jpg', 'Sơ đồ tòa Khai Sáng có ghi Phòng Kế hoạch – Tài chính ở tầng 1 và tầng 3.'
FROM departments d
LEFT JOIN department_images i ON i.department_id = d.id AND i.image_url = 'uploads/a33e76a7236c169ec833f33dc6bb14c764d7216c.jpg'
WHERE d.name = 'Phòng Kế hoạch - Tài chính' AND i.id IS NULL;

-- Địa chỉ phòng Y tế theo thông báo của Trường; chưa gắn ảnh hay tọa độ.
INSERT IGNORE INTO locations (code,name,description) VALUES
('C3-104','Phòng Y tế','Phòng 104, tòa Cân Bằng theo thông báo của Trường. Chưa có ảnh cửa và chưa xác nhận tầng từ ảnh khảo sát.');
INSERT IGNORE INTO departments (location_id,name,short_name,contact_info) VALUES
((SELECT id FROM locations WHERE code='C3-104' AND name='Phòng Y tế' LIMIT 1),'Phòng Y tế','Y tế','Phòng 104, tòa Cân Bằng. https://ued.udn.vn/2025/09/25/thong-bao-kham-suc-khoe-bo-sung-cho-sinh-vien-dai-hoc-chinh-quy-khoa-tuyen-sinh-nam-2025/');

COMMIT;


-- Bảng dành cho quản trị viên kiểm tra và công bố tuyến.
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


-- Lộ trình nhập học 2026.
-- UEDMate: bổ sung checklist nhập học khóa tuyển sinh 2026.
-- Chọn cơ sở dữ liệu UEDMate đang sử dụng trong phpMyAdmin trước khi nhập.
-- Có thể chạy lại: chỉ thêm quy trình/bước chưa có; không xóa hay ghi đè dữ liệu hiện có.
-- Nguồn: https://ued.udn.vn/2026/08/17/huong-dan-nhap-hoc-khoa-tuyen-sinh-nam-2026/
SET NAMES utf8mb4;

INSERT IGNORE INTO `procedures` (`title`, `description`, `order_index`)
VALUES ('Nhập học khóa tuyển sinh 2026 (tham khảo)', 'Theo thông báo nhập học khóa 2026 của Trường; các mốc thời gian đã qua. Xem nút Hướng dẫn 2026 phía trên để mở nguồn và liên kết chính thức.', 1);

INSERT IGNORE INTO `procedure_steps`
  (`procedure_id`, `department_id`, `step_number`, `title`, `instructions`, `required_documents`, `note`)
SELECT `id`, NULL, 1, 'Xác nhận nhập học trực tuyến', 'Xác nhận nhập học trên hệ thống của Bộ GD&ĐT. Thời hạn trong thông báo khóa 2026 là trước 17 giờ ngày 21/08/2026.', '[]', 'Thời hạn 2026 đã qua; nếu chưa xác nhận, liên hệ Trường để hỏi hướng xử lý.'
FROM `procedures` WHERE `title` = 'Nhập học khóa tuyển sinh 2026 (tham khảo)';

INSERT IGNORE INTO `procedure_steps`
  (`procedure_id`, `department_id`, `step_number`, `title`, `instructions`, `required_documents`, `note`)
SELECT `id`, NULL, 2, 'Chuẩn bị hồ sơ nhập học khóa 2026', 'Chuẩn bị và kiểm tra giấy tờ theo thông báo của Trường. Đánh dấu các mục áp dụng với bản thân.', '["Giấy báo trúng tuyển: nhận tại Trường khi nhập học.", "Bằng tốt nghiệp THPT photo công chứng hoặc bản gốc giấy chứng nhận tốt nghiệp tạm thời tích hợp đối với người tốt nghiệp năm 2026.", "Học bạ THPT: bản gốc và một bản photo công chứng.", "Giấy khai sinh: bản sao hoặc bản gốc photo công chứng.", "02 bản photo công chứng CCCD.", "03 ảnh 3×4, ghi rõ họ tên sau ảnh.", "Bản gốc giấy chứng nhận đăng ký nghĩa vụ quân sự đối với nam sinh viên.", "Minh chứng đối tượng được cộng điểm ưu tiên tuyển sinh, nếu có."]', 'Dự phòng thêm 03 bản photo công chứng cho giấy tờ từ mục bằng tốt nghiệp đến CCCD. Một số mục chỉ áp dụng nếu thuộc đối tượng.'
FROM `procedures` WHERE `title` = 'Nhập học khóa tuyển sinh 2026 (tham khảo)';

INSERT IGNORE INTO `procedure_steps`
  (`procedure_id`, `department_id`, `step_number`, `title`, `instructions`, `required_documents`, `note`)
SELECT `id`, NULL, 3, 'Kê khai thông tin BHYT', 'Vào mục V.2 trong thông báo nhập học 2026 của Trường, mở liên kết biểu mẫu kê khai BHYT và thực hiện theo hướng dẫn trước khi nhập học.', '[]', 'Biểu mẫu có thể thay đổi hoặc hết thời gian tiếp nhận. Nếu được miễn BHYT, việc hoàn tiền theo kết quả kiểm tra minh chứng của Trường.'
FROM `procedures` WHERE `title` = 'Nhập học khóa tuyển sinh 2026 (tham khảo)';

INSERT IGNORE INTO `procedure_steps`
  (`procedure_id`, `department_id`, `step_number`, `title`, `instructions`, `required_documents`, `note`)
SELECT `id`, NULL, 4, 'Nộp học phí và các khoản nhập học qua QR', 'Mở cổng nộp lệ phí nhập học của Trường, nhập mã sinh viên hoặc số báo danh và mã bảo vệ, chọn ngân hàng và quét QR. Kiểm tra họ tên, số tiền trước khi thanh toán.', '[]', 'Năm 2026 Trường yêu cầu nộp trước ngày đến nộp hồ sơ một ngày. Xem đường dẫn và hướng dẫn trong trang Hướng dẫn 2026.'
FROM `procedures` WHERE `title` = 'Nhập học khóa tuyển sinh 2026 (tham khảo)';

INSERT IGNORE INTO `procedure_steps`
  (`procedure_id`, `department_id`, `step_number`, `title`, `instructions`, `required_documents`, `note`)
SELECT `id`, NULL, 5, 'Cập nhật thông tin sinh viên', 'Làm theo tài liệu hướng dẫn cập nhật thông tin sinh viên khóa tuyển sinh 2026 của Trường.', '[]', 'Xem đường dẫn chính thức trong trang Hướng dẫn 2026.'
FROM `procedures` WHERE `title` = 'Nhập học khóa tuyển sinh 2026 (tham khảo)';

INSERT IGNORE INTO `procedure_steps`
  (`procedure_id`, `department_id`, `step_number`, `title`, `instructions`, `required_documents`, `note`)
SELECT `id`, NULL, 6, 'Chuẩn bị mẫu thẻ sinh viên', 'Tải mẫu thỏa thuận mở tài khoản, kê khai và in mẫu theo hướng dẫn của Trường. Nộp tại bộ phận làm thẻ sinh viên tích hợp khi nhập học trực tiếp.', '["Mẫu thỏa thuận mở tài khoản cá nhân đã kê khai và in."]', 'Mẫu được đăng cùng hướng dẫn làm thẻ sinh viên tích hợp năm 2026.'
FROM `procedures` WHERE `title` = 'Nhập học khóa tuyển sinh 2026 (tham khảo)';

INSERT IGNORE INTO `procedure_steps`
  (`procedure_id`, `department_id`, `step_number`, `title`, `instructions`, `required_documents`, `note`)
SELECT `id`, NULL, 7, 'Hoàn tất thủ tục nhập học trực tiếp', 'Nhận bì hồ sơ và hoàn tất thủ tục theo hướng dẫn của Trường. Đợt nhập học 2026 diễn ra ngày 22–23/08/2026 tại tòa Đoàn Kết.', '["Hồ sơ nhập học năm 2026 đã chuẩn bị ở bước hồ sơ."]', 'Đợt chính thức 2026 đã qua; người đến muộn cần liên hệ Trường để xác nhận địa điểm, thời gian và thủ tục.'
FROM `procedures` WHERE `title` = 'Nhập học khóa tuyển sinh 2026 (tham khảo)';

INSERT IGNORE INTO `procedure_steps`
  (`procedure_id`, `department_id`, `step_number`, `title`, `instructions`, `required_documents`, `note`)
SELECT `id`, NULL, 8, 'Nhận thông tin tại khoa và theo dõi sinh hoạt công dân', 'Về khoa nhận thời khóa biểu, thông tin lớp sinh hoạt; theo dõi kế hoạch Tuần sinh hoạt công dân đầu khóa bắt buộc do Trường công bố.', '[]', 'Xem liên kết tài liệu sinh hoạt công dân tại trang Hướng dẫn 2026.'
FROM `procedures` WHERE `title` = 'Nhập học khóa tuyển sinh 2026 (tham khảo)';



-- Bổ sung lộ trình nhập học muộn; chạy lại không xóa hay thay đổi dữ liệu cũ.
-- Chọn đúng CSDL UEDMate trong phpMyAdmin trước khi nhập tệp này.
SET NAMES utf8mb4;
INSERT IGNORE INTO `procedures` (`title`,`description`,`order_index`) VALUES ('Hướng dẫn sinh viên nhập học muộn', 'Các bước nhập học muộn theo thông tin khảo sát; có thể kiểm tra từng địa điểm trên bản đồ.', 2);

INSERT IGNORE INTO `procedure_steps` (`procedure_id`,`department_id`,`step_number`,`title`,`instructions`,`required_documents`,`note`)
SELECT `id`,NULL,1,'Nộp học phí trước khi đến trường','Đăng nhập QLHT, kiểm tra thông tin và nộp học phí qua mã QR trước khi đến trường. Lưu lại thông tin giao dịch để đối chiếu khi cần.','[]','Nộp học phí trực tuyến trước; đến Phòng Tài chính để ký xác nhận.'
FROM `procedures` WHERE `title`='Hướng dẫn sinh viên nhập học muộn';

INSERT IGNORE INTO `procedure_steps` (`procedure_id`,`department_id`,`step_number`,`title`,`instructions`,`required_documents`,`note`)
SELECT `id`,NULL,2,'Nhận phiếu nhập học','Đến Phòng Công tác Sinh viên để nhận phiếu nhập học.','[]','Giữ phiếu nhập học để tiếp tục xin chữ ký ở các nơi.'
FROM `procedures` WHERE `title`='Hướng dẫn sinh viên nhập học muộn';

INSERT IGNORE INTO `procedure_steps` (`procedure_id`,`department_id`,`step_number`,`title`,`instructions`,`required_documents`,`note`)
SELECT `id`,NULL,3,'Xin chữ ký tại Phòng Tài chính','Mang phiếu nhập học đến Phòng Kế hoạch – Tài chính để ký xác nhận sau khi đã nộp học phí qua QR.','["Phiếu nhập học"]','Tòa Khai Sáng (A), tầng 1.'
FROM `procedures` WHERE `title`='Hướng dẫn sinh viên nhập học muộn';

INSERT IGNORE INTO `procedure_steps` (`procedure_id`,`department_id`,`step_number`,`title`,`instructions`,`required_documents`,`note`)
SELECT `id`,NULL,4,'Quay lại Phòng Công tác Sinh viên để ký','Mang phiếu nhập học quay lại Phòng Công tác Sinh viên để ký.','["Phiếu nhập học"]','Sau đó có thể làm các việc ở Đoàn – Hội, làm thẻ và hỗ trợ ký túc xá theo bất kỳ thứ tự nào.'
FROM `procedures` WHERE `title`='Hướng dẫn sinh viên nhập học muộn';

INSERT IGNORE INTO `procedure_steps` (`procedure_id`,`department_id`,`step_number`,`title`,`instructions`,`required_documents`,`note`)
SELECT `id`,NULL,5,'Nộp lệ phí Đoàn và ký giấy','Đến Đoàn – Hội ở tòa Đoàn Kết (A6), nộp lệ phí Đoàn và ký giấy.','["Sổ đoàn viên", "Phiếu nhập học"]','Nhớ mang sổ đoàn viên và giữ lại biên lai nộp lệ phí Đoàn.'
FROM `procedures` WHERE `title`='Hướng dẫn sinh viên nhập học muộn';

INSERT IGNORE INTO `procedure_steps` (`procedure_id`,`department_id`,`step_number`,`title`,`instructions`,`required_documents`,`note`)
SELECT `id`,NULL,6,'Làm thẻ sinh viên liên kết ngân hàng','Đến Phòng Công tác Sinh viên để làm thẻ sinh viên liên kết với ngân hàng.','["Phiếu nhập học"]','Thực hiện cùng nhóm việc linh hoạt, có thể làm trước hoặc sau bước Đoàn – Hội.'
FROM `procedures` WHERE `title`='Hướng dẫn sinh viên nhập học muộn';

INSERT IGNORE INTO `procedure_steps` (`procedure_id`,`department_id`,`step_number`,`title`,`instructions`,`required_documents`,`note`)
SELECT `id`,NULL,7,'Liên hệ hỗ trợ ký túc xá nếu ở nội trú','Nếu ở nội trú, liên hệ bộ phận hỗ trợ ký túc xá để hoàn tất thủ tục liên quan. Nếu không ở nội trú, bỏ qua mục này.','["Phiếu nhập học"]','Vị trí tòa và phòng của bộ phận hỗ trợ ký túc xá đang được cập nhật.'
FROM `procedures` WHERE `title`='Hướng dẫn sinh viên nhập học muộn';

INSERT IGNORE INTO `procedure_steps` (`procedure_id`,`department_id`,`step_number`,`title`,`instructions`,`required_documents`,`note`)
SELECT `id`,NULL,8,'Đến văn phòng khoa của mình để ký','Sau khi hoàn thành các việc liên quan ở trên, đến văn phòng khoa của mình để ký phiếu nhập học. Chọn đúng khoa để xem tòa và phòng đã khảo sát.','["Phiếu nhập học"]','Giữ lại phiếu nhập học và biên lai nộp lệ phí Đoàn sau khi hoàn tất.'
FROM `procedures` WHERE `title`='Hướng dẫn sinh viên nhập học muộn';

