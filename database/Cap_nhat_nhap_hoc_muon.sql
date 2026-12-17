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

