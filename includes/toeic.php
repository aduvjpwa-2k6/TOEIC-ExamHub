<?php
// Số Part trong CSDL được tính riêng theo từng kỹ năng.
function tenPart($kyNang, $part)
{
    $ten = [
        'listening' => [1 => 'Photographs', 2 => 'Question–Response', 3 => 'Conversations', 4 => 'Talks'],
        'reading' => [5 => 'Incomplete Sentences', 6 => 'Text Completion', 7 => 'Reading Comprehension'],
        'speaking' => [1 => 'Read a Text Aloud', 2 => 'Describe a Picture', 3 => 'Respond to Questions',
                       4 => 'Use the Information Provided', 5 => 'Express an Opinion'],
        'writing' => [1 => 'Write a Sentence', 2 => 'Respond to a Written Request', 3 => 'Write an Opinion Essay']
    ];
    if (isset($ten[$kyNang][$part])) {
        return $ten[$kyNang][$part];
    }
    return 'Practice';
}

// Mỗi trang giữ nguyên các câu dùng chung một bài nghe hoặc đoạn đọc.
// Nói, Viết và Part 5 luôn hiện từng câu để thí sinh tập trung.
function ghepCauCungTrang($kyNang, $part)
{
    return ($kyNang === 'listening' && $part >= 3)
        || ($kyNang === 'reading' && $part >= 6);
}

function chiaTrangThi($cacCau, $kyNang)
{
    $cacTrang = [];
    $nhomTruoc = 0;
    foreach ($cacCau as $cau) {
        $part = $cau['part_number'];
        $ghepNhom = ghepCauCungTrang($kyNang, $part);
        if (!$ghepNhom || $cau['group_id'] != $nhomTruoc) {
            $cacTrang[] = [];
        }
        $viTri = count($cacTrang) - 1;
        $cacTrang[$viTri][] = $cau;
        $nhomTruoc = $cau['group_id'];
    }
    return $cacTrang;
}

// Đề ngắn do giảng viên tự tạo chỉ dùng đồng hồ chung của kỹ năng.
function vietDuTamCau($cacCau, $giay)
{
    $thuTu = array_column($cacCau, 'part_number');
    return $giay >= 3480 && $thuTu == [1, 1, 1, 1, 1, 2, 2, 3];
}

// Mốc tính theo giây kể từ lúc bắt đầu Viết, dùng chung cho PHP và giao diện.
function mocViet($so)
{
    if ($so <= 5) {
        return [0, 480];
    }
    if ($so === 6) {
        return [480, 1080];
    }
    if ($so === 7) {
        return [1080, 1680];
    }
    return [1680, 3480];
}

// Mỗi dòng trả về [số giây đọc bảng, chuẩn bị, trả lời].
function mocNoi($part, $thuTuTrongPart)
{
    $chuanBi = 3;
    if ($part == 1) {
        return [0, $chuanBi, 45];
    }
    if ($part == 2) {
        return [0, $chuanBi, 30];
    }
    if ($part == 5) {
        return [0, $chuanBi, 60];
    }
    $docBang = 0;
    if ($part == 4 && $thuTuTrongPart == 1) {
        $docBang = 45;
    }
    $traLoi = 15;
    if ($thuTuTrongPart == 3) {
        $traLoi = 30;
    }
    return [$docBang, $chuanBi, $traLoi];
}
