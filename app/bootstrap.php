<?php
declare(strict_types=1);
/* Thiết lập phiên, kết nối MySQL và các hàm bảo vệ chung. */
ini_set('display_errors', '0');
ini_set('session.use_strict_mode', '1');
ini_set('session.use_only_cookies', '1');
if (session_status() !== PHP_SESSION_ACTIVE) {
    $secure = isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off';
    session_name('UEDMATESESSID');
    session_set_cookie_params([
        'lifetime' => 0,
        'path' => '/',
        'secure' => $secure,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();
}
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, private');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: SAMEORIGIN');

function respond($data = null, ?string $message = null, int $status = 200, string $code = ''): void
{
    http_response_code($status);
    echo json_encode(['data' => $data, 'error' => $message === null ? null : ['message' => $message, 'code' => $code]], JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

function db(): PDO
{
    static $connection = null;
    if ($connection instanceof PDO) {
        return $connection;
    }
    $config = require __DIR__ . '/config.php';
    $dsn = 'mysql:host=' . $config['db_host'] . ';port=' . (int) $config['db_port'] . ';dbname=' . $config['db_name'] . ';charset=utf8mb4';
    try {
        $connection = new PDO($dsn, $config['db_user'], $config['db_pass'], [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]);
        return $connection;
    } catch (Throwable $error) {
        error_log('UEDMate database connection failed: ' . $error->getMessage());
        respond(null, 'Không kết nối được MySQL. Kiểm tra MySQL trong XAMPP, tên CSDL và app/config.local.php.', 503, 'database_unavailable');
    }
}

function input_json(): array
{
    $raw = file_get_contents('php://input');
    if ($raw === false || strlen($raw) > 1048576) {
        respond(null, 'Dữ liệu gửi lên không hợp lệ hoặc quá lớn.', 400, 'invalid_input');
    }
    $data = json_decode($raw, true);
    if (!is_array($data) || json_last_error() !== JSON_ERROR_NONE) {
        respond(null, 'Dữ liệu gửi lên không đúng định dạng JSON.', 400, 'invalid_json');
    }
    return $data;
}

function csrf_token(): string
{
    if (empty($_SESSION['csrf_token']) || !is_string($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf_token'];
}

function verify_csrf(): void
{
    $provided = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '';
    $stored = $_SESSION['csrf_token'] ?? '';
    if (!is_string($provided) || !is_string($stored) || $stored === '' || !hash_equals($stored, $provided)) {
        respond(null, 'Phiên làm việc đã thay đổi. Vui lòng tải lại trang rồi thử lại.', 403, 'invalid_csrf');
    }
}

function current_user(): ?array
{
    if (empty($_SESSION['user_id']) || !is_numeric($_SESSION['user_id'])) {
        return null;
    }
    $stmt = db()->prepare('SELECT u.id, u.email, p.full_name, p.role, p.faculty, p.course_year FROM users u JOIN profiles p ON p.id = u.id WHERE u.id = ? LIMIT 1');
    $stmt->execute([(int) $_SESSION['user_id']]);
    $row = $stmt->fetch();
    if (!$row) {
        unset($_SESSION['user_id']);
        return null;
    }
    $row['id'] = (int) $row['id'];
    return $row;
}

function require_user(): array
{
    $user = current_user();
    if (!$user) {
        respond(null, 'Vui lòng đăng nhập để tiếp tục.', 401, 'not_authenticated');
    }
    return $user;
}

function require_admin(): array
{
    $user = require_user();
    if ($user['role'] !== 'admin') {
        respond(null, 'Bạn không có quyền quản trị.', 403, 'forbidden');
    }
    return $user;
}

function text_length(string $value): int
{
    if (function_exists('mb_strlen')) {
        return mb_strlen($value, 'UTF-8');
    }
    return preg_match_all('/./us', $value, $matches) ?: 0;
}

function text_value($value, string $label, int $max, bool $required = false): ?string
{
    if ($value === null || $value === '') {
        if ($required) respond(null, 'Vui lòng nhập ' . $label . '.', 422, 'invalid_input');
        return null;
    }
    if (!is_string($value)) respond(null, $label . ' không hợp lệ.', 422, 'invalid_input');
    $text = trim($value);
    if ($required && $text === '') respond(null, 'Vui lòng nhập ' . $label . '.', 422, 'invalid_input');
    if ($text === '') return null;
    if (text_length($text) > $max) respond(null, $label . ' quá dài (tối đa ' . $max . ' ký tự).', 422, 'invalid_input');
    return $text;
}
