<?php
require_once __DIR__ . '/../../includes/luot-thi.php';

// Mỗi ca chỉ xuất hiện một lần dù người quản lý cũng được giao chấm.
$phamVi = ' FROM exam_sessions c JOIN exams e ON e.id = c.exam_id
    LEFT JOIN exam_session_grader g ON g.exam_session_id = c.id AND g.grader_id = ?
    WHERE (e.created_by = ? OR g.grader_id IS NOT NULL)';
$thamSo = [$maNguoiDung, $maNguoiDung];
if ($trang === 'cham-bai') {
    $phamVi .= ' AND g.grader_id IS NOT NULL';
}
foreach (danhSach("SELECT c.id $phamVi AND EXISTS (
    SELECT 1 FROM session_candidates sc JOIN submissions s ON s.session_candidate_id = sc.id
    WHERE sc.session_id = c.id AND s.status = 'in_progress')", $thamSo) as $dong) {
    capNhatCa($dong['id']);
}
$luot = " FROM session_candidates sc
    LEFT JOIN submissions s ON s.session_candidate_id = sc.id AND s.status IN ('submitted','expired')
    LEFT JOIN (SELECT DISTINCT submission_id FROM grades WHERE status <> 'final') cho
        ON cho.submission_id = s.id";
