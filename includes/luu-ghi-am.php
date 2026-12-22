<?php
function luuGhiAm($tep, $hanNop)
{
    global $thuMucGhiAm;
    kiemTra($tep['error'] === UPLOAD_ERR_OK && $tep['size'] > 0 && $tep['size'] <= 2097152, 'Bản ghi phải nhỏ hơn hoặc bằng 2 MB.');
    $loai = mime_content_type($tep['tmp_name']);
    kiemTra(in_array($loai, ['audio/webm', 'video/webm'], true), 'Chỉ nhận bản ghi WebM.');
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

