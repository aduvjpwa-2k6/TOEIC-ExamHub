<?php
require_once __DIR__ . '/functions.php';
require_once __DIR__ . '/vai-tro.php';
require_once __DIR__ . '/../config.php';
// Hai CSDL có thể trùng ID tài khoản. Mỗi kết nối dùng cookie phiên riêng.
session_name('ExamHub' . substr(hash('sha256', $mayChu . ':' . $cong . '/' . $tenCoSoDuLieu), 0, 16));
if (!session_start()) {
    exit('Không mở được phiên. Kiểm tra session.save_path trong php.ini.');
}

function dangXuat()
{
    $_SESSION = [];
    $cookie = session_get_cookie_params();
    setcookie(session_name(), '', time() - 3600, $cookie['path'], $cookie['domain'], $cookie['secure'], $cookie['httponly']);
    session_destroy();
    chuyenTrang('login.php');
}

if (!isset($_SESSION['token'])) {
    $_SESSION['token'] = bin2hex(random_bytes(32));
}
$guiBieuMau = $_SERVER['REQUEST_METHOD'] === 'POST';
if ($guiBieuMau && !hash_equals($_SESSION['token'], docChu($_POST, 'token'))) {
    http_response_code(403);
    exit('Phiên đã thay đổi. Hãy tải lại trang trước khi gửi.');
}
$nguoiDung = null;
$vaiTro = '';
$trang = '';
if (isset($_SESSION['ma_nguoi_dung'])) {
    require_once __DIR__ . '/database.php';
    $maNguoiDung = $_SESSION['ma_nguoi_dung'];
    $nguoiDung = motDong('SELECT * FROM users WHERE id = ? AND is_active = 1', [$maNguoiDung]);
    if (!$nguoiDung || !isset($tenVaiTro[$nguoiDung['role']])) {
        dangXuat();
    }
    $vaiTro = $nguoiDung['role'];
}
