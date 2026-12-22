<?php
require_once __DIR__ . '/de-thi.php';
require_once __DIR__ . '/quy-doi-diem.php';

function gioMayChu()
{
    $dong = motDong('SELECT UTC_TIMESTAMP(3) AS hien_tai');
    return $dong['hien_tai'];
}

function moKyNang($maPhan, $batDau, $soGiay)
{
    thucHien("UPDATE submission_skills SET status = 'active', started_at = ?,
              deadline_at = DATE_ADD(?, INTERVAL ? SECOND) WHERE id = ?", [$batDau, $batDau, $soGiay, $maPhan]);
}

function batDauThi($maPhanCong, $maNguoiDung, $maThi)
{
    // Khóa dòng phân công để hai lần bấm liên tiếp vẫn chỉ nhận một đề.
    $lich = motDong('SELECT session_id, exam_code, start_join_time, end_join_time
        FROM session_candidates JOIN exam_sessions ON session_id = exam_sessions.id
        WHERE session_candidates.id = ? AND candidate_id = ? AND published_at <= UTC_TIMESTAMP(3) FOR UPDATE',
        [$maPhanCong, $maNguoiDung]);
    kiemTra($lich && $lich['exam_code'] === $maThi, 'Mã dự thi hoặc phân công không hợp lệ.');
    $cu = motDong('SELECT id FROM submissions WHERE session_candidate_id = ?', [$maPhanCong]);
    if ($cu) {
        return $cu['id'];
    }
    $bayGio = gioMayChu();
    kiemTra($bayGio >= $lich['start_join_time'] && $bayGio < $lich['end_join_time'], 'Ca chưa mở hoặc đã ngừng nhận lượt mới.');
    $kho = danhSach('SELECT * FROM session_tests WHERE session_id = ?', [$lich['session_id']]);
    kiemTra($kho, 'Ca chưa có đề.');
    $de = $kho[random_int(0, count($kho) - 1)];
    kiemTraDe($de['test_id']);
    $maLuot = themMoi('INSERT INTO submissions (session_candidate_id, session_test_id, started_at)
                       VALUES (?, ?, ?)', [$maPhanCong, $de['id'], $bayGio]);

    $cacPhan = danhSach('SELECT * FROM test_skills WHERE test_id = ? ORDER BY position', [$de['test_id']]);
    $tongGiay = 0;
    foreach ($cacPhan as $phan) {
        $maPhan = themMoi('INSERT INTO submission_skills (submission_id, skill_id) VALUES (?, ?)', [$maLuot, $phan['id']]);
        if ($tongGiay === 0) {
            moKyNang($maPhan, $bayGio, $phan['limit_time']);
        }
        $tongGiay = $tongGiay + $phan['limit_time'];
    }
    thucHien('UPDATE submissions SET deadline_at = DATE_ADD(started_at, INTERVAL ? SECOND) WHERE id = ?', [$tongGiay, $maLuot]);
    $viTri = 1;
    foreach (cacCauTrongDe($de['test_id']) as $cau) {
        thucHien('INSERT INTO submission_items (submission_id, test_question_id, display_position)
                  VALUES (?, ?, ?)', [$maLuot, $cau['id'], $viTri]);
        $viTri++;
    }
    return $maLuot;
}

// Mã phần thi ở đây là test_skills.id, khác với mã trong danh mục skills.
function cauCuaPhan($maLuot, $maPhanThi)
{
    $nhom9 = cauTrucNhom9();
    $cotAudio = $nhom9 ? 'audio' : 'audio_url';
    $cotAnh = $nhom9 ? 'image' : 'image_url';
    // Chỉ lấy dấu hiệu có bản ghi khi dựng câu hỏi. Nội dung WebM được đọc riêng khi phát.
    $banGhi = $nhom9 ? 'CASE WHEN answers.audio IS NOT NULL THEN 1 END' : 'answers.audio_asset_id';
    $danhSach = danhSach("SELECT submission_items.id, display_position, question_id, skills.skill_code, test_questions.criteria_set_id, group_id,
            question_text, explanation, question_groups.instruction, passage_text, questions.question_group_id,
            question_groups.$cotAudio AS audio_url, question_groups.$cotAnh AS image_url,
            part_number, parts.instruction AS ten_phan, chosen_option, text_answer, $banGhi AS ban_ghi,
            answers.submission_item_id IS NOT NULL AS co_dong_tra_loi
        FROM submission_items JOIN test_questions ON test_question_id = test_questions.id
        JOIN test_groups ON group_id = test_groups.id JOIN test_sections ON test_section_id = test_sections.id
        JOIN questions ON question_id = questions.id JOIN question_groups ON question_groups.id = questions.question_group_id
        JOIN parts ON parts.id = question_groups.part_id
        JOIN skills ON skills.id = parts.skill_id
        LEFT JOIN answers ON submission_item_id = submission_items.id
        WHERE submission_id = ? AND test_skill_id = ? ORDER BY display_position", [$maLuot, $maPhanThi]);

    // Chỉ đổi số hiển thị. answers vẫn gắn với submission_items.id như cũ.
    $so = 1;
    if ($danhSach && $danhSach[0]['skill_code'] === 'reading') {
        $so = 101;
    }
    foreach ($danhSach as $i => $cau) {
        $danhSach[$i]['so_cau'] = $so;
        $danhSach[$i]['passage'] = $cau['passage_text'];
        $so++;
    }
    return $danhSach;
}

function cacPhanCuaLuot($maLuot)
{
    return danhSach('SELECT submission_skills.*, skills.id AS ma_ky_nang, skill_code, skill_name, limit_time
        FROM submission_skills JOIN test_skills ON test_skills.id = submission_skills.skill_id
        JOIN skills ON skills.id = test_skills.skill_id
        WHERE submission_id = ? ORDER BY test_skills.position', [$maLuot]);
}

function chotBai($maLuot, $trangThai, $ketThuc)
{
    thucHien('UPDATE submissions SET status = ?, submitted_at = ? WHERE id = ?', [$trangThai, $ketThuc, $maLuot]);
    foreach (cacPhanCuaLuot($maLuot) as $phan) {
        if (tracNghiem($phan['skill_code'])) {
            $dung = 0;
            $cacCau = cauCuaPhan($maLuot, $phan['skill_id']);
            foreach ($cacCau as $cau) {
                $phuongAn = layPhuongAn($cau['question_id']);
                if ($cau['chosen_option'] === $phuongAn['dap_an']) {
                    $dung++;
                }
            }
            list($diemQuyDoi, $mucQuyDoi) = diemToeicMoPhong($phan['skill_code'], $cacCau, $dung);
            thucHien("INSERT INTO grades (submission_id, skill, status, raw_score, max_score,
                      raw_score_scaled, max_score_scaled, graded_at, published_at)
                      VALUES (?, ?, 'final', ?, ?, ?, ?, UTC_TIMESTAMP(3), UTC_TIMESTAMP(3))",
                     [$maLuot, $phan['ma_ky_nang'], $dung, count($cacCau), $diemQuyDoi, $mucQuyDoi]);
        } else {
            thucHien('INSERT INTO grades (submission_id, skill) VALUES (?, ?)', [$maLuot, $phan['ma_ky_nang']]);
        }
    }
}

// Gọi trong giao dịch. Nếu thí sinh vắng lâu, vòng lặp đi qua tất cả phần đã quá hạn.
function capNhatDongHo($maLuot, $hanhDong = '', $maPhanGui = 0)
{
    $luot = motDong('SELECT * FROM submissions WHERE id = ? FOR UPDATE', [$maLuot]);
    if (!$luot || $luot['status'] !== 'in_progress') {
        return null;
    }
    $bayGio = gioMayChu();
    $mocTiepTheo = $luot['started_at'];
    $trangThaiBai = 'expired';
    foreach (cacPhanCuaLuot($maLuot) as $phan) {
        if ($phan['status'] === 'complete' || $phan['status'] === 'expired') {
            $mocTiepTheo = $phan['ended_at'];
            continue;
        }
        if ($phan['status'] === 'pending') {
            moKyNang($phan['id'], $mocTiepTheo, $phan['limit_time']);
            $dong = motDong('SELECT deadline_at FROM submission_skills WHERE id = ?', [$phan['id']]);
            $phan['deadline_at'] = $dong['deadline_at'];
        }
        if ($bayGio >= $phan['deadline_at']) {
            $mocTiepTheo = $phan['deadline_at'];
            thucHien("UPDATE submission_skills SET status = 'expired', ended_at = ? WHERE id = ?", [$mocTiepTheo, $phan['id']]);
            continue;
        }
        // Biểu mẫu cũ không được đóng nhầm phần vừa mở.
        if ($maPhanGui != $phan['id'] || !in_array($hanhDong, ['tiep', 'nop'], true)) {
            return $phan;
        }
        $trangThaiBai = 'submitted';
        $mocTiepTheo = $bayGio;
        thucHien("UPDATE submission_skills SET status = 'complete', ended_at = ? WHERE id = ?", [$bayGio, $phan['id']]);
        if ($hanhDong === 'nop') {
            thucHien("UPDATE submission_skills SET status = 'complete', ended_at = ?
                      WHERE submission_id = ? AND status = 'pending'", [$bayGio, $maLuot]);
            break;
        }
    }
    chotBai($maLuot, $trangThaiBai, $mocTiepTheo);
    return null;
}

function capNhatCa($maCa)
{
    global $ketNoi;
    $dangThi = danhSach("SELECT submissions.id FROM submissions JOIN session_candidates
        ON session_candidate_id = session_candidates.id WHERE session_id = ? AND status = 'in_progress'", [$maCa]);
    foreach ($dangThi as $luot) {
        mysqli_begin_transaction($ketNoi);
        capNhatDongHo($luot['id']);
        mysqli_commit($ketNoi);
    }
}
