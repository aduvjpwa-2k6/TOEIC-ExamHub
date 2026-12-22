<?php
$iconAdmin = !empty($laAdmin) ? [
    'quan-ly-tai-khoan' => 'M2 21v-2a5 5 0 0 1 5-5h4a5 5 0 0 1 5 5v2M9 3a4 4 0 1 0 0 8 4 4 0 1 0 0-8M17 3a4 4 0 0 1 0 8m1 3q4 1 4 7',
] : [];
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
        <?php if ($vaiTro === 'lecturer') {
            $nhomMenu = [
                'Tổ chức kỳ thi' => [
                    'tong-quan' => ['Tổng quan', 'M2 2h8v8H2zM14 2h8v8h-8zM2 14h8v8H2zM14 14h8v8h-8z'],
                    'quan-ly-ky-thi' => ['Kỳ thi', 'M3 5h18v16H3zM3 10h18M7 3v4m10-4v4M8 15h4'],
                    'ca-thi' => ['Ca thi', 'M12 2a10 10 0 1 0 0 20 10 10 0 1 0 0-20M12 6v6l4 2']
                ],
                'Nội dung thi' => [
                    'cau-hoi' => ['Ngân hàng câu hỏi', 'M3 3h18v14H9l-6 4zM10 8a2 2 0 1 1 3 2l-1 1v1m0 2v.1'],
                    'de-thi' => ['Ngân hàng đề thi', 'M5 2h10l4 4v16H5zM14 2v5h5M9 12h6m-6 4h6'],
                    'tieu-chi' => ['Tiêu chí chấm', 'M3 5h1m4 0h13M3 12h1m4 0h13M3 19h1m4 0h13']
                ],
                'Kết quả' => [
                    'bai-thi' => ['Bài thi', 'M8 4H4v18h16V4h-4M8 2h8v5H8zM8 12h8m-8 5h8'],
                    'cham-bai' => ['Chấm bài', 'M3 3h18v18H3zM7 12l4 4 6-8']
                ]
            ];
            foreach ($nhomMenu as $nhan => $cacMuc) { ?>
                <strong class="caption"><?= $nhan ?></strong>
                <?php foreach ($cacMuc as $muc => [$tenMuc, $icon]) { ?>
                    <a href="dashboard.php?trang=<?= $muc ?>" title="<?= $tenMuc ?>" aria-label="<?= $tenMuc ?>"
                        <?= ($trang === $muc || ($trang === 'theo-doi' && $muc === 'bai-thi')) ? 'aria-current="page"' : '' ?>>
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="<?= $icon ?>"/></svg>
                        <span class="caption"><?= $tenMuc ?></span>
                    </a>
                <?php }
            }
        } elseif (!$nguoiDung) { ?>
            <strong class="caption">Khám phá</strong>
            <a href="index.php" title="Trang chủ" <?php if ($trangChu) { echo 'aria-current="page"'; } ?>>
                <span aria-hidden="true" class="nav-icon">🏠</span>
                <span class="caption">Trang chủ</span>
            </a>
            <a href="index.php#cau-truc" title="Cấu trúc bài thi">
                <span aria-hidden="true" class="nav-icon">📋</span>
                <span class="caption">Cấu trúc bài thi</span>
            </a>
        <?php } else {
            $bieuTuong = [
                'quan-ly-tai-khoan' => '👥', 'quan-ly-ky-thi' => '📅', 'cau-hoi' => '📚',
                'tieu-chi' => '📊', 'de-thi' => '📝', 'ky-thi-cua-toi' => '📅'
            ];
            ?>
            <strong class="caption"><?php echo $tenVaiTro[$vaiTro]; ?></strong>
            <?php foreach ($trangTheoVaiTro[$vaiTro] as $muc) {
                if (isset($bieuTuong[$muc])) { ?>
                    <a href="dashboard.php?trang=<?php echo $muc; ?>" title="<?php echo $tenTrang[$muc]; ?>"
                       <?php if ($trang === $muc) { echo 'aria-current="page"'; } ?>>
                        <?php if (isset($iconAdmin[$muc])) { ?>
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="<?php echo $iconAdmin[$muc]; ?>"/></svg>
                        <?php } else { ?><span aria-hidden="true"><?php echo $bieuTuong[$muc]; ?></span><?php } ?>
                        <span class="caption"><?php echo $tenTrang[$muc]; ?></span>
                    </a>
                <?php }
            }
        } ?>
    </nav>
    <div class="account" id="account">
    <?php if ($nguoiDung): ?>
        <a class="profile-link" href="dashboard.php?trang=ho-so" title="Thông tin cá nhân"
           aria-label="<?php echo hienThi($nguoiDung['full_name']); ?> – Thông tin cá nhân"
           <?php if ($trang === 'ho-so') { echo 'aria-current="page"'; } ?>>
            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 21v-2a4 4 0 0 1 4-4h8a4 4 0 0 1 4 4v2M12 3a4 4 0 1 0 0 8 4 4 0 1 0 0-8"/></svg>
            <span class="caption">
                <strong><?php echo hienThi($nguoiDung['full_name']); ?></strong>
                <small><?php echo $tenVaiTro[$vaiTro]; ?></small>
            </span>
        </a>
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
