<?php
require __DIR__ . '/includes/session.php';
if (!$nguoiDung) {
    http_response_code(403);
    exit;
}
$maCau = (int) docChu($_GET, 'id');
$banGhi = motDong("SELECT audio_asset_id, session_id, candidate_id FROM answers
    JOIN submission_items ON submission_item_id = submission_items.id
    JOIN submissions ON submissions.id = submission_id
    JOIN session_candidates ON session_candidates.id = session_candidate_id
    WHERE submission_item_id = ? AND submissions.status IN ('submitted','expired')", [$maCau]);
$duocNghe = false;
if ($banGhi && $banGhi['audio_asset_id']) {
    if ($vaiTro === 'candidate' && $banGhi['candidate_id'] == $maNguoiDung) {
        $duocNghe = true;
    }
    if ($vaiTro === 'lecturer') {
        $duocNghe = motDong('SELECT grader_id FROM exam_session_grader WHERE exam_session_id = ? AND grader_id = ?',
                            [$banGhi['session_id'], $maNguoiDung]);
    }
}
if (!$duocNghe) {
    http_response_code(403);
    exit;
}
$tep = $thuMucGhiAm . '/' . $banGhi['audio_asset_id'] . '.webm';
if (!is_file($tep)) {
    http_response_code(404);
    exit;
}
header('Content-Type: audio/webm');
header('X-Content-Type-Options: nosniff');
header('Cache-Control: private, no-store');
header('Content-Length: ' . filesize($tep));
readfile($tep);
