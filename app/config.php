<?php
declare(strict_types=1);
/* Cấu hình mặc định phù hợp với XAMPP mới cài trên máy cá nhân.
 * Nếu MySQL của bạn có mật khẩu/port khác, tạo app/config.local.php theo mẫu.
 * Không đưa mật khẩu CSDL vào JavaScript, không commit config.local.php. */
$config = [
    'db_host' => '127.0.0.1',
    'db_port' => 3306,
    'db_name' => 'uedmate_mysql',
    'db_user' => 'root',
    'db_pass' => '',
];
$local = __DIR__ . '/config.local.php';
if (is_file($local)) {
    $overrides = require $local;
    if (is_array($overrides)) {
        $config = array_replace($config, $overrides);
    }
}
return $config;
