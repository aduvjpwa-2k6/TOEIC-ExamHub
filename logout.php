<?php
if (!session_start()) {
    exit('Không thể kiểm tra phiên. Vui lòng thử lại.');
}
if (isset($_SESSION['vai_tro'])) {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        header('Location: dashboard.php');
        exit;
    }
    if (!hash_equals($_SESSION['token'], (string) filter_input(INPUT_POST, 'token'))) {
        http_response_code(403);
        exit('Yêu cầu đăng xuất không hợp lệ. Hãy quay lại trang của bạn và thử lại.');
    }
}

if (!session_destroy()) {
    exit('Chưa đăng xuất thành công. Vui lòng thử lại.');
}
$_SESSION = [];
// Xóa cookie chứa mã phiên trên trình duyệt.
$cookie = session_get_cookie_params();
setcookie(session_name(), '', time() - 3600, $cookie['path'], $cookie['domain'], $cookie['secure'], $cookie['httponly']);
header('Location: login.php', true, 303);
exit;
