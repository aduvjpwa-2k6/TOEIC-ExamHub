<?php
require_once __DIR__ . '/../../includes/luot-thi.php';
$maKy = (int) docChu($_GET, 'ky');
$maCa = (int) docChu($_GET, 'ca');
if ($guiBieuMau) {
    if ($thaoTac === 'dang-ky') {
        require_once __DIR__ . '/../../includes/dang-ky-ca.php';
        $caDangKy = motDong('SELECT id, exam_id, published_at, end_join_time FROM exam_sessions
            WHERE id = ? AND exam_id = ? FOR UPDATE', [$maCa, $maKy]);
        $bayGio = gioMayChu();
        kiemTra($caDangKy && $caDangKy['published_at'] && $caDangKy['published_at'] <= $bayGio,
            'Ca thi chưa được công bố.');
        if (!motDong('SELECT id FROM session_candidates WHERE session_id = ? AND candidate_id = ?',
            [$maCa, $maNguoiDung])) {
            kiemTra($bayGio < $caDangKy['end_join_time'], 'Ca thi đã ngừng nhận đăng ký.');
            themThiSinhVaoCa($maCa, $maNguoiDung);
        }
        daLuu('ky-thi-cua-toi&ky=' . $maKy . '&ca=' . $maCa, 'Bạn đã đăng ký ca thi.');
    }
    $maLuot = batDauThi($ma, $maNguoiDung, docChu($_POST, 'ma_thi'));
    daLuu('lam-bai&id=' . $maLuot, 'Đã vào phòng thi.');
}

if (!$maKy) {
    $cacKy = danhSach('SELECT e.id, e.title, e.description, COUNT(c.id) so_ca,
        COUNT(sc.id) da_dang_ky FROM exams e
        LEFT JOIN exam_sessions c ON c.exam_id = e.id AND c.published_at <= UTC_TIMESTAMP(3)
        LEFT JOIN session_candidates sc ON sc.session_id = c.id AND sc.candidate_id = ?
        GROUP BY e.id, e.title, e.description ORDER BY e.id DESC', [$maNguoiDung]);
    require $thuMucGiaoDien . '/header.php';
    foreach ($cacKy as $ky) { ?>
        <article class="exam-card">
            <div class="exam-heading">
                <h2><?= hienThi($ky['title']) ?></h2>
                <span class="exam-status <?= $ky['so_ca'] ? '' : 'closed' ?>">
                    <?= $ky['so_ca'] ? $ky['so_ca'] . ' ca đã công bố' : 'Chưa công bố ca thi' ?>
                </span>
            </div>
            <?php if ($ky['description']) { ?><p class="exam-description"><?= hienThi($ky['description']) ?></p><?php } ?>
            <?php if ($ky['da_dang_ky']) { ?><p><?= $ky['da_dang_ky'] ?> ca đã đăng ký</p><?php } ?>
            <a class="nut" href="?trang=ky-thi-cua-toi&amp;ky=<?= $ky['id'] ?>"><?= $ky['so_ca'] ? 'Xem ca thi' : 'Xem kỳ thi' ?></a>
        </article>
    <?php }
    if (!$cacKy) { ?><p>Hệ thống chưa có kỳ thi nào.</p><?php }
    return;
}

$ky = motDong('SELECT id, title, description FROM exams WHERE id = ?', [$maKy]);
kiemTra($ky, 'Không tìm thấy kỳ thi.');
$lich = danhSach('SELECT sc.id, c.id session_id, sc.exam_code, c.name, c.room,
        c.start_join_time, c.end_join_time, s.id AS ma_luot
    FROM exam_sessions c
    LEFT JOIN session_candidates sc ON sc.session_id = c.id AND sc.candidate_id = ?
    LEFT JOIN submissions s ON s.session_candidate_id = sc.id
    WHERE c.exam_id = ? AND (? = 0 OR c.id = ?) AND c.published_at <= UTC_TIMESTAMP(3)
    ORDER BY c.start_join_time, c.id', [$maNguoiDung, $maKy, $maCa, $maCa]);
kiemTra(!$maCa || $lich, 'Không tìm thấy ca đã công bố trong kỳ thi này.');
$tieuDeTrang = $maCa ? $lich[0]['name'] : $ky['title'];
$bayGio = gioMayChu();
require $thuMucGiaoDien . '/header.php';
?>
<p><a href="?trang=ky-thi-cua-toi<?= $maCa ? '&amp;ky=' . $maKy : '' ?>">← <?= $maCa ? 'Các ca trong kỳ thi' : 'Danh sách các kỳ thi' ?></a></p>
<?php if (!$maCa && $ky['description']) { ?><p><?= hienThi($ky['description']) ?></p><?php } ?>
<?php if (!$lich) { ?><p>Kỳ thi này chưa có ca được công bố.</p><?php } ?>
<?php
foreach ($lich as $ca) {
    $de = motDong('SELECT test_id FROM session_tests WHERE session_id = ? LIMIT 1', [$ca['session_id']]);
    $cacPhan = $de ? danhSach('SELECT skill_code, limit_time FROM test_skills
        JOIN skills ON skills.id = skill_id WHERE test_id = ? ORDER BY position', [$de['test_id']]) : [];
    $thoiLuong = [];
    foreach ($cacPhan as $phan) {
        $giay = (int) $phan['limit_time'];
        $thoiLuong[] = tenKyNang($phan['skill_code']) . ' ' . ($giay % 60 === 0 ? intdiv($giay, 60) . ' phút' : $giay . ' giây');
    }

    if ($ca['ma_luot']) {
        mysqli_begin_transaction($ketNoi);
        $dangLam = capNhatDongHo($ca['ma_luot']);
        mysqli_commit($ketNoi);
        $trangThai = $dangLam ? 'doing' : 'finished';
    } elseif ($bayGio < $ca['start_join_time']) {
        $trangThai = 'upcoming';
    } elseif ($bayGio >= $ca['end_join_time']) {
        $trangThai = 'closed';
    } else {
        $trangThai = 'open';
    }
    $nhan = match ($trangThai) {
        'doing' => 'Đang làm bài',
        'finished' => 'Đã kết thúc bài thi',
        'upcoming' => 'Chưa đến giờ mở ca',
        'closed' => 'Ca đã ngừng nhận lượt mới',
        'open' => 'Đang mở phòng',
    };
    ?>
    <article class="exam-card">
        <div class="exam-heading">
            <?php if (!$maCa) { ?><h2><?= hienThi($ca['name']) ?></h2><?php } ?>
            <span class="exam-status <?php echo $trangThai; ?>"><?php echo $nhan; ?></span>
        </div>
        <dl class="exam-info">
            <dt>Đăng ký</dt>
            <dd><?= $ca['id'] ? 'Đã đăng ký' : ($trangThai === 'closed' ? 'Đã hết hạn đăng ký' : 'Chưa đăng ký') ?></dd>
            <?php if ($ca['id']) { ?>
            <dt>Mã dự thi</dt>
            <dd><code><?php echo hienThi($ca['exam_code']); ?></code></dd>
            <?php } ?>
            <dt>Mở lúc</dt>
            <dd><?php echo gioVietNam($ca['start_join_time']); ?></dd>
            <dt>Ngừng nhận lượt mới</dt>
            <dd><?php echo gioVietNam($ca['end_join_time']); ?></dd>
            <dt>Phòng thi</dt>
            <dd><?php echo hienThi($ca['room']); ?></dd>
            <dt>Thời lượng</dt>
            <dd><?php echo hienThi(implode(' · ', $thoiLuong)); ?></dd>
        </dl>
        <?php if (!$maCa) { ?>
            <a class="nut" href="?trang=ky-thi-cua-toi&amp;ky=<?= $maKy ?>&amp;ca=<?= $ca['session_id'] ?>">Chọn ca</a>
        <?php } elseif (!$ca['id'] && $trangThai !== 'closed') { ?>
            <form method="post">
                <?php maBaoVe(); ?>
                <button name="thao_tac" value="dang-ky">Đăng ký ca thi</button>
            </form>
        <?php } elseif ($trangThai === 'doing') { ?>
            <a class="nut" href="?trang=lam-bai&amp;id=<?php echo $ca['ma_luot']; ?>">Tiếp tục làm bài</a>
        <?php } elseif ($trangThai === 'finished') { ?>
            <a class="nut" href="?trang=ket-qua&amp;id=<?php echo $ca['ma_luot']; ?>">Xem kết quả</a>
        <?php } elseif ($trangThai === 'open') { ?>
            <form method="post" action="?trang=ky-thi-cua-toi&amp;id=<?php echo $ca['id']; ?>">
                <?php maBaoVe(); ?>
                <input type="hidden" name="ma_thi" value="<?php echo hienThi($ca['exam_code']); ?>">
                <p>Đồng hồ bắt đầu chạy ngay khi bạn vào phòng thi.</p>
                <button>Vào phòng thi</button>
            </form>
        <?php } ?>
    </article>
<?php } ?>
