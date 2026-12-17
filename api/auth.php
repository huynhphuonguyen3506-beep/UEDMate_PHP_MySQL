<?php
declare(strict_types=1);
require __DIR__ . '/../app/bootstrap.php';

/* Đăng ký và đăng nhập bằng PHP session; role luôn do CSDL quyết định. */
try {
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    $action = $_GET['action'] ?? '';
    if ($method === 'GET' && $action === 'csrf') {
        respond(['csrf_token' => csrf_token()]);
    }
    if ($method === 'GET' && $action === 'session') {
        $user = current_user();
        $public = $user ? ['id' => $user['id'], 'email' => $user['email']] : null;
        respond(['user' => $public, 'session' => $public ? ['user' => $public] : null]);
    }
    if ($method !== 'POST') respond(null, 'Phương thức không được hỗ trợ.', 405, 'method_not_allowed');
    verify_csrf();
    $input = input_json();
    $action = $input['action'] ?? '';

    if ($action === 'logout') {
        $_SESSION = [];
        if (ini_get('session.use_cookies')) {
            $params = session_get_cookie_params();
            setcookie(session_name(), '', [
                'expires' => time() - 42000, 'path' => $params['path'],
                'domain' => $params['domain'], 'secure' => $params['secure'],
                'httponly' => true, 'samesite' => 'Lax',
            ]);
        }
        session_destroy();
        respond(['signed_out' => true]);
    }

    if (!in_array($action, ['login', 'register'], true)) respond(null, 'Yêu cầu không hợp lệ.', 400, 'invalid_action');
    $email = text_value($input['email'] ?? null, 'email', 190, true);
    $email = strtolower((string) $email);
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) respond(null, 'Email không hợp lệ.', 422, 'invalid_email');
    $password = $input['password'] ?? null;
    if (!is_string($password) || strlen($password) < 8 || strlen($password) > 72) {
        respond(null, 'Mật khẩu phải dài từ 8 đến 72 byte.', 422, 'invalid_password');
    }
    $pdo = db();

    if ($action === 'register') {
        $name = text_value($input['full_name'] ?? null, 'họ và tên', 150, true);
        $faculty = text_value($input['faculty'] ?? null, 'khoa', 150);
        $courseYear = text_value($input['course_year'] ?? null, 'khóa', 40);
        $passwordHash = password_hash($password, PASSWORD_DEFAULT);
        if (!is_string($passwordHash)) throw new RuntimeException('Không tạo được mã băm mật khẩu.');
        try {
            $pdo->beginTransaction();
            $stmt = $pdo->prepare('INSERT INTO users (email, password_hash) VALUES (?, ?)');
            $stmt->execute([$email, $passwordHash]);
            $userId = (int) $pdo->lastInsertId();
            $stmt = $pdo->prepare("INSERT INTO profiles (id, full_name, role, faculty, course_year) VALUES (?, ?, 'student', ?, ?)");
            $stmt->execute([$userId, $name, $faculty, $courseYear]);
            $pdo->commit();
        } catch (PDOException $error) {
            if ($pdo->inTransaction()) $pdo->rollBack();
            if ($error->getCode() === '23000') respond(null, 'Email này đã được đăng ký.', 409, 'email_exists');
            throw $error;
        }
    } else {
        // Giới hạn 5 lần sai cho mỗi cặp email + địa chỉ kết nối trong 15 phút.
        $ip = $_SERVER['REMOTE_ADDR'] ?? 'unknown';
        $attemptKey = hash('sha256', $ip . '|' . $email);
        $pdo->exec('DELETE FROM login_attempts WHERE attempted_at < DATE_SUB(NOW(), INTERVAL 1 DAY)');
        $stmt = $pdo->prepare('SELECT COUNT(*) FROM login_attempts WHERE attempt_key = ? AND attempted_at >= DATE_SUB(NOW(), INTERVAL 15 MINUTE)');
        $stmt->execute([$attemptKey]);
        if ((int) $stmt->fetchColumn() >= 5) respond(null, 'Bạn đã thử sai nhiều lần. Vui lòng thử lại sau 15 phút.', 429, 'rate_limit');
        $stmt = $pdo->prepare('SELECT id, password_hash FROM users WHERE email = ? LIMIT 1');
        $stmt->execute([$email]);
        $record = $stmt->fetch();
        // Băm giả để giảm chênh lệch thời gian khi email không tồn tại.
        $dummy = '$2y$10$7EqJtq98hPqEX7fNZaFWoOHI7eQ.OhTnLHfNNhWcwRVPY8IGzGLhC';
        $valid = password_verify($password, $record['password_hash'] ?? $dummy);
        if (!$record || !$valid) {
            $stmt = $pdo->prepare('INSERT INTO login_attempts (attempt_key) VALUES (?)');
            $stmt->execute([$attemptKey]);
            respond(null, 'Email hoặc mật khẩu không đúng.', 401, 'invalid_credentials');
        }
        $userId = (int) $record['id'];
        if (password_needs_rehash($record['password_hash'], PASSWORD_DEFAULT)) {
            $newHash = password_hash($password, PASSWORD_DEFAULT);
            if (is_string($newHash)) {
                $stmt = $pdo->prepare('UPDATE users SET password_hash = ? WHERE id = ?');
                $stmt->execute([$newHash, $userId]);
            }
        }
        $stmt = $pdo->prepare('DELETE FROM login_attempts WHERE attempt_key = ?');
        $stmt->execute([$attemptKey]);
    }
    session_regenerate_id(true);
    $_SESSION['user_id'] = $userId;
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    $public = ['id' => $userId, 'email' => $email];
    respond(['user' => $public, 'session' => ['user' => $public]]);
} catch (Throwable $error) {
    error_log('UEDMate auth error: ' . $error->getMessage());
    respond(null, 'Không thể xử lý yêu cầu. Kiểm tra cấu hình và thử lại.', 500, 'server_error');
}
