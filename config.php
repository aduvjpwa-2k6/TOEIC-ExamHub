<?php
// Cấu hình mặc định cho Laragon. Có thể ghi đè trong config.local.php.
$mayChu = '127.0.0.1';
$cong = 3306;
$tenDangNhap = 'root';
$matKhauCuaMySQL = '';
$tenCoSoDuLieu = 'toeic_examhub';

// Đặt bản ghi ngoài thư mục www để không ai tải trực tiếp qua đường dẫn.
$thuMucGhiAm = dirname(__DIR__, 2) . '/toeic-ghi-am';

if (is_file(__DIR__ . '/config.local.php')) {
    require __DIR__ . '/config.local.php';
}
date_default_timezone_set('Asia/Ho_Chi_Minh');
