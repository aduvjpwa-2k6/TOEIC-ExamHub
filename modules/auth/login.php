<?php
if (!isset($guiBieuMau)) {
    header('Location: ../../login.php');
    exit;
}
if ($nguoiDung) {
    chuyenTrang('dashboard.php');
}
$ten = docChu($_POST, 'ten');
$loi = '';
if ($guiBieuMau) {
    require_once __DIR__ . '/../../includes/database.php';
    try {
        $taiKhoan = motDong('SELECT * FROM users WHERE username = ?', [$ten]);
    } catch (mysqli_sql_exception $loiTruyVan) {
        http_response_code(503);
        exit('Chưa đọc được bảng users. Hãy kiểm tra tên cơ sở dữ liệu và hướng dẫn nhập CSDL trong README.md.');
    }
    if ($ten === '' || !isset($_POST['mat_khau']) || !is_string($_POST['mat_khau']) || $_POST['mat_khau'] === '') {
        $loi = 'Hãy nhập đủ tên đăng nhập và mật khẩu.';
    } elseif (!$taiKhoan || !password_verify($_POST['mat_khau'], $taiKhoan['password_hash'])) {
        $loi = 'Tên đăng nhập hoặc mật khẩu không đúng.';
    } elseif (!$taiKhoan['is_active'] || !isset($trangTheoVaiTro[$taiKhoan['role']])) {
        $loi = 'Tài khoản bị khóa hoặc vai trò không hợp lệ.';
    } else {
        $cacTrang = $trangTheoVaiTro[$taiKhoan['role']];
        $cacTrang[] = 'ho-so';
        $dich = $cacTrang[0];
        if (isset($_SESSION['trang_yeu_cau']) && in_array($_SESSION['trang_yeu_cau'], $cacTrang, true)) {
            $thamSo = ['trang' => $_SESSION['trang_yeu_cau']] + ($_SESSION['tham_so_trang_yeu_cau'] ?? []);
            $dich = http_build_query($thamSo, '', '&', PHP_QUERY_RFC3986);
        } else {
            $dich = http_build_query(['trang' => $dich]);
        }
        session_regenerate_id(true);
        $_SESSION = [];
        $_SESSION['ma_nguoi_dung'] = $taiKhoan['id'];
        $_SESSION['token'] = bin2hex(random_bytes(32));
        chuyenTrang('dashboard.php?' . $dich);
    }
}
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Đăng nhập | TOEIC ExamHub</title>
    <link rel="stylesheet" href="templates/assets/css/style.css">
</head>
<body class="login-page">
<div class="login-scenery" aria-hidden="true">
    <span class="floating-book">📚</span><span class="floating-cap">🎓</span>
    <span class="floating-notes">🎵</span><span class="floating-pencil">✏️</span>
</div>
<header>
    <a class="brand" href="index.php">
        <span class="logo">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 15v-3a9 9 0 0 1 18 0v3"/><rect x="3" y="13" width="5" height="8" rx="2"/><rect x="16" y="13" width="5" height="8" rx="2"/></svg>
        </span>
        TOEIC ExamHub
    </a>
    <details class="login-help">
        <summary>ⓘ Trợ giúp</summary>
        <p>Dùng tên đăng nhập và mật khẩu được cấp. Nếu quên mật khẩu, hãy liên hệ quản trị viên của bạn.</p>
    </details>
</header>
<main class="login-layout">
    <section class="login-intro" aria-label="TOEIC 4 kỹ năng">
        <div>
            <h2>Thi TOEIC<br>4 kỹ năng</h2>
            <a href="index.php#cau-truc">Khám phá cấu trúc đề →</a>
        </div>
    </section>
    <section class="panel">
    <h1>Chào mừng bạn trở lại! <span aria-hidden="true">👋</span></h1>
    <p class="login-subtitle">Đăng nhập vào tài khoản ExamHub của bạn.</p>
    <?php if ($loi !== ''): ?><p class="error" role="alert"><?php echo $loi; ?></p><?php endif; ?>
    <form method="post" action="login.php">
        <?php maBaoVe(); ?>
        <label for="ten">Tên đăng nhập</label>
        <input id="ten" name="ten" placeholder="Nhập tên đăng nhập" autocomplete="username" value="<?php echo htmlspecialchars($ten); ?>" required>
        <label for="mat_khau">Mật khẩu</label>
        <div class="password-field">
            <input id="mat_khau" type="password" name="mat_khau" placeholder="Nhập mật khẩu" autocomplete="current-password" required>
            <button type="button" id="show-password" aria-controls="mat_khau" aria-label="Hiện mật khẩu" hidden>Hiện</button>
        </div>
        <label class="remember-name" hidden><input type="checkbox" id="remember-name"> Ghi nhớ tên đăng nhập</label>
        <button class="login-submit">Đăng nhập <span aria-hidden="true">→</span></button>
    </form>
    <p><a href="index.php">← Về trang giới thiệu</a></p>
</section>
</main>
<script src="templates/assets/js/login.js" defer></script>
</body>
</html>
