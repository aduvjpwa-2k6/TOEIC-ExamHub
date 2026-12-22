<?php
require_once __DIR__ . '/mau-de.php';

function thangChamTuLuan()
{
    return [
        'speaking' => [1 => 3, 2 => 3, 3 => 3, 4 => 3, 5 => 5],
        'writing' => [1 => 3, 2 => 4, 3 => 5]
    ];
}

function diemChuanHoaCau($cau, $diemTho, $toiDa)
{
    $thang = thangChamTuLuan();
    $diemChuan = $thang[$cau['skill_code']][$cau['part_number']] ?? null;
    if (!$diemChuan || $toiDa <= 0) {
        return null;
    }
    return $diemTho * $diemChuan / $toiDa;
}

// Chỉ quy đổi kỹ năng đủ số câu và nhóm của mẫu. Đầu vào là câu thực tế của lượt thi.
function diemToeicMoPhong($kyNang, $cacCau, $diem)
{
    $cacPart = gomCauTheoPart($cacCau);
    if (array_keys($cacPart) !== [$kyNang] || loiCauTrucKyNang($kyNang, $cacPart[$kyNang]) !== '') {
        return [null, null];
    }
    if (tracNghiem($kyNang)) {
        return [(int) (round((5 + 490 * $diem / 100) / 5) * 5), 495];
    }
    $thang = thangChamTuLuan();
    $toiDa = 0;
    foreach ($cacCau as $cau) {
        $toiDa += $thang[$kyNang][$cau['part_number']];
    }
    return [(int) (round(20 * $diem / $toiDa) * 10), 200];
}
