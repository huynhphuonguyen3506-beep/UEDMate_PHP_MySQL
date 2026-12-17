<?php
declare(strict_types=1);
require __DIR__ . '/../app/bootstrap.php';

/* Chỉ admin được tải ảnh. Tên file được tạo ngẫu nhiên từ phía máy chủ. */
try {
    if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') respond(null, 'Phương thức không được hỗ trợ.', 405, 'method_not_allowed');
    verify_csrf();
    require_admin();
    $file = $_FILES['image'] ?? null;
    if (!is_array($file) || !isset($file['error']) || is_array($file['error'])) respond(null, 'Vui lòng chọn ảnh.', 422, 'invalid_file');
    if ((int) $file['error'] !== UPLOAD_ERR_OK) {
        if (in_array((int) $file['error'], [UPLOAD_ERR_INI_SIZE, UPLOAD_ERR_FORM_SIZE], true)) respond(null, 'Ảnh quá lớn. Kiểm tra upload_max_filesize và post_max_size trong php.ini.', 422, 'file_too_large');
        respond(null, 'Không nhận được ảnh. Vui lòng chọn lại.', 422, 'upload_error');
    }
    $tmp = $file['tmp_name'] ?? '';
    $size = (int) ($file['size'] ?? 0);
    if (!is_string($tmp) || !is_uploaded_file($tmp) || $size <= 0 || $size > 5 * 1024 * 1024) respond(null, 'Ảnh phải có dung lượng lớn hơn 0 và tối đa 5 MB.', 422, 'invalid_file');
    $finfo = new finfo(FILEINFO_MIME_TYPE);
    $mime = $finfo->file($tmp);
    $types = ['image/jpeg'=>'jpg', 'image/png'=>'png', 'image/webp'=>'webp', 'image/gif'=>'gif'];
    $dimensions = @getimagesize($tmp);
    if (!is_string($mime) || !isset($types[$mime]) || !$dimensions || ($dimensions['mime'] ?? '') !== $mime) {
        respond(null, 'Chỉ chấp nhận ảnh JPG, PNG, WebP hoặc GIF hợp lệ.', 422, 'invalid_image');
    }
    $directory = realpath(__DIR__ . '/../uploads');
    if ($directory === false || !is_writable($directory)) respond(null, 'Thư mục uploads chưa có quyền ghi.', 500, 'upload_directory');
    $filename = bin2hex(random_bytes(20)) . '.' . $types[$mime];
    if (!move_uploaded_file($tmp, $directory . DIRECTORY_SEPARATOR . $filename)) respond(null, 'Không thể lưu ảnh. Kiểm tra quyền thư mục uploads.', 500, 'upload_error');
    $path = 'uploads/' . $filename;
    respond(['path' => $path, 'publicUrl' => $path]);
} catch (Throwable $error) {
    error_log('UEDMate upload error: ' . $error->getMessage());
    respond(null, 'Không thể tải ảnh lên. Vui lòng thử lại.', 500, 'server_error');
}
