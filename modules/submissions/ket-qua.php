<?php
require_once __DIR__ . '/../../includes/luot-thi.php';
if (!$ma) {
    require __DIR__ . '/danh-sach-ket-qua.php';
    return;
}
require_once __DIR__ . '/../../includes/cham-diem.php';

$lich = motDong('SELECT session_id, exam_id, end_join_time, title, name FROM submissions
    JOIN session_candidates ON session_candidate_id = session_candidates.id
    JOIN exam_sessions ON session_id = exam_sessions.id JOIN exams ON exam_id = exams.id
    WHERE submissions.id = ? AND candidate_id = ?', [$ma, $maNguoiDung]);
kiemTra($lich, 'Bạn không được xem kết quả này.');
capNhatCa($lich['session_id']);
$bai = motDong('SELECT * FROM submissions WHERE id = ?', [$ma]);
if ($bai['status'] === 'in_progress') {
    chuyenTrang('dashboard.php?trang=lam-bai&id=' . $ma);
}
$dangThi = motDong("SELECT submissions.id FROM submissions JOIN session_candidates ON session_candidate_id = session_candidates.id
                    WHERE session_id = ? AND submissions.status = 'in_progress'", [$lich['session_id']]);
$moDapAn = gioMayChu() >= $lich['end_join_time'] && !$dangThi;
$cacKyNang = cacPhanCuaLuot($ma);
$diemTheoKyNang = array_column(danhSach('SELECT * FROM grades WHERE submission_id = ?', [$ma]), null, 'skill');
$diemNgheDoc = [];
foreach ($cacKyNang as $phan) {
    $diem = $diemTheoKyNang[$phan['ma_ky_nang']] ?? null;
    if (tracNghiem($phan['skill_code']) && $diem && $diem['status'] === 'final'
        && $diem['published_at'] && $diem['raw_score_scaled'] !== null) {
        $diemNgheDoc[$phan['skill_code']] = $diem['raw_score_scaled'];
    }
}
$dinhDangDiem = static fn ($so) => $so === null ? '—' : rtrim(rtrim(number_format((float) $so, 2, ',', '.'), '0'), ',');
$tieuDeTrang = $lich['title'];
require $thuMucGiaoDien . '/header.php';
?>
<div class="result-context">
    <p><?= hienThi($lich['name']) ?> · <?= $bai['status'] === 'expired' ? 'Hết giờ' : 'Đã nộp' ?>
        <?php if ($bai['submitted_at']) { ?> · <time datetime="<?= gioVietNam($bai['submitted_at'], 'c') ?>"><?= gioVietNam($bai['submitted_at'], 'H:i · d/m/Y') ?></time><?php } ?>
    </p>
    <div class="actions">
        <a href="?trang=ket-qua">← Kết quả bài thi của tôi</a>
        <a href="?trang=ky-thi-cua-toi&amp;ky=<?= $lich['exam_id'] ?>&amp;ca=<?= $lich['session_id'] ?>">Xem ca thi</a>
    </div>
</div>

<section class="result-section" aria-labelledby="diem-ky-nang">
    <h2 id="diem-ky-nang">Điểm theo kỹ năng</h2>
    <?php if (count($diemNgheDoc) === 2) { ?>
        <p class="result-notice">Listening + Reading · TOEIC mô phỏng
            <strong><?= $dinhDangDiem(array_sum($diemNgheDoc)) ?>/990</strong></p>
    <?php } ?>
    <?php if (!$cacKyNang) { ?><p>Chưa có điểm kỹ năng cho bài thi này.</p><?php } ?>
    <div class="result-score-grid">
    <?php foreach ($cacKyNang as $phan) {
        $diem = $diemTheoKyNang[$phan['ma_ky_nang']] ?? null;
        $daCongBo = $diem && $diem['status'] === 'final' && $diem['published_at'];
        ?>
        <div class="result-score">
            <h3><?= hienThi(tenKyNang($phan['skill_code'])) ?></h3>
            <?php if ($daCongBo) { ?>
                <?php if ($diem['raw_score_scaled'] !== null) { ?>
                    <p class="result-score-value"><?= $dinhDangDiem($diem['raw_score_scaled']) ?> <span>/ <?= $dinhDangDiem($diem['max_score_scaled']) ?></span></p>
                    <p class="result-meta">Điểm TOEIC mô phỏng</p>
                    <p class="result-scale">Điểm thô <?= $dinhDangDiem($diem['raw_score']) ?>/<?= $dinhDangDiem($diem['max_score']) ?></p>
                <?php } else { ?>
                    <p class="result-score-value"><?= $dinhDangDiem($diem['raw_score']) ?> <span>/ <?= $dinhDangDiem($diem['max_score']) ?></span></p>
                    <p class="result-meta">Điểm thô</p>
                <?php } ?>
            <?php } else { ?>
                <p><span class="result-badge"><?= ($diem['status'] ?? null) === 'final' ? 'Chờ công bố điểm' : 'Chờ chấm' ?></span></p>
            <?php } ?>
        </div>
    <?php } ?>
    </div>
</section>

<?php if ($cacKyNang) { ?>
<section class="result-section" aria-labelledby="xem-lai-bai">
    <h2 id="xem-lai-bai">Xem lại bài làm</h2>
    <?php if (!$moDapAn && array_filter($cacKyNang, static fn ($phan) => tracNghiem($phan['skill_code']))) { ?>
        <p class="result-notice">Đáp án Nghe và Đọc sẽ hiển thị sau khi ca ngừng nhận lượt mới và tất cả bài đã chốt.</p>
    <?php } ?>
    <?php foreach ($cacKyNang as $phan) {
        $diem = $diemTheoKyNang[$phan['ma_ky_nang']] ?? null;
        $daCongBo = $diem && $diem['status'] === 'final' && $diem['published_at'];
        $tuDong = tracNghiem($phan['skill_code']); ?>
        <details class="result-review">
            <summary><?= hienThi(tenKyNang($phan['skill_code'])) ?></summary>
            <div class="result-review-content">
                <?php if ($daCongBo && trim($diem['comment'] ?? '') !== '') { ?>
                    <div class="result-notice"><strong>Nhận xét chung</strong><p class="van-ban"><?= hienThi($diem['comment']) ?></p></div>
                <?php } ?>
                <?php
                $nhomTruoc = null;
                foreach (cauCuaPhan($ma, $phan['skill_id']) as $cau) {
                    if ($moDapAn && $nhomTruoc !== $cau['group_id']) {
                        echo '<div class="result-material">';
                        hienNguLieu($cau);
                        echo '</div>';
                        $nhomTruoc = $cau['group_id'];
                    }
                    ?>
                    <div class="result-question">
                        <h3>Câu <?= $cau['so_cau'] ?><?= $moDapAn && $cau['question_text'] ? ' · ' . hienThi($cau['question_text']) : '' ?></h3>
                        <?php if ($tuDong) { ?>
                            <p>Lựa chọn của bạn <strong><?= hienThi($cau['chosen_option'] ?: 'Bỏ trống') ?></strong></p>
                            <?php if ($moDapAn) {
                                $phuongAn = layPhuongAn($cau['question_id']); ?>
                                <ul class="result-options">
                                    <?php foreach ($phuongAn['lua_chon'] as $chu => $noiDung) { ?>
                                        <li><?= $chu ?>. <?= hienThi($noiDung) ?></li>
                                    <?php } ?>
                                </ul>
                                <p><strong>Đáp án đúng <?= $phuongAn['dap_an'] ?></strong> · <?= $phuongAn['dap_an'] === $cau['chosen_option'] ? 'Trả lời đúng' : 'Trả lời chưa đúng' ?></p>
                                <?php if ($cau['explanation']) { ?><p class="van-ban"><?= hienThi($cau['explanation']) ?></p><?php } ?>
                            <?php } ?>
                        <?php } else {
                            hienBaiLam($cau);
                            $phieu = $daCongBo ? phieuMoiNhat($cau['id']) : null;
                            if ($phieu) {
                                $chiTiet = danhSach('SELECT criteria.name, max_score, grade_details.score, grade_details.comment
                                    FROM grade_details JOIN criteria ON criterion_id = criteria.id WHERE item_grade_id = ?
                                    ORDER BY criteria.position', [$phieu['id']]); ?>
                                <p><strong><?= $dinhDangDiem($phieu['raw_score']) ?>/<?= $dinhDangDiem($phieu['muc_toi_da']) ?> điểm thô</strong>
                                    · <?= hienThi($phieu['full_name']) ?></p>
                                <?php if ($phieu['comment']) { ?><p class="van-ban"><?= hienThi($phieu['comment']) ?></p><?php } ?>
                                <?php if ($chiTiet) { ?>
                                    <ul class="result-options">
                                    <?php foreach ($chiTiet as $muc) { ?>
                                        <li><?= hienThi($muc['name']) ?> · <?= $dinhDangDiem($muc['score']) ?> / <?= $dinhDangDiem($muc['max_score']) ?><?= $muc['comment'] ? ' · ' . hienThi($muc['comment']) : '' ?></li>
                                    <?php } ?>
                                    </ul>
                                <?php }
                            }
                        } ?>
                    </div>
                <?php } ?>
            </div>
        </details>
    <?php } ?>
</section>
<?php } ?>
