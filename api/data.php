<?php
declare(strict_types=1);
require __DIR__ . '/../app/bootstrap.php';
require __DIR__ . '/../app/schema.php';

/* API đọc công khai và ghi dữ liệu: tất cả quyền được kiểm tra ở máy chủ. */
try {
    $schemas = admin_schema();
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    if ($method === 'GET') {
        $table = $_GET['table'] ?? '';
        if (!is_string($table)) respond(null, 'Bảng không hợp lệ.', 400, 'invalid_table');
        if ($table === 'profiles') {
            $user = require_user();
            $stmt = db()->prepare('SELECT id, full_name, role, faculty, course_year FROM profiles WHERE id = ?');
            $stmt->execute([$user['id']]);
            respond($stmt->fetchAll());
        }
        if ($table === 'student_progress') {
            $user = require_user();
            $stmt = db()->prepare('SELECT id, student_id, step_id, status, checked_docs, completed_at, updated_at FROM student_progress WHERE student_id = ?');
            $stmt->execute([$user['id']]);
            $rows = $stmt->fetchAll();
            foreach ($rows as &$row) {
                $decoded = json_decode((string) $row['checked_docs']);
                $row['checked_docs'] = is_object($decoded) ? $decoded : (object) [];
            }
            unset($row);
            respond($rows);
        }
        if (!array_key_exists($table, $schemas)) respond(null, 'Bảng không hợp lệ.', 400, 'invalid_table');
        // $table chỉ có thể là một trong các tên cố định trong admin_schema().
        $rows = db()->query('SELECT * FROM `' . $table . '` ORDER BY `id`')->fetchAll();
        if ($table === 'procedure_steps') {
            foreach ($rows as &$row) {
                $docs = json_decode((string) $row['required_documents'], true);
                $row['required_documents'] = is_array($docs) ? $docs : [];
            }
            unset($row);
        }
        respond($rows);
    }
    if ($method !== 'POST') respond(null, 'Phương thức không được hỗ trợ.', 405, 'method_not_allowed');
    verify_csrf();
    $input = input_json();
    $action = $input['action'] ?? '';
    $table = $input['table'] ?? '';
    $payload = $input['payload'] ?? [];
    if (!is_string($table) || !is_string($action) || !is_array($payload)) respond(null, 'Dữ liệu không hợp lệ.', 400, 'invalid_input');

    if ($table === 'student_progress' && $action === 'upsert') {
        $user = require_user();
        $studentId = isset($payload['student_id']) ? positive_id($payload['student_id'], 'student_id') : $user['id'];
        if ($studentId !== $user['id']) respond(null, 'Không thể sửa tiến trình của người khác.', 403, 'forbidden');
        $stepId = positive_id($payload['step_id'] ?? null, 'step_id');
        $status = $payload['status'] ?? '';
        if (!is_string($status) || !in_array($status, ['not_started','in_progress','completed'], true)) respond(null, 'Trạng thái không hợp lệ.', 422, 'invalid_status');
        $checked = $payload['checked_docs'] ?? [];
        if (!is_array($checked) || count($checked) > 100) respond(null, 'Checklist không hợp lệ.', 422, 'invalid_checklist');
        foreach ($checked as $key => $value) {
            if (text_length((string) $key) > 255 || !is_bool($value)) respond(null, 'Checklist không hợp lệ.', 422, 'invalid_checklist');
        }
        $encoded = json_encode((object) $checked, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
        $sql = "INSERT INTO student_progress (student_id, step_id, status, checked_docs, completed_at, updated_at)
                VALUES (?, ?, ?, ?, IF(? = 'completed', NOW(), NULL), NOW())
                ON DUPLICATE KEY UPDATE
                  completed_at = CASE WHEN VALUES(status) = 'completed' AND status = 'completed' THEN COALESCE(completed_at, NOW()) WHEN VALUES(status) = 'completed' THEN NOW() ELSE NULL END,
                  status = VALUES(status), checked_docs = VALUES(checked_docs), updated_at = NOW()";
        $stmt = db()->prepare($sql);
        $stmt->execute([$user['id'], $stepId, $status, $encoded, $status]);
        respond(['saved' => true]);
    }

    if ($table === 'profiles' && $action === 'update') {
        $user = require_user();
        $fields = ['full_name'=>150, 'faculty'=>150, 'course_year'=>40];
        foreach ($payload as $key => $_value) if (!array_key_exists($key, $fields)) respond(null, 'Không được thay đổi trường này.', 403, 'forbidden');
        if (!$payload) respond(null, 'Không có dữ liệu để cập nhật.', 422, 'invalid_input');
        $parts = []; $values = [];
        foreach ($payload as $key => $value) {
            $parts[] = '`' . $key . '` = ?';
            $values[] = text_value($value, $key, $fields[$key], $key === 'full_name');
        }
        $values[] = $user['id'];
        $stmt = db()->prepare('UPDATE profiles SET ' . implode(', ', $parts) . ' WHERE id = ?');
        $stmt->execute($values);
        respond([['id' => $user['id']]]);
    }

    require_admin();
    if (!array_key_exists($table, $schemas)) respond(null, 'Bảng không hợp lệ.', 400, 'invalid_table');
    if (!in_array($action, ['insert','update','delete'], true)) respond(null, 'Thao tác không hợp lệ.', 400, 'invalid_action');
    $id = null;
    if ($action !== 'insert') $id = positive_id($input['id'] ?? null);
    if ($action === 'delete') {
        $stmt = db()->prepare('DELETE FROM `' . $table . '` WHERE id = ?');
        $stmt->execute([$id]);
        if ($stmt->rowCount() < 1) respond(null, 'Không tìm thấy bản ghi.', 404, 'not_found');
        respond([['id' => $id]]);
    }
    $record = validate_record($table, $payload);
    $keys = array_keys($record);
    if ($action === 'insert') {
        $columns = implode(', ', array_map(static function ($key) { return '`' . $key . '`'; }, $keys));
        $placeholders = implode(', ', array_fill(0, count($keys), '?'));
        $stmt = db()->prepare('INSERT INTO `' . $table . '` (' . $columns . ') VALUES (' . $placeholders . ')');
        $stmt->execute(array_values($record));
        $id = (int) db()->lastInsertId();
    } else {
        $parts = array_map(static function ($key) { return '`' . $key . '` = ?'; }, $keys);
        $stmt = db()->prepare('UPDATE `' . $table . '` SET ' . implode(', ', $parts) . ' WHERE id = ?');
        $values = array_values($record); $values[] = $id;
        $stmt->execute($values);
        $check = db()->prepare('SELECT id FROM `' . $table . '` WHERE id = ?');
        $check->execute([$id]);
        if (!$check->fetch()) respond(null, 'Không tìm thấy bản ghi.', 404, 'not_found');
    }
    respond([['id' => $id]]);
} catch (PDOException $error) {
    error_log('UEDMate data database error: ' . $error->getMessage());
    if ($error->getCode() === '23000') respond(null, 'Dữ liệu bị trùng hoặc liên kết đến bản ghi không hợp lệ.', 422, 'constraint_error');
    respond(null, 'Lỗi cơ sở dữ liệu. Kiểm tra cấu trúc bảng và thử lại.', 500, 'database_error');
} catch (Throwable $error) {
    error_log('UEDMate data error: ' . $error->getMessage());
    respond(null, 'Không thể xử lý dữ liệu. Vui lòng thử lại.', 500, 'server_error');
}
