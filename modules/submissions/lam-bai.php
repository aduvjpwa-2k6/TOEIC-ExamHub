<?php
require_once __DIR__ . '/../../includes/luot-thi.php';

require_once __DIR__ . '/../../includes/toeic.php';
require_once __DIR__ . '/../../includes/luu-ghi-am.php';

// 1. Kiểm tra chủ bài và xác định kỹ năng đang mở.
$chuBai = motDong('SELECT submissions.id FROM submissions JOIN session_candidates
    ON session_candidate_id = session_candidates.id WHERE submissions.id = ? AND candidate_id = ?', [$ma, $maNguoiDung]);
kiemTra($chuBai, 'Bạn không có quyền mở bài này.');
if (!$guiBieuMau) {
    mysqli_begin_transaction($ketNoi);
}
$phan = capNhatDongHo($ma);
$maPhanGui = (int) docChu($_POST, 'ma_phan');
if (!$phan || ($guiBieuMau && $phan['id'] != $maPhanGui)) {
    mysqli_commit($ketNoi);
    if ($thaoTac === 'tu-luu') {
        http_response_code(409);
        exit('Phần thi đã đóng.');
    }
    if (!$phan) {
        chuyenTrang('?trang=ket-qua&id=' . $ma);
    }
    chuyenTrang('?trang=lam-bai&id=' . $ma);
}

$cacCau = cauCuaPhan($ma, $phan['skill_id']);
$kyNang = $phan['skill_code'];
$chiaGioViet = $kyNang === 'writing' && vietDuTamCau($cacCau, $phan['limit_time']);
$dongHo = motDong('SELECT TIMESTAMPDIFF(MICROSECOND, UTC_TIMESTAMP(3), ?) AS con_lai', [$phan['deadline_at']]);
$miliGiay = max(0, (int) ($dongHo['con_lai'] / 1000));
$daQua = $phan['limit_time'] - $miliGiay / 1000;

// 2. Chỉ nhận thay đổi của câu trong kỹ năng hiện tại.
if ($guiBieuMau) {
    $traLoi = docMang($_POST, 'tra_loi');
    $maCauGhiAm = (int) docChu($_POST, 'cau_ghi_am');
    $daGhiAm = false;
    $tepCu = null;
    $nhom9 = cauTrucNhom9();
    $cotBanGhi = $nhom9 ? 'audio' : 'audio_asset_id';
    // Chỉ nhận câu thuộc phần đang mở, lấy danh sách từ MySQL.
    foreach ($cacCau as $cau) {
        $maCau = $cau['id'];
        $luaChon = null;
        $baiViet = null;
        $banGhiMoi = null;
        if ($kyNang === 'speaking') {
            if ($maCau != $maCauGhiAm) {
                continue;
            }
            kiemTra(isset($_FILES['ghi_am']), 'Thiếu bản ghi.');
            $banGhiMoi = luuGhiAm($_FILES['ghi_am'], $phan['deadline_at']);
            if (!$nhom9) {
                $tepCu = $cau['ban_ghi'];
            }
            $daGhiAm = true;
        } else {
            if (!isset($traLoi[$maCau])) {
                continue;
            }
            $noiDung = docChu($traLoi, $maCau);
            unset($traLoi[$maCau]);
            if ($kyNang === 'writing') {
                if ($noiDung === (string) $cau['text_answer']) {
                    continue;
                }
                if ($chiaGioViet) {
                    list($tu, $den) = mocViet($cau['so_cau']);
                    kiemTra($daQua >= $tu && $daQua < $den, 'This writing task is closed.');
                }
                $baiViet = $noiDung;
            } else {
                if ($noiDung === $cau['chosen_option']) {
                    continue;
                }
                $luaChon = $noiDung;
                $cacLuaChon = layPhuongAn($cau['question_id']);
                kiemTra(isset($cacLuaChon['lua_chon'][$luaChon]), 'Lựa chọn không thuộc câu hỏi.');
            }
        }
        if ($cau['chosen_option'] === null && $cau['text_answer'] === null && $cau['ban_ghi'] === null) {
            thucHien("INSERT INTO answers (submission_item_id, chosen_option, text_answer, $cotBanGhi, updated_at)
                VALUES (?, ?, ?, ?, UTC_TIMESTAMP(3))", [$maCau, $luaChon, $baiViet, $banGhiMoi]);
        } else {
            thucHien("UPDATE answers SET chosen_option = ?, text_answer = ?, $cotBanGhi = ?, updated_at = UTC_TIMESTAMP(3)
                WHERE submission_item_id = ?", [$luaChon, $baiViet, $banGhiMoi, $maCau]);
        }
    }
    kiemTra(!$traLoi && (!$maCauGhiAm || $daGhiAm), 'Câu trả lời không thuộc phần đang mở.');
    if ($thaoTac === 'tu-luu') {
        mysqli_commit($ketNoi);
        // Chỉ bỏ bản cũ khi MySQL đã xác nhận lưu bản thay thế.
        if ($tepCu && is_file($thuMucGhiAm . '/' . $tepCu . '.webm')) {
            unlink($thuMucGhiAm . '/' . $tepCu . '.webm');
        }
        exit('Đã lưu');
    }
    $tiepTheo = capNhatDongHo($ma, $thaoTac, $maPhanGui);
    if (!$tiepTheo) {
        daLuu('ket-qua&id=' . $ma, 'Đã chốt bài.');
    }
    daLuu('lam-bai&id=' . $ma, 'Đã lưu bài làm.');
}

mysqli_commit($ketNoi);

// 3. Tạo giao diện độc lập, không đưa thanh quản trị vào phòng thi.
$cacTrang = chiaTrangThi($cacCau, $kyNang);
$cacPhan = cacPhanCuaLuot($ma);
$daMoTrang = true;
unset($_SESSION['thong_bao']);
require __DIR__ . '/phong-thi/khung.php';
exit;
