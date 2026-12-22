<?php
require __DIR__ . '/includes/session.php';

$trang = docChu($_GET, 'trang');
$ma = (int) docChu($_GET, 'id');
if (!$nguoiDung) {
    $_SESSION['trang_yeu_cau'] = $trang;
    $thamSoTrang = array_intersect_key($_GET, array_flip([
        'id', 'ky', 'ca', 'che_do', 'ky_nang', 'phan', 'nhom', 'tu_khoa', 'so_trang',
        'q', 'trang_thai', 'phan_cham', 'cau', 'tab'
    ]));
    $_SESSION['tham_so_trang_yeu_cau'] = array_filter($thamSoTrang, 'is_string');
    chuyenTrang('login.php');
}

$trangChoPhep = $trangTheoVaiTro[$vaiTro];
$trangChoPhep[] = 'ho-so';
if (!in_array($trang, $trangChoPhep, true)) {
    chuyenTrang('dashboard.php?trang=' . $trangChoPhep[0]);
}

$tepTrang = [
    'tong-quan' => 'exam/tong-quan.php',
    'quan-ly-tai-khoan' => 'auth/tai-khoan.php',
    'ho-so' => 'auth/ho-so.php',
    'cau-hoi' => 'question/cau-hoi.php',
    'tieu-chi' => 'criteria/tieu-chi.php',
    'de-thi' => 'test/de-thi.php',
    'quan-ly-ky-thi' => 'exam/ky-thi.php',
    'ca-thi' => 'exam/ca-thi.php',
    'ky-thi-cua-toi' => 'submissions/lich-thi.php',
    'lam-bai' => 'submissions/lam-bai.php',
    'cham-bai' => $ma ? 'submissions/cham-bai.php' : 'exam/cho-cham.php',
    'ket-qua' => 'submissions/ket-qua.php'
];

$themMoi = docChu($_GET, 'che_do') === 'them';
$thaoTac = docChu($_POST, 'thao_tac');
$thuMucGiaoDien = __DIR__ . '/templates/layouts';
$daMoTrang = false;
try {
    // Các biểu mẫu ghi dữ liệu cùng dùng một giao dịch. Hàm daLuu kết thúc giao dịch.
    if ($guiBieuMau) {
        mysqli_begin_transaction($ketNoi);
    }
    require __DIR__ . '/modules/' . $tepTrang[$trang];
} catch (Exception $loi) {
    mysqli_rollback($ketNoi);
    $thongBaoLoi = $loi->getMessage();
    if ($loi instanceof mysqli_sql_exception) {
        error_log($thongBaoLoi);
        $thongBaoLoi = 'Không lưu được dữ liệu. Kiểm tra dữ liệu trùng, độ dài hoặc liên kết với bản ghi khác.';
    }
    if ($thaoTac === 'tu-luu') {
        http_response_code(422);
        exit($thongBaoLoi);
    }
    if (!$daMoTrang) {
        http_response_code(422);
        require $thuMucGiaoDien . '/header.php';
    }
    echo '<p class="error" role="alert">' . hienThi($thongBaoLoi) . '</p>';
    echo '<button type="button" onclick="history.back()">Quay lại</button>';
    echo '<a href="dashboard.php">Về trang của tôi</a>';
}
require $thuMucGiaoDien . '/footer.php';
