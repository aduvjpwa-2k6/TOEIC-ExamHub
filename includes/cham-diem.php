<?php
require_once __DIR__ . '/tieu-chi.php';
require_once __DIR__ . '/quy-doi-diem.php';

function tuKhoaCham()
{
    return mb_substr(docChu($_GET, 'q'), 0, 150);
}

function cacTrangThaiCham()
{
    return [
        'cho-cham' => 'Cần chấm',
        'cho-cong-bo' => 'Chờ công bố',
        'da-cong-bo' => 'Đã công bố'
    ];
}

function locTrangThaiCham()
{
    $trangThai = docChu($_GET, 'trang_thai');
    if (isset(cacTrangThaiCham()[$trangThai])) {
        return $trangThai;
    }
    return '';
}

function trangThaiDiem($diem)
{
    if ($diem['status'] !== 'final') {
        return 'cho-cham';
    }
    if (!$diem['published_at']) {
        return 'cho-cong-bo';
    }
    return 'da-cong-bo';
}

// Giữ lịch sử. Chỉ lấy lần chấm mới nhất để tổng hợp và hiển thị.
function phieuMoiNhat($maCau)
{
    return motDong('SELECT p.*, u.full_name, b.max_raw AS muc_toi_da FROM attempt_item_grades p
        JOIN users u ON u.id = p.grader_id JOIN criteria_sets b ON b.id = p.criteria_set_id
        WHERE p.submission_item_id = ? ORDER BY p.graded_at DESC, p.id DESC LIMIT 1', [$maCau]);
}

function cacPhieuCuaBai($maBai)
{
    $cacPhieu = danhSach('SELECT p.*, u.full_name, b.max_raw AS muc_toi_da FROM attempt_item_grades p
        JOIN submission_items c ON c.id = p.submission_item_id
        JOIN users u ON u.id = p.grader_id JOIN criteria_sets b ON b.id = p.criteria_set_id
        WHERE c.submission_id = ?
        ORDER BY p.graded_at DESC, p.id DESC', [$maBai]);
    $theoCau = [];
    foreach ($cacPhieu as $phieu) {
        $theoCau[$phieu['submission_item_id']][] = $phieu;
    }
    return $theoCau;
}

function chiTietPhieuCuaBai($maBai)
{
    $cacMuc = danhSach('SELECT d.*, c.name, c.max_score FROM grade_details d
        JOIN criteria c ON c.id = d.criterion_id
        JOIN attempt_item_grades p ON p.id = d.item_grade_id
        JOIN submission_items i ON i.id = p.submission_item_id
        WHERE i.submission_id = ? ORDER BY c.position', [$maBai]);
    $theoPhieu = [];
    foreach ($cacMuc as $muc) {
        $theoPhieu[$muc['item_grade_id']][$muc['criterion_id']] = $muc;
    }
    return $theoPhieu;
}

function daTraLoi($cau)
{
    return $cau['ban_ghi'] || trim((string) $cau['text_answer']) !== '';
}

function hienBaiLam($cau)
{
    if ($cau['ban_ghi']) {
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
    kiemTraBoCham($bo, $cacMuc);
    $cheDo = $bo['aggregation'] ?? 'sum';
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
            kiemTra($cheDo !== 'average' || $diem % 100 === 0, 'Hãy chọn mức điểm nguyên cho ' . $muc['name'] . '.');
            $chiTiet[$maMuc] = $diem / 100;
            $tong = $tong + $diem;
        }
        if ($cheDo === 'average') {
            $tong = (int) round($tong / count($cacMuc));
        }
    } elseif (daTraLoi($cau)) {
        $tong = phanTramDiem(docChu($_POST, 'diem_chung'));
        kiemTra($cheDo !== 'levels' || $tong % 100 === 0, 'Hãy chọn một mức điểm nguyên.');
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
    if (!$cacCau) {
        return false;
    }
    $tong = 0;
    $toiDa = 0;
    $tongChuan = 0;
    foreach ($cacCau as $cau) {
        $phieu = phieuMoiNhat($cau['id']);
        if (!$phieu) {
            return false;
        }
        kiemTra($phieu['criteria_set_id'] == $cau['criteria_set_id'] && $phieu['raw_score'] <= $phieu['muc_toi_da'], 'Phiếu chấm chưa hợp lệ.');
        $tong = $tong + phanTramDiem($phieu['raw_score']);
        $toiDa = $toiDa + phanTramDiem($phieu['muc_toi_da']);
        $tongChuan += diemChuanHoaCau($cau, $phieu['raw_score'], $phieu['muc_toi_da']);
    }
    list($diemQuyDoi, $mucQuyDoi) = diemToeicMoPhong($cacCau[0]['skill_code'], $cacCau, $tongChuan);
    thucHien("UPDATE grades SET status = 'final', raw_score = ?, max_score = ?, grader_id = ?,
              raw_score_scaled = ?, max_score_scaled = ?, graded_at = UTC_TIMESTAMP(3) WHERE id = ?",
              [$tong / 100, $toiDa / 100, $maNguoiDung, $diemQuyDoi, $mucQuyDoi, $maDiem]);
    return true;
}
