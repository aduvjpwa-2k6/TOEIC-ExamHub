<?php
// Một dòng answers được tạo trước khi ghi. Chỉ tab đã mở lượt mới được tải bản ghi lên.
function xuLyLuotGhiAm($maCau, $hanNop, $moLuot)
{
    $maLuotGhi = docChu($_POST, 'luot_ghi_am');
    kiemTra(preg_match('/^[a-f0-9]{32}$/D', $maLuotGhi), 'Lượt ghi âm không hợp lệ.');
    $cotBanGhi = cauTrucNhom9() ? 'audio' : 'audio_asset_id';
    $cauTraLoi = motDong("SELECT $cotBanGhi IS NOT NULL AS da_luu FROM answers
        WHERE submission_item_id = ? FOR UPDATE", [$maCau]);
    $cungLuot = $maLuotGhi === ($_SESSION['luot_ghi_am'][$maCau] ?? null);
    if ($moLuot) {
        if ($cauTraLoi) {
            return $cungLuot && !$cauTraLoi['da_luu'];
        }
        kiemTra(gioMayChu() < $hanNop, 'Phần thi đã đóng.');
        thucHien('INSERT INTO answers (submission_item_id, updated_at) VALUES (?, UTC_TIMESTAMP(3))', [$maCau]);
        $_SESSION['luot_ghi_am'][$maCau] = $maLuotGhi;
        return true;
    }
    if (!$cauTraLoi || !$cungLuot) {
        return false;
    }
    // Gửi lại sau lỗi mạng chỉ xác nhận bản ghi đầu tiên.
    if (!$cauTraLoi['da_luu']) {
        kiemTra(isset($_FILES['ghi_am']), 'Thiếu bản ghi.');
        $banGhi = luuGhiAm($_FILES['ghi_am'], $hanNop);
        thucHien("UPDATE answers SET $cotBanGhi = ?, updated_at = UTC_TIMESTAMP(3)
            WHERE submission_item_id = ?", [$banGhi, $maCau]);
    }
    return true;
}

function luuGhiAm($tep, $hanNop)
{
    global $thuMucGhiAm;
    kiemTra(!in_array($tep['error'], [UPLOAD_ERR_INI_SIZE, UPLOAD_ERR_FORM_SIZE], true) && $tep['size'] <= 2097152,
        'Bản ghi vượt quá giới hạn tải lên 2 MB.');
    kiemTra($tep['error'] === UPLOAD_ERR_OK && $tep['size'] > 0, 'Máy chủ chưa nhận được bản ghi đầy đủ.');
    $loai = mime_content_type($tep['tmp_name']);
    kiemTra(in_array($loai, ['audio/webm', 'video/webm'], true), 'Chỉ nhận bản ghi WebM.');
    if (cauTrucNhom9()) {
        kiemTra(is_uploaded_file($tep['tmp_name']), 'Tệp ghi âm không hợp lệ.');
        $noiDung = file_get_contents($tep['tmp_name']);
        kiemTra($noiDung !== false && strlen($noiDung) === $tep['size'], 'Không đọc được bản ghi đầy đủ.');
        kiemTra(gioMayChu() < $hanNop, 'Bản ghi đến sau hạn.');
        return $noiDung;
    }
    chuanBiThuMucGhiAm();
    do {
        $maTep = random_int(100000000000, 999999999999);
        $duongDan = $thuMucGhiAm . '/' . $maTep . '.webm';
    } while (file_exists($duongDan));
    kiemTra(move_uploaded_file($tep['tmp_name'], $duongDan), 'Không thể lưu tệp.');
    if (gioMayChu() >= $hanNop) {
        unlink($duongDan);
        throw new Exception('Bản ghi đến sau hạn.');
    }
    return $maTep;
}

