<?php
$tenVaiTro = ['admin' => 'Quản trị viên', 'lecturer' => 'Giảng viên', 'candidate' => 'Thí sinh'];

// Chỉ cho mở những trang có trong danh sách của vai trò hiện tại.
$trangTheoVaiTro = [
    'admin' => ['quan-ly-tai-khoan'],
    'lecturer' => ['tong-quan', 'bai-thi', 'quan-ly-ky-thi', 'ca-thi', 'cau-hoi', 'tieu-chi', 'de-thi', 'theo-doi', 'cham-bai'],
    'candidate' => ['ky-thi-cua-toi', 'lam-bai', 'ket-qua']
];

$tenTrang = [
    'tong-quan' => 'Tổng quan',
    'bai-thi' => 'Bài thi',
    'quan-ly-tai-khoan' => 'Quản lý tài khoản',
    'quan-ly-ky-thi' => 'Quản lý kỳ thi',
    'ca-thi' => 'Quản lý ca thi',
    'cau-hoi' => 'Ngân hàng câu hỏi',
    'tieu-chi' => 'Bộ tiêu chí chấm điểm',
    'de-thi' => 'Ngân hàng đề thi',
    'theo-doi' => 'Theo dõi ca thi',
    'cham-bai' => 'Chấm bài',
    'ky-thi-cua-toi' => 'Kỳ thi của tôi',
    'lam-bai' => 'Phòng thi',
    'ket-qua' => 'Kết quả thi',
    'ho-so' => 'Thông tin cá nhân'
];
