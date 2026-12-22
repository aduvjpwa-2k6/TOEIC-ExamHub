<?php
require_once __DIR__ . '/cau-hoi.php';
require_once __DIR__ . '/mau-de.php';

// Đọc cấu trúc theo bốn cấp, dùng chung khi soạn đề, công bố ca và cấp bài.
function cacCauTrongDe($maDe)
{
    $cotAudio = cauTrucNhom9() ? 'audio' : 'audio_url';
    $cotAnh = cauTrucNhom9() ? 'image' : 'image_url';
    return danhSach("SELECT test_questions.id, question_id, test_questions.criteria_set_id, max_raw,
            test_skills.skill_id, skill_code, skill_name, limit_time, test_skills.id AS ma_phan_thi,
            test_skills.position AS thu_tu, test_sections.part_id, part_number, test_groups.question_group_id,
            questions.question_text, question_groups.instruction, question_groups.passage_text AS passage, question_groups.$cotAudio AS audio_url, question_groups.$cotAnh AS image_url
        FROM test_skills JOIN skills ON skills.id = test_skills.skill_id
        JOIN test_sections ON test_skill_id = test_skills.id
        JOIN parts ON parts.id = test_sections.part_id AND parts.skill_id = test_skills.skill_id
        JOIN test_groups ON test_section_id = test_sections.id
        JOIN question_groups ON question_groups.id = test_groups.question_group_id AND question_groups.part_id = parts.id
        JOIN test_questions ON group_id = test_groups.id
        JOIN questions ON questions.id = question_id AND questions.question_group_id = question_groups.id
        LEFT JOIN criteria_sets ON criteria_sets.id = test_questions.criteria_set_id
        WHERE test_id = ?
        ORDER BY test_skills.position, test_sections.position, test_groups.position, test_questions.position", [$maDe]);
}

function kiemTraDe($maDe)
{
    kiemTra(motDong('SELECT id FROM tests WHERE id = ? FOR UPDATE', [$maDe]), 'Đề không tồn tại.');
    $cauTruc = [];
    $coTuLuan = false;
    $cacCau = cacCauTrongDe($maDe);
    kiemTra($cacCau, 'Đề phải có câu hỏi.');
    foreach ($cacCau as $cau) {
        $diem = 1;
        if (tracNghiem($cau['skill_code'])) {
            layPhuongAn($cau['question_id']);
            kiemTra(!$cau['criteria_set_id'], 'Trắc nghiệm không dùng bộ tiêu chí.');
        } else {
            $coTuLuan = true;
            kiemTra($cau['max_raw'] > 0, 'Câu Viết và Nói phải có bộ tiêu chí.');
            $diem = $cau['max_raw'];
            $bo = motDong('SELECT * FROM criteria_sets WHERE id = ?', [$cau['criteria_set_id']]);
            $cacMuc = danhSach('SELECT max_score FROM criteria WHERE set_id = ?', [$cau['criteria_set_id']]);
            kiemTraBoCham($bo, $cacMuc);
        }
        if ($cau['skill_code'] === 'listening') {
            kiemTra($cau['audio_url'], 'Thiếu âm thanh cho phần Nghe.');
        }
        foreach (['audio_url', 'image_url'] as $cot) {
            if ($cau[$cot]) {
                kiemTra(is_file(__DIR__ . '/../' . rawurldecode($cau[$cot])), 'Không tìm thấy tệp của câu ' . $cau['question_id']);
            }
        }
        $cauTruc[] = [
            'ky_nang' => $cau['skill_code'],
            'thoi_luong' => $cau['limit_time'],
            'phan' => $cau['part_id'],
            'diem' => $diem
        ];
    }
    $cacKyNang = danhSach('SELECT id FROM test_skills WHERE test_id = ?', [$maDe]);
    kiemTra(count($cacKyNang) === count(array_unique(array_column($cacCau, 'ma_phan_thi'))), 'Có kỹ năng chưa có câu.');
    return ['cau_truc' => $cauTruc, 'tu_luan' => $coTuLuan];
}

function goCauKhoiDe($maDe)
{
    $kyNang = danhSach('SELECT id FROM test_skills WHERE test_id = ?', [$maDe]);
    foreach ($kyNang as $phan) {
        $cacPhan = danhSach('SELECT id FROM test_sections WHERE test_skill_id = ?', [$phan['id']]);
        foreach ($cacPhan as $muc) {
            $cacNhom = danhSach('SELECT id FROM test_groups WHERE test_section_id = ?', [$muc['id']]);
            foreach ($cacNhom as $nhom) {
                thucHien('DELETE FROM test_questions WHERE group_id = ?', [$nhom['id']]);
            }
            thucHien('DELETE FROM test_groups WHERE test_section_id = ?', [$muc['id']]);
        }
        thucHien('DELETE FROM test_sections WHERE test_skill_id = ?', [$phan['id']]);
    }
    thucHien('DELETE FROM test_skills WHERE test_id = ?', [$maDe]);
}
