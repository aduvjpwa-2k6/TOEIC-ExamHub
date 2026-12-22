<?php
// Giữ lịch sử. Chỉ lấy lần chấm mới nhất để tổng hợp và hiển thị.
function phieuMoiNhat($maCau)
{
    return motDong('SELECT attempt_item_grades.*, full_name FROM attempt_item_grades
        JOIN users ON users.id = grader_id WHERE submission_item_id = ?
        ORDER BY graded_at DESC, attempt_item_grades.id DESC LIMIT 1', [$maCau]);
}

function daTraLoi($cau)
{
    return $cau['audio_asset_id'] || trim((string) $cau['text_answer']) !== '';
}

function hienBaiLam($cau)
{
    if ($cau['audio_asset_id']) {
        echo '<audio controls preload="none" src="ghi-am.php?id=' . $cau['id'] . '"></audio>';
    } elseif (daTraLoi($cau)) {
        echo '<p class="van-ban">' . hienThi($cau['text_answer']) . '</p>';
    } else {
        echo '<p>Chưa trả lời.</p>';
    }
}

function luuPhieu($cau, $maNguoiDung)
{
    $maBo = $cau['criteria_set_id'];
    $bo = motDong('SELECT * FROM criteria_sets WHERE id = ?', [$maBo]);
    kiemTra($bo, 'Không tìm thấy bộ tiêu chí.');
    $cacMuc = danhSach('SELECT * FROM criteria WHERE set_id = ? ORDER BY position', [$maBo]);
    $diemGui = docMang($_POST, 'diem');
    $nhanXet = docMang($_POST, 'nhan_xet');
    $tong = 0;
    $chiTiet = [];
    if ($cacMuc) {
        foreach ($cacMuc as $muc) {
            $maMuc = $muc['id'];
            $diem = 0;
            if (daTraLoi($cau)) {
                $diem = phanTramDiem(docChu($diemGui, $maMuc));
            }
            kiemTra($diem <= phanTramDiem($muc['max_score']), 'Điểm vượt mức của tiêu chí ' . $muc['name']);
            $chiTiet[$maMuc] = $diem / 100;
            $tong = $tong + $diem;
        }
    } elseif (daTraLoi($cau)) {
        $tong = phanTramDiem(docChu($_POST, 'diem_chung'));
    }
    kiemTra($tong <= phanTramDiem($bo['max_raw']), 'Điểm vượt mức tối đa của câu.');
    $maPhieu = themMoi('INSERT INTO attempt_item_grades
        (submission_item_id, criteria_set_id, grader_id, raw_score, comment, graded_at)
        VALUES (?, ?, ?, ?, ?, UTC_TIMESTAMP(3))', [$cau['id'], $maBo, $maNguoiDung, $tong / 100, docChu($_POST, 'nhan_xet_cau')]);
    foreach ($chiTiet as $maMuc => $diem) {
        thucHien('INSERT INTO grade_details (item_grade_id, criterion_id, score, comment) VALUES (?, ?, ?, ?)',
                 [$maPhieu, $maMuc, $diem, docChu($nhanXet, $maMuc)]);
    }
}

function tongHopDiem($cacCau, $maDiem, $maNguoiDung)
{
    $tong = 0;
    $toiDa = 0;
    foreach ($cacCau as $cau) {
        $phieu = phieuMoiNhat($cau['id']);
        if (!$phieu) {
            return false;
        }
        $bo = motDong('SELECT max_raw FROM criteria_sets WHERE id = ?', [$cau['criteria_set_id']]);
        kiemTra($phieu['criteria_set_id'] == $cau['criteria_set_id'] && $phieu['raw_score'] <= $bo['max_raw'], 'Phiếu chấm chưa hợp lệ.');
        $tong = $tong + phanTramDiem($phieu['raw_score']);
        $toiDa = $toiDa + phanTramDiem($bo['max_raw']);
    }
    thucHien("UPDATE grades SET status = 'final', raw_score = ?, max_score = ?, grader_id = ?,
              graded_at = UTC_TIMESTAMP(3) WHERE id = ?", [$tong / 100, $toiDa / 100, $maNguoiDung, $maDiem]);
    return true;
}
