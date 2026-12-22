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
    $cacPhan = danhSach('SELECT skill_name, limit_time, test_skills.id FROM test_skills
        JOIN skills ON skills.id = skill_id WHERE test_id = ? ORDER BY position', [$de['test_id']]);
    $bayGio = gioMayChu();
    ?>
    <article>
        <h2><?php echo hienThi($ca['title']); ?> · <?php echo hienThi($ca['name']); ?></h2>
        <p><?php echo hienThi($ca['description']); ?></p>
        <strong>Mã dự thi <?php echo hienThi($ca['exam_code']); ?></strong>
        <p>Phòng thi <?php echo hienThi($ca['room']); ?> · Giờ Việt Nam</p>
        <p>Mở lúc <?php echo gioVietNam($ca['start_join_time']); ?> · Ngừng nhận lượt mới lúc <?php echo gioVietNam($ca['end_join_time']); ?></p>
        <ul>
        <?php foreach ($cacPhan as $phan) {
            $cacMuc = danhSach('SELECT part_number, COUNT(*) AS so_cau FROM test_sections
                JOIN parts ON parts.id = part_id JOIN test_groups ON test_section_id = test_sections.id
                JOIN test_questions ON group_id = test_groups.id WHERE test_skill_id = ?
                GROUP BY test_sections.id, part_number ORDER BY test_sections.position', [$phan['id']]); ?>
            <li><b><?php echo $phan['skill_name']; ?> · <?php echo $phan['limit_time']; ?> giây</b>
                <?php foreach ($cacMuc as $muc) { ?>
                    · Phần <?php echo $muc['part_number']; ?> (<?php echo $muc['so_cau']; ?> câu)
                <?php } ?>
            </li>
        <?php } ?>
        </ul>
        <?php if ($ca['ma_luot']) {
            mysqli_begin_transaction($ketNoi);
            $dangLam = capNhatDongHo($ca['ma_luot']);
            mysqli_commit($ketNoi);
            if ($dangLam) { ?>
                <a class="nut" href="?trang=lam-bai&id=<?php echo $ca['ma_luot']; ?>">Tiếp tục làm bài</a>
            <?php } else { ?>
                <a class="nut" href="?trang=ket-qua&id=<?php echo $ca['ma_luot']; ?>">Xem kết quả</a>
            <?php }
        } elseif ($bayGio < $ca['start_join_time']) { ?>
            <p>Chưa đến giờ mở ca.</p>
        <?php } elseif ($bayGio >= $ca['end_join_time']) { ?>
            <p>Ca đã ngừng nhận lượt mới.</p>
        <?php } else { ?>
            <form method="post" action="?trang=ky-thi-cua-toi&id=<?php echo $ca['id']; ?>">
                <?php maBaoVe(); ?>
                <input type="hidden" name="ma_thi" value="<?php echo hienThi($ca['exam_code']); ?>">
                <p>Đồng hồ bắt đầu chạy ngay khi bạn vào phòng thi.</p>
                <button>Vào phòng thi</button>
            </form>
        <?php } ?>
    </article>
<?php } ?>
