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
