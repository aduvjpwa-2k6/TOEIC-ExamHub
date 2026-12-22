<?php
require_once __DIR__ . '/../config.php';

mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
try {
    $ketNoi = mysqli_connect($mayChu, $tenDangNhap, $matKhauCuaMySQL, $tenCoSoDuLieu, $cong);
    mysqli_set_charset($ketNoi, 'utf8mb4');
    mysqli_query($ketNoi, "SET time_zone = '+00:00'");
    // Khi có hai người cùng thao tác, mỗi truy vấn đọc dữ liệu đã lưu mới nhất.
    mysqli_query($ketNoi, "SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED");
} catch (mysqli_sql_exception $loiKetNoi) {
    http_response_code(503);
    exit('Chưa kết nối được MySQL. Kiểm tra config.local.php và hướng dẫn nhập CSDL trong README.md.');
}
