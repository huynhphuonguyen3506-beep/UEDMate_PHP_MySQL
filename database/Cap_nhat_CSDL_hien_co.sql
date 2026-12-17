-- UEDMate: cập nhật CSDL ĐANG DÙNG. Chọn đúng CSDL UEDMate trong phpMyAdmin trước khi chạy.
-- Tệp chỉ tạo bảng thiếu và thêm quy trình/bước chưa có. Không xóa hoặc ghi đè bản ghi sẵn có.
SET NAMES utf8mb4;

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

