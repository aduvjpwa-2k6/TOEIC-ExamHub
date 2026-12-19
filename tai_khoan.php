<?php
// Tên đăng nhập là khóa của mảng. Mỗi tài khoản có một vai trò và trạng thái khóa.
$taiKhoan = [
    'admin' => ['vai_tro' => 'admin', 'bi_khoa' => false],
    'giangvien' => ['vai_tro' => 'giangvien', 'bi_khoa' => false],
    'thisinh' => ['vai_tro' => 'thisinh', 'bi_khoa' => false],
];

// Các tài khoản minh họa cùng dùng mật khẩu Toeic123!, lưu dưới dạng băm.
foreach ($taiKhoan as $ten => $thongTin) {
    $taiKhoan[$ten]['mat_khau'] = '$2y$10$lTs9tHeGdNyVEMHac0vKdeK1reU0FO/t6unAAp0tsyF1V/fR9HLia';
}

$trangTheoVaiTro = [
    'admin' => 'quan-ly-tai-khoan',
    'giangvien' => 'quan-ly-ky-thi',
    'thisinh' => 'ky-thi-cua-toi',
];
