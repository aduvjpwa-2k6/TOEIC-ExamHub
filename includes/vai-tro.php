<?php
$tenVaiTro = ['admin' => 'Quản trị viên', 'lecturer' => 'Giảng viên', 'candidate' => 'Thí sinh'];

// Chỉ cho mở những trang có trong danh sách của vai trò hiện tại.
$trangTheoVaiTro = [
    'admin' => ['quan-ly-tai-khoan'],
    'lecturer' => ['tong-quan', 'quan-ly-ky-thi', 'ca-thi', 'cau-hoi', 'tieu-chi', 'de-thi', 'cham-bai'],
    'candidate' => ['ky-thi-cua-toi', 'lam-bai', 'ket-qua']
];

$tenTrang = [
    'tong-quan' => 'Tổng quan',
    'quan-ly-tai-khoan' => 'Quản lý tài khoản',
    'quan-ly-ky-thi' => 'Quản lý kỳ thi',
    'ca-thi' => 'Quản lý ca thi',
    'cau-hoi' => 'Ngân hàng câu hỏi',
    'tieu-chi' => 'Bộ tiêu chí chấm điểm',
    'de-thi' => 'Ngân hàng đề thi',
    'cham-bai' => 'Chấm bài',
    'ky-thi-cua-toi' => 'Danh sách các kỳ thi',
    'lam-bai' => 'Phòng thi',
    'ket-qua' => 'Kết quả bài thi của tôi',
    'ho-so' => 'Thông tin cá nhân'
];
