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
        <a href="index.php" title="Trang chủ" <?php if ($trangChu) { echo 'aria-current="page"'; } ?>>
            <span aria-hidden="true" class="nav-icon">🏠</span>
            <span class="caption">Trang chủ</span>
        </a>
        <a href="index.php#cau-truc" title="Cấu trúc bài thi">
            <span aria-hidden="true" class="nav-icon">📋</span>
            <span class="caption">Cấu trúc bài thi</span>
        </a>
        <?php if ($nguoiDung) {
            $bieuTuong = [
                'quan-ly-tai-khoan' => '👥', 'quan-ly-ky-thi' => '📅', 'cau-hoi' => '📚',
                'tieu-chi' => '📊', 'de-thi' => '📝', 'ky-thi-cua-toi' => '📅', 'ho-so' => '👤'
            ];
            $danhMuc = $trangTheoVaiTro[$vaiTro];
            $danhMuc[] = 'ho-so';
            ?>
            <strong class="caption"><?php echo $tenVaiTro[$vaiTro]; ?></strong>
            <?php foreach ($danhMuc as $muc) {
                if (isset($bieuTuong[$muc])) { ?>
                    <a href="dashboard.php?trang=<?php echo $muc; ?>" title="<?php echo $tenTrang[$muc]; ?>"
                       <?php if ($trang === $muc) { echo 'aria-current="page"'; } ?>>
                        <span aria-hidden="true"><?php echo $bieuTuong[$muc]; ?></span>
                        <span class="caption"><?php echo $tenTrang[$muc]; ?></span>
                    </a>
                <?php }
            }
        } ?>
    </nav>
    <div class="account" id="account">
    <?php if ($nguoiDung): ?>
        <div class="caption"><strong><?php echo hienThi($nguoiDung['full_name']); ?></strong><small><?php echo $tenVaiTro[$vaiTro]; ?></small></div>
        <form method="post" action="logout.php">
            <input type="hidden" name="token" value="<?php echo htmlspecialchars($_SESSION['token']); ?>">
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
