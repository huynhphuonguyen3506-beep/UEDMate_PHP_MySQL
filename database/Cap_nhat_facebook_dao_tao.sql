-- UEDMate: bổ sung Facebook cho Phòng Đào tạo và Bảo đảm chất lượng.
-- Chọn đúng CSDL UEDMate trong phpMyAdmin trước khi nhập.
-- Chỉ nối thêm link vào thông tin liên hệ, giữ lại toàn bộ dữ liệu cũ.
-- Có thể chạy lại: nếu đã có link, không thêm lần nữa.
SET NAMES utf8mb4;
UPDATE `departments`
SET `contact_info` = CASE
  WHEN `contact_info` IS NULL OR TRIM(`contact_info`) = ''
    THEN 'Facebook: https://www.facebook.com/ueddaotaovabaodamchatluong'
  ELSE CONCAT(`contact_info`, CHAR(10), 'Facebook: https://www.facebook.com/ueddaotaovabaodamchatluong')
END
WHERE `name` IN ('Phòng Đào tạo và Bảo đảm chất lượng', 'Phòng Đào tạo')
  AND LOCATE('facebook.com/ueddaotaovabaodamchatluong', LOWER(COALESCE(`contact_info`, ''))) = 0;

-- Xem kết quả tại phần phản hồi sau khi nhập SQL.
SELECT `name`, `contact_info` FROM `departments`
WHERE `name` IN ('Phòng Đào tạo và Bảo đảm chất lượng', 'Phòng Đào tạo');
