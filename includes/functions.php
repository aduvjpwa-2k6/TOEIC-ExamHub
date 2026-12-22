<?php
function hienThi($noiDung)
{
    return htmlspecialchars((string) $noiDung, ENT_QUOTES, 'UTF-8');
}

function docChu($mang, $ten)
{
    if (isset($mang[$ten]) && is_string($mang[$ten])) {
        return trim($mang[$ten]);
    }
    return '';
}

function docMang($mang, $ten)
{
    if (isset($mang[$ten]) && is_array($mang[$ten])) {
        return $mang[$ten];
    }
    return [];
}

function kiemTra($dieuKienDung, $thongBao)
{
    if (!$dieuKienDung) {
        throw new Exception($thongBao);
    }
}

function batBuoc($ten, $nhan, $doDai)
{
    $chu = docChu($_POST, $ten);
    kiemTra($chu !== '' && mb_strlen($chu) <= $doDai, $nhan . ' cần có từ 1 đến ' . $doDai . ' ký tự.');
    return $chu;
}

function soDuong($giaTri)
{
    kiemTra(ctype_digit((string) $giaTri) && $giaTri > 0, 'Hãy nhập số nguyên dương cho thời lượng và thứ tự.');
    return (int) $giaTri;
}

// Tính theo phần trăm điểm để cộng chính xác các số có hai chữ số thập phân.
function phanTramDiem($giaTri)
{
    $phan = explode('.', $giaTri);
    kiemTra(count($phan) <= 2 && ctype_digit($phan[0]), 'Điểm phải là số không âm.');
    if (isset($phan[1])) {
        kiemTra(ctype_digit($phan[1]) && strlen($phan[1]) <= 2, 'Điểm chỉ được có tối đa hai chữ số thập phân.');
    }
    kiemTra($giaTri <= 99999.99, 'Điểm nhập quá lớn.');
    return (int) round($giaTri * 100);
}

function gioVietNam($gioQuocTe, $dinhDang = 'H:i:s d/m/Y')
{
    return date($dinhDang, strtotime($gioQuocTe . ' UTC'));
}

function chuyenTrang($duongDan)
{
    header('Location: ' . $duongDan, true, 303);
    exit;
}

// Chỉ xác nhận giao dịch khi tất cả thao tác đã thành công.
function daLuu($trangDich, $thongBao)
{
    global $ketNoi;
    mysqli_commit($ketNoi);
    $_SESSION['thong_bao'] = $thongBao;
    chuyenTrang('dashboard.php?trang=' . $trangDich);
}

function maBaoVe()
{
    echo '<input type="hidden" name="token" value="' . hienThi($_SESSION['token']) . '">';
}

function nutXoa()
{
    echo '<button class="xoa" name="thao_tac" value="xoa" formnovalidate onclick="return confirm(\'Bạn chắc chắn muốn xóa?\')">Xóa</button>';
}

// Chỉ tạo thư mục khi giảng viên công bố phần Nói hoặc khi lưu bản ghi mẫu.
function chuanBiThuMucGhiAm()
{
    global $thuMucGhiAm;
    if (!is_dir($thuMucGhiAm)) {
        mkdir($thuMucGhiAm, 0700);
    }
    kiemTra(is_dir($thuMucGhiAm) && is_writable($thuMucGhiAm), 'Kiểm tra đường dẫn và quyền ghi thư mục riêng trong config.php.');
}

function tracNghiem($maKyNang)
{
    return $maKyNang === 'reading' || $maKyNang === 'listening';
}

function tenKyNang($maKyNang)
{
    return ucfirst($maKyNang);
}
