<?php
session_start();
require __DIR__ . '/tai_khoan.php';
$trang = $_GET['trang'] ?? '';
if (!isset($_SESSION['vai_tro'])) {
    $_SESSION['trang_yeu_cau'] = $trang;
    header('Location: login.php');
    exit;
}
$vaiTro = $_SESSION['vai_tro'];
if (!isset($trangTheoVaiTro[$vaiTro])) {
    http_response_code(403);
    exit('Vai trò không có quyền truy cập.');
}
if ($trang !== $trangTheoVaiTro[$vaiTro]) {
    header('Location: dashboard.php?trang=' . $trangTheoVaiTro[$vaiTro]);
    exit;
}
$trangChu = false;
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Trang của tôi | TOEIC ExamHub</title>
    <link rel="stylesheet" href="style.css">
</head>
<body class="workspace">
<!-- Thanh điều hướng dùng chung -->
<?php require __DIR__ . '/menu.php'; ?>

<main class="content">
    <h1><?= $tenTrang[$vaiTro] ?></h1>
    <?php if ($vaiTro === 'admin'): ?>
        <p><?= count($taiKhoan) ?> tài khoản trong hệ thống</p>
        <div class="sheet"><table>
            <thead><tr><th>Tên đăng nhập</th><th>Vai trò</th><th>Trạng thái</th></tr></thead>
            <tbody><?php foreach ($taiKhoan as $ten => $thongTin): ?>
                <tr><td><?= htmlspecialchars($ten) ?></td><td><?= $tenVaiTro[$thongTin['vai_tro']] ?? 'Chưa xác định' ?></td>
                    <td><span class="status"><?= $thongTin['bi_khoa'] ? 'Đã khóa' : 'Hoạt động' ?></span></td></tr>
            <?php endforeach; ?></tbody>
        </table></div>
    <?php elseif ($vaiTro === 'giangvien'): ?>
        <div class="columns metrics">
            <article><strong>0</strong>Kỳ thi được giao</article>
            <article><strong>0</strong>Kỳ thi đang diễn ra</article>
        </div>
        <section><h2>Lịch phụ trách</h2>
            <div class="sheet"><table><thead><tr><th>Kỳ thi</th><th>Thời gian</th><th>Trạng thái</th></tr></thead>
            <tbody><tr><td colspan="3">Bạn chưa được phân công quản lý kỳ thi nào.</td></tr></tbody></table></div>
        </section>
    <?php else: ?>
        <article class="exam"><h2>Danh sách dự thi</h2>
            <p>Bạn chưa có kỳ thi nào trong danh sách dự thi.</p>
        </article>
    <?php endif; ?>
</main>
<script src="scripts/menu.js" defer></script>
</body>
</html>
