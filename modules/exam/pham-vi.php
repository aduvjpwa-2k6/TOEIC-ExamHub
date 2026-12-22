<?php
require_once __DIR__ . '/../../includes/luot-thi.php';

// Mỗi ca chỉ xuất hiện một lần dù người quản lý cũng được giao chấm.
$noiCa = ' FROM exam_sessions c JOIN exams e ON e.id = c.exam_id
    LEFT JOIN exam_session_grader g ON g.exam_session_id = c.id AND g.grader_id = ?';
$dieuKienCa = ' WHERE (e.created_by = ? OR g.grader_id IS NOT NULL)';
$thamSo = [$maNguoiDung, $maNguoiDung];
if ($trang === 'cham-bai') {
    $dieuKienCa .= ' AND g.grader_id IS NOT NULL';
    if ($maCaLoc > 0) {
        $dieuKienCa .= ' AND c.id = ?';
        $thamSo[] = $maCaLoc;
    }
    if ($maKyLoc > 0) {
        $dieuKienCa .= ' AND c.exam_id = ?';
        $thamSo[] = $maKyLoc;
    }
}
$phamVi = $noiCa . $dieuKienCa;
foreach (danhSach("SELECT c.id $phamVi AND EXISTS (
    SELECT 1 FROM session_candidates sc JOIN submissions s ON s.session_candidate_id = sc.id
    WHERE sc.session_id = c.id AND s.status = 'in_progress')", $thamSo) as $dong) {
    capNhatCa($dong['id']);
}
// Trạng thái của cả bài lấy theo phần còn cần xử lý trước.
$trangThaiBai = "CASE WHEN EXISTS (
        SELECT 1 FROM grades d WHERE d.submission_id = s.id AND d.status = 'pending'
    ) THEN 'cho-cham' WHEN EXISTS (
        SELECT 1 FROM grades d WHERE d.submission_id = s.id AND d.published_at IS NULL
    ) THEN 'cho-cong-bo' ELSE 'da-cong-bo' END";
$thongKeCa = "SELECT sc.session_id, COUNT(*) tong, COUNT(s.id) nop,
    SUM(CASE WHEN s.id IS NOT NULL AND ($trangThaiBai) = 'cho-cham' THEN 1 ELSE 0 END) cho_cham,
    SUM(CASE WHEN s.id IS NOT NULL AND ($trangThaiBai) = 'cho-cong-bo' THEN 1 ELSE 0 END) cho_cong_bo
    FROM session_candidates sc
    LEFT JOIN submissions s ON s.session_candidate_id = sc.id AND s.status IN ('submitted','expired')
    GROUP BY sc.session_id";
