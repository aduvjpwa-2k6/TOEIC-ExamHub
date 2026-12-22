<?php
// Chốt bài đã hết giờ dù thí sinh mở thẳng danh sách kết quả.
$cacLuotHetGio = danhSach("SELECT s.id FROM submissions s
    JOIN session_candidates sc ON sc.id = s.session_candidate_id
    WHERE sc.candidate_id = ? AND s.status = 'in_progress' AND (
        s.deadline_at <= UTC_TIMESTAMP(3) OR EXISTS (
            SELECT 1 FROM submission_skills ss WHERE ss.submission_id = s.id
            AND ss.status = 'active' AND ss.deadline_at <= UTC_TIMESTAMP(3)
        )
    )", [$maNguoiDung]);
foreach ($cacLuotHetGio as $luot) {
    mysqli_begin_transaction($ketNoi);
    capNhatDongHo($luot['id']);
    mysqli_commit($ketNoi);
}

$cacBai = danhSach("SELECT s.id, s.status, s.submitted_at, e.title, c.name,
    (SELECT COUNT(*) FROM submission_skills WHERE submission_id = s.id) AS so_ky_nang,
    (SELECT COUNT(*) FROM grades WHERE submission_id = s.id
        AND status = 'final' AND published_at IS NOT NULL) AS so_diem_cong_bo
    FROM submissions s JOIN session_candidates sc ON sc.id = s.session_candidate_id
    JOIN exam_sessions c ON c.id = sc.session_id JOIN exams e ON e.id = c.exam_id
    WHERE sc.candidate_id = ? AND s.status IN ('submitted', 'expired')
    ORDER BY s.submitted_at DESC, s.id DESC", [$maNguoiDung]);
require $thuMucGiaoDien . '/header.php';
?>
<?php if (!$cacBai) { ?>
    <div class="result-empty">
        <h2>Bạn chưa có bài thi đã kết thúc</h2>
        <p>Kết quả sẽ xuất hiện ở đây sau khi bạn nộp bài hoặc hết giờ làm bài.</p>
        <a class="nut result-action" href="?trang=ky-thi-cua-toi">Xem các kỳ thi</a>
    </div>
<?php } else { ?>
    <ul class="result-list" aria-label="Các bài thi đã kết thúc">
        <?php foreach ($cacBai as $dongBai) {
            $daCongBo = (int) $dongBai['so_diem_cong_bo'];
            $soKyNang = (int) $dongBai['so_ky_nang'];
            $trangThaiDiem = $daCongBo === 0 ? 'Chờ công bố điểm' : (
                $daCongBo === $soKyNang ? 'Đã công bố đủ điểm' : "Đã công bố $daCongBo/$soKyNang kỹ năng"
            );
            ?>
            <li class="result-row">
                <div class="result-row-info">
                    <h2><?= hienThi($dongBai['title']) ?></h2>
                    <p><?= hienThi($dongBai['name']) ?></p>
                    <p class="result-meta">
                        <?= $dongBai['status'] === 'expired' ? 'Hết giờ' : 'Đã nộp' ?>
                        <?php if ($dongBai['submitted_at']) { ?> · <time datetime="<?= gioVietNam($dongBai['submitted_at'], 'c') ?>"><?= gioVietNam($dongBai['submitted_at'], 'H:i · d/m/Y') ?></time><?php } ?>
                    </p>
                </div>
                <span class="result-badge <?= $daCongBo > 0 && $daCongBo === $soKyNang ? 'is-published' : '' ?>"><?= hienThi($trangThaiDiem) ?></span>
                <a class="nut result-action" href="?trang=ket-qua&amp;id=<?= $dongBai['id'] ?>"
                    aria-label="Xem kết quả <?= hienThi($dongBai['title'] . ' · ' . $dongBai['name']) ?>">Xem kết quả</a>
            </li>
        <?php } ?>
    </ul>
<?php } ?>
