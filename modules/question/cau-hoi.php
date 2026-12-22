<?php
require_once __DIR__ . '/../../includes/cau-hoi.php';
$nhom9 = cauTrucNhom9();
$cotAudio = $nhom9 ? 'audio' : 'audio_url';
$cotAnh = $nhom9 ? 'image' : 'image_url';
$cotBo = $nhom9 ? 'criteria_set_id' : 'default_criteria_set_id';
$chonNhom = "SELECT g.*, g.$cotAudio AS audio_url, g.$cotAnh AS image_url,
    p.part_number, p.instruction AS ten_part, k.id AS skill_id, k.skill_name, k.skill_code
    FROM question_groups g JOIN parts p ON p.id=g.part_id JOIN skills k ON k.id=p.skill_id";
$locKyNang = (int) docChu($_GET, 'ky_nang');
$locPhan = (int) docChu($_GET, 'phan');
$maNhom = (int) docChu($_GET, 'nhom');
$tuKhoa = docChu($_GET, 'tu_khoa');
$soTrang = max(1, (int) docChu($_GET, 'so_trang'));
$locKho = ['ky_nang' => $locKyNang, 'phan' => $locPhan, 'tu_khoa' => $tuKhoa, 'so_trang' => $soTrang];
$kho = 'cau-hoi&' . http_build_query($locKho);
$phan = $locPhan ? motDong('SELECT p.*, k.skill_code, k.skill_name FROM parts p JOIN skills k ON k.id=p.skill_id WHERE p.id=?', [$locPhan]) : null;
kiemTra(!$locPhan || $phan, 'Không tìm thấy Part này.');
$cau = $ma ? motDong("SELECT *, $cotBo AS bo_mac_dinh FROM questions WHERE id=?", [$ma]) : null;
kiemTra(!$ma || $cau, 'Không tìm thấy câu hỏi.');
$nhom = ($cau || $maNhom) ? motDong("$chonNhom WHERE g.id=?" . ($guiBieuMau ? ' FOR UPDATE' : ''),
    [$cau['question_group_id'] ?? $maNhom]) : null;
kiemTra(!($cau || $maNhom) || $nhom, 'Không tìm thấy ngữ liệu.');
$phan = $nhom ?? $phan;
if (!$guiBieuMau && docChu($_GET, 'che_do') === 'xem-truoc') {
    kiemTra($nhom, 'Hãy chọn câu hỏi để xem trước.');
    require __DIR__ . '/xem-truoc.php';
    return;
}

if (!$cau && !$maNhom && !$themMoi && !$guiBieuMau) {
    require __DIR__ . '/danh-sach.php';
    return;
}
kiemTra($phan, 'Hãy chọn Part trước khi soạn câu hỏi.');
$soCauNhom = soCauTrongNhom($phan);
$taoNhom = !$cau && $soCauNhom !== null;
kiemTra(!$maNhom || $taoNhom, 'Hãy mở câu hỏi để sửa.');
$truong = truongCauHoi($phan);
$cacCau = $cau ? [$cau] : [];
$cauCuaNhom = $nhom ? danhSach("SELECT q.*, q.$cotBo AS bo_mac_dinh FROM questions q WHERE question_group_id=? ORDER BY id", [$nhom['id']]) : [];
if ($maNhom) {
    $cacCau = $cauCuaNhom;
}
$chuNhom = $nhom && count($cauCuaNhom) > 0;
foreach ($cauCuaNhom as $dong) {
    if ((int) $dong['created_by'] !== (int) $maNguoiDung) {
        $chuNhom = false;
        break;
    }
}
$coQuyen = $cau ? (int) $cau['created_by'] === (int) $maNguoiDung : (!$nhom || $chuNhom);
$nhomDaDung = $nhom && motDong('SELECT id FROM test_groups WHERE question_group_id=? LIMIT 1', [$nhom['id']]);
$cauDaDung = $cau && motDong('SELECT id FROM test_questions WHERE question_id=? LIMIT 1', [$ma]);
$doiNguLieu = $coQuyen && (!$nhom || (!$nhomDaDung && $chuNhom && (!$cau || ($soCauNhom === null && count($cauCuaNhom) === 1))));
$choLuu = $coQuyen && !$cauDaDung && (!$maNhom || !$nhomDaDung);
$choSaoChep = $coQuyen && $nhom && ($taoNhom || $soCauNhom === null);

