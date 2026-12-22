<?php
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

