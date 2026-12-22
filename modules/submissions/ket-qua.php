<?php
require_once __DIR__ . '/../../includes/luot-thi.php';
require_once __DIR__ . '/../../includes/cham-diem.php';

$lich = motDong('SELECT session_id, end_join_time, title, name FROM submissions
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
require $thuMucGiaoDien . '/header.php';
?>
<a href="?trang=ky-thi-cua-toi">← Kỳ thi của tôi</a>
<h2><?php echo hienThi($lich['title']); ?> · <?php echo hienThi($lich['name']); ?></h2>
<p><?php if ($bai['status'] === 'expired') { echo 'Hết giờ'; } else { echo 'Đã nộp'; } ?> lúc <?php echo gioVietNam($bai['submitted_at']); ?></p>
<p>Điểm dưới đây là điểm thô theo từng kỹ năng.</p>
<?php if (!$moDapAn) { ?>
    <p>Đáp án Nghe và Đọc sẽ mở khi ca ngừng nhận lượt mới và tất cả bài đã chốt.</p>
<?php }
foreach (cacPhanCuaLuot($ma) as $phan) {
    $diem = motDong('SELECT * FROM grades WHERE submission_id = ? AND skill = ?', [$ma, $phan['ma_ky_nang']]);
    $daCongBo = $diem && $diem['status'] === 'final' && $diem['published_at'];
    $tuDong = tracNghiem($phan['skill_code']); ?>
    <article>
        <h2><?php echo $phan['skill_name']; ?> ·
            <?php if ($daCongBo) {
                echo $diem['raw_score'] . '/' . $diem['max_score'];
            } elseif ($diem && $diem['status'] === 'final') {
                echo 'Đã chấm, chờ công bố';
            } else {
                echo 'Chờ chấm';
            } ?>
        </h2>
        <?php if ($daCongBo) { ?>
            <p><?php echo hienThi($diem['comment']); ?></p>
            <?php if ($diem['raw_score_scaled'] !== null) { ?>
                <p>Điểm quy đổi mô phỏng <?php echo $diem['raw_score_scaled']; ?>/<?php echo $diem['max_score_scaled']; ?></p>
            <?php }
        } ?>
        <details><summary>Xem bài làm</summary>
        <?php $nhomTruoc = 0;
        foreach (cauCuaPhan($ma, $phan['skill_id']) as $cau) {
            if ($moDapAn && $nhomTruoc !== $cau['group_id']) {
                hienNguLieu($cau);
                $nhomTruoc = $cau['group_id'];
            } ?>
            <h3>Câu <?php echo $cau['display_position']; ?><?php if ($moDapAn) { echo '. ' . hienThi($cau['question_text']); } ?></h3>
            <?php if ($tuDong) { ?>
                <p>Lựa chọn của bạn
                    <?php if ($cau['chosen_option']) { echo hienThi($cau['chosen_option']); } else { echo 'Bỏ trống'; } ?>
                </p>
                <?php if ($moDapAn) {
                    $phuongAn = layPhuongAn($cau['question_id']);
                    foreach ($phuongAn['lua_chon'] as $chu => $noiDung) { ?>
                        <p><?php echo $chu; ?>. <?php echo hienThi($noiDung); ?></p>
                    <?php } ?>
                    <b>Đáp án đúng <?php echo $phuongAn['dap_an']; ?> ·
                        <?php if ($phuongAn['dap_an'] === $cau['chosen_option']) { echo 'Bạn trả lời đúng'; } else { echo 'Chưa đúng'; } ?>
                    </b>
                    <p><?php echo hienThi($cau['explanation']); ?></p>
                <?php }
            } else {
                hienBaiLam($cau);
                if ($daCongBo) {
                    $phieu = phieuMoiNhat($cau['id']);
                    $chiTiet = danhSach('SELECT criteria.name, max_score, grade_details.score, grade_details.comment
                        FROM grade_details JOIN criteria ON criterion_id = criteria.id WHERE item_grade_id = ? ORDER BY position', [$phieu['id']]); ?>
                    <p><?php echo hienThi($phieu['full_name']); ?> chấm <?php echo $phieu['raw_score']; ?> điểm · <?php echo hienThi($phieu['comment']); ?></p>
                    <?php foreach ($chiTiet as $muc) { ?>
                        <p><?php echo hienThi($muc['name']); ?> · <?php echo $muc['score']; ?>/<?php echo $muc['max_score']; ?> · <?php echo hienThi($muc['comment']); ?></p>
                    <?php }
                }
            }
        } ?>
        </details>
    </article>
<?php } ?>