if ($guiBieuMau) {
    if ($thaoTac === 'luu-bo-mac-dinh') {
        kiemTra($cau && $coQuyen && !$truong['lua_chon'], 'Không thể sửa bộ tiêu chí của câu này.');
        $dong = $_POST['cau'][0] ?? [];
        $maBo = (int) docChu($dong, 'bo_tieu_chi');
        kiemTra($maBo > 0 && timBoTieuChiDeGan($maBo), 'Chọn bộ tiêu chí hợp lệ.');
        thucHien("UPDATE questions SET $cotBo=?, edited_at=UTC_TIMESTAMP(3) WHERE id=?", [$maBo, $ma]);
        daLuu($kho . '&id=' . $ma, 'Đã lưu bộ tiêu chí mặc định.');
    }
    $saoChep = $thaoTac === 'sao-chep';
    kiemTra($saoChep ? $choSaoChep : $choLuu, 'Nội dung đang được dùng trong đề hoặc bạn không có quyền thay đổi.');
    if ($thaoTac === 'xoa') {
        kiemTra($nhom && !$nhomDaDung, 'Không thể xóa nội dung đã đưa vào đề.');
        kiemTra(!$cau || $soCauNhom === null || $soCauNhom === 0, 'Hãy xóa ở cấp nhóm để giữ đủ số câu của Part.');
        kiemTra(!$cau || $soCauNhom !== 0 || count($cauCuaNhom) > 2, 'Nhóm phải còn ít nhất hai câu.');
        foreach ($cacCau as $dong) {
            thucHien('DELETE FROM question_options WHERE question_id=?', [$dong['id']]);
            thucHien('DELETE FROM questions WHERE id=?', [$dong['id']]);
        }
        thucHien('DELETE FROM question_groups WHERE id=? AND NOT EXISTS (SELECT 1 FROM questions WHERE question_group_id=?)',
            [$nhom['id'], $nhom['id']]);
        daLuu($kho, 'Đã xóa nội dung đã chọn.');
    }

    kiemTra(in_array($thaoTac, ['luu', 'sao-chep'], true) && isset($_POST['du_bieu_mau']), 'Biểu mẫu chưa đầy đủ.');
    $dongNhap = array_values(docMang($_POST, 'cau'));
    $soNhap = count($dongNhap);
    kiemTra($taoNhom ? ($soCauNhom ? $soNhap === $soCauNhom : $soNhap >= 2) : $soNhap === 1,
        'Số câu chưa phù hợp với Part này.');
    kiemTra(!$maNhom || $soNhap >= count($cacCau), 'Hãy giữ các câu hiện có khi lưu nhóm.');
    $amThanh = $nhom['audio_url'] ?? '';
    $hinhAnh = $nhom['image_url'] ?? '';
    $doanVan = $nhom['passage_text'] ?? '';
    $huongDan = $nhom['instruction'] ?? '';
    if ($doiNguLieu || $saoChep) {
        $amThanh = tepNguLieu('am_thanh', ['wav', 'mp3', 'ogg']) ?: $amThanh;
        $hinhAnh = tepNguLieu('hinh_anh', ['png', 'jpg', 'jpeg', 'webp']) ?: $hinhAnh;
        $doanVan = docChu($_POST, 'doan_van');
        $huongDan = docChu($_POST, 'huong_dan');
        kiemTra(!$truong['am_thanh'] || $amThanh, 'Phần Nghe cần tệp âm thanh.');
        kiemTra(!$truong['hinh_anh'] || $hinhAnh, 'Dạng bài này cần hình ảnh.');
        kiemTra(!$truong['doan_van'] || $doanVan !== '' || $hinhAnh, 'Dạng bài này cần đoạn văn hoặc ảnh ngữ liệu.');
    }
    $maNhomLuu = $nhom['id'] ?? 0;
    if (!$maNhomLuu || $saoChep) {
        $maNhomLuu = themMoi("INSERT INTO question_groups (part_id, passage_text, $cotAudio, $cotAnh, instruction) VALUES (?, ?, ?, ?, ?)",
            [$nhom['part_id'] ?? $locPhan, $doanVan, $amThanh, $hinhAnh, $huongDan]);
    } elseif ($doiNguLieu) {
        thucHien("UPDATE question_groups SET passage_text=?, $cotAudio=?, $cotAnh=?, instruction=? WHERE id=?",
            [$doanVan, $amThanh, $hinhAnh, $huongDan, $maNhomLuu]);
    }
    foreach ($dongNhap as $i => $dong) {
        kiemTra(is_array($dong), 'Dữ liệu câu hỏi không hợp lệ.');
        luuCauTrongKho($dong, $phan, (int) $maNhomLuu, (int) $maNguoiDung, $cotBo, $saoChep ? 0 : (int) ($cacCau[$i]['id'] ?? 0));
    }
    daLuu($kho, $taoNhom ? 'Đã lưu nhóm câu hỏi.' : 'Đã lưu câu hỏi.');
}

require __DIR__ . '/bieu-mau.php';
