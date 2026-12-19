<?php
$tenVaiTro = ['admin' => 'Quản trị viên', 'giangvien' => 'Giảng viên', 'thisinh' => 'Thí sinh'];
$tenTrang = ['admin' => 'Quản lý tài khoản', 'giangvien' => 'Quản lý kỳ thi', 'thisinh' => 'Kỳ thi của tôi'];
$vaiTroMenu = $_SESSION['vai_tro'] ?? '';
?>
<div class="rail">
    <div class="rail-header">
        <a class="brand" href="index.php" aria-label="TOEIC ExamHub">
            <span class="logo">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 15v-3a9 9 0 0 1 18 0v3"/><rect x="3" y="13" width="5" height="8" rx="2"/><rect x="16" y="13" width="5" height="8" rx="2"/></svg>
            </span>
            <span class="caption">TOEIC ExamHub</span>
        </a>
        <button type="button" id="menu-toggle" aria-controls="navigation account"
                aria-expanded="true" title="Thu gọn menu" aria-label="Thu gọn menu">
            <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="2" y="4" width="20" height="16" rx="1"/><path d="M9 4v16m9-12-4 4 4 4"/></svg>
        </button>
    </div>
    <nav id="navigation" aria-label="Điều hướng chính">
        <strong class="caption">Khám phá</strong>
        <a href="index.php" title="Trang chủ" <?= $trangChu ? 'aria-current="page"' : '' ?>>
            <span aria-hidden="true" class="nav-icon">🏠</span>
            <span class="caption">Trang chủ</span>
        </a>
        <a href="index.php#cau-truc" title="Cấu trúc bài thi">
            <span aria-hidden="true" class="nav-icon">📋</span>
            <span class="caption">Cấu trúc bài thi</span>
        </a>
        <?php if (isset($tenTrang[$vaiTroMenu])): ?>
            <strong class="caption"><?= $tenVaiTro[$vaiTroMenu] ?></strong>
            <a href="dashboard.php" title="<?= $tenTrang[$vaiTroMenu] ?>" <?= !$trangChu ? 'aria-current="page"' : '' ?>>
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zm11 0h7v7h-7z"/></svg>
                <span class="caption"><?= $tenTrang[$vaiTroMenu] ?></span>
            </a>
        <?php endif; ?>
    </nav>
    <div class="account" id="account">
    <?php if (isset($tenTrang[$vaiTroMenu])): ?>
        <div class="caption"><strong><?= htmlspecialchars($_SESSION['ten']) ?></strong><small><?= $tenVaiTro[$vaiTroMenu] ?></small></div>
        <form method="post" action="logout.php">
            <input type="hidden" name="token" value="<?= htmlspecialchars($_SESSION['token']) ?>">
            <button title="Đăng xuất">
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 3H3v18h6m-1-9h13m-5-5 5 5-5 5"/></svg>
                <span class="caption">Đăng xuất</span>
            </button>
        </form>
    <?php else: ?>
        <a href="login.php" title="Đăng nhập">
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M15 3h6v18h-6M2 12h13m-5-5 5 5-5 5"/></svg>
            <span class="caption">Đăng nhập</span>
        </a>
    <?php endif; ?>
    </div>
</div>
<script>
    const menuButton = document.getElementById('menu-toggle');
    menuButton.addEventListener('click', function () {
        const collapsed = document.body.classList.toggle('menu-collapsed');
        menuButton.title = collapsed ? 'Mở menu' : 'Thu gọn menu';
        menuButton.setAttribute('aria-label', menuButton.title);
        menuButton.setAttribute('aria-expanded', String(!collapsed));
    });
</script>
