<?php
if (!session_start()) {
    exit('Không thể mở phiên đăng nhập. Vui lòng thử lại.');
}
require __DIR__ . '/tai_khoan.php';
if (isset($_SESSION['vai_tro'])) {
    header('Location: dashboard.php');
    exit;
}

$ten = '';
$loi = '';
if (!empty($_POST)) {
    $ten = is_string($_POST['ten'] ?? null) ? trim($_POST['ten']) : '';
    $matKhau = is_string($_POST['mat_khau'] ?? null) ? $_POST['mat_khau'] : '';

    if ($ten === '') {
        $loi = 'Vui lòng nhập tên đăng nhập.';
    } elseif ($matKhau === '') {
        $loi = 'Vui lòng nhập mật khẩu.';
    } elseif (!isset($taiKhoan[$ten]) || !password_verify($matKhau, $taiKhoan[$ten]['mat_khau'])) {
        $loi = 'Tên đăng nhập hoặc mật khẩu chưa đúng.';
    } elseif ($taiKhoan[$ten]['bi_khoa']) {
        $loi = 'Tài khoản đã bị khóa.';
    } elseif (!isset($trangTheoVaiTro[$taiKhoan[$ten]['vai_tro']])) {
        $loi = 'Vai trò tài khoản không hợp lệ.';
    } elseif (!session_regenerate_id(true)) {
        $loi = 'Không thể tạo phiên đăng nhập. Vui lòng thử lại.';
    } else {
        $vaiTro = $taiKhoan[$ten]['vai_tro'];
        $trang = $trangTheoVaiTro[$vaiTro];
        // Chỉ quay lại trang đã yêu cầu khi vai trò được phép xem trang đó.
        if (($_SESSION['trang_yeu_cau'] ?? '') === $trang) {
            $trang = $_SESSION['trang_yeu_cau'];
        }
        $_SESSION = ['ten' => $ten, 'vai_tro' => $vaiTro, 'token' => bin2hex(random_bytes(32))];
        if (!session_write_close()) {
            exit('Không thể lưu phiên đăng nhập. Vui lòng thử lại.');
        }
        header('Location: dashboard.php?trang=' . $trang, true, 303);
        exit;
    }
}
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Đăng nhập | TOEIC ExamHub</title>
    <link rel="stylesheet" href="style.css">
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
    <?php if ($loi !== ''): ?><p class="error" role="alert"><?= $loi ?></p><?php endif; ?>
    <form method="post" action="login.php">
        <label for="ten">Tên đăng nhập</label>
        <input id="ten" name="ten" placeholder="Nhập tên đăng nhập" autocomplete="username" value="<?= htmlspecialchars($ten) ?>" required>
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
<script src="scripts/login.js" defer></script>
</body>
</html>
