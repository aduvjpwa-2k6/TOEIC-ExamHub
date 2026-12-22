<?php
// Gọi trong giao dịch sau khi đã khóa ca thi.
function themThiSinhVaoCa($maCa, $maThiSinh)
{
    do {
        $maThi = strtoupper(bin2hex(random_bytes(8)));
    } while (motDong('SELECT id FROM session_candidates WHERE exam_code = ?', [$maThi]));
    thucHien('INSERT INTO session_candidates (session_id, candidate_id, exam_code) VALUES (?, ?, ?)',
        [$maCa, $maThiSinh, $maThi]);
}
