<?php
require_once __DIR__ . '/../../includes/luot-thi.php';
if ($guiBieuMau) {
    $maLuot = batDauThi($ma, $maNguoiDung, docChu($_POST, 'ma_thi'));
    daLuu('lam-bai&id=' . $maLuot, 'Đã vào phòng thi.');
}

$lich = danhSach('SELECT session_candidates.id, session_id, exam_code, title, description, name, room,
        start_join_time, end_join_time, submissions.id AS ma_luot
    FROM session_candidates JOIN exam_sessions ON session_id = exam_sessions.id
    JOIN exams ON exam_id = exams.id LEFT JOIN submissions ON session_candidate_id = session_candidates.id
    WHERE candidate_id = ? AND published_at <= UTC_TIMESTAMP(3) ORDER BY start_join_time', [$maNguoiDung]);
require $thuMucGiaoDien . '/header.php';
if (!$lich) {
    echo '<p>Bạn chưa có lịch thi được công bố.</p>';
}
foreach ($lich as $ca) {
    $de = motDong('SELECT test_id FROM session_tests WHERE session_id = ? LIMIT 1', [$ca['session_id']]);
    $cacPhan = danhSach('SELECT skill_name, limit_time FROM test_skills
        JOIN skills ON skills.id = skill_id WHERE test_id = ? ORDER BY position', [$de['test_id']]);
    $thoiLuong = [];
    foreach ($cacPhan as $phan) {
        $giay = (int) $phan['limit_time'];
        $thoiLuong[] = $phan['skill_name'] . ' ' . ($giay % 60 === 0 ? intdiv($giay, 60) . ' phút' : $giay . ' giây');
    }

    $bayGio = gioMayChu();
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
            <h2><?php echo hienThi($ca['title']); ?></h2>
            <span class="exam-status <?php echo $trangThai; ?>"><?php echo $nhan; ?></span>
        </div>
        <?php if (trim($ca['description'] ?? '') !== '') { ?>
            <p class="exam-description"><?php echo hienThi($ca['description']); ?></p>
        <?php } ?>
        <dl class="exam-info">
            <dt>Mã dự thi</dt>
            <dd><code><?php echo hienThi($ca['exam_code']); ?></code></dd>
            <dt>Ca thi</dt>
            <dd><?php echo hienThi($ca['name']); ?></dd>
            <dt>Mở lúc</dt>
            <dd><?php echo gioVietNam($ca['start_join_time']); ?></dd>
            <dt>Ngừng nhận lượt mới</dt>
            <dd><?php echo gioVietNam($ca['end_join_time']); ?></dd>
            <dt>Phòng thi</dt>
            <dd><?php echo hienThi($ca['room']); ?></dd>
            <dt>Thời lượng</dt>
            <dd><?php echo hienThi(implode(' · ', $thoiLuong)); ?></dd>
        </dl>
        <?php if ($trangThai === 'doing') { ?>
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
