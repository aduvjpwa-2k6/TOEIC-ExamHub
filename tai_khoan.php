<?php
$tenVaiTro = ['admin' => 'Quản trị viên', 'lecturer' => 'Giảng viên', 'candidate' => 'Thí sinh'];

// Chỉ cho mở những trang có trong danh sách của vai trò hiện tại.
$trangTheoVaiTro = [
    'admin' => ['quan-ly-tai-khoan'],
    'lecturer' => ['quan-ly-ky-thi', 'ca-thi', 'cau-hoi', 'tieu-chi', 'de-thi', 'theo-doi', 'cham-bai'],
    'candidate' => ['ky-thi-cua-toi', 'lam-bai', 'ket-qua']
];

$tenTrang = [
    'quan-ly-tai-khoan' => 'Quản lý tài khoản',
    'quan-ly-ky-thi' => 'Quản lý kỳ thi',
    'ca-thi' => 'Cấu hình ca thi',
    'cau-hoi' => 'Ngân hàng câu hỏi',
    'tieu-chi' => 'Bộ tiêu chí chấm',
    'de-thi' => 'Soạn đề thi',
    'theo-doi' => 'Theo dõi ca thi',
    'cham-bai' => 'Chấm bài',
    'ky-thi-cua-toi' => 'Kỳ thi của tôi',
    'lam-bai' => 'Phòng thi',
    'ket-qua' => 'Kết quả thi',
    'ho-so' => 'Hồ sơ cá nhân'
];
