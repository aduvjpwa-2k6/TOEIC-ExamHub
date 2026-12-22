<?php
// Mỗi dòng gồm số câu và số đơn vị được chọn. Đơn vị là câu đơn hoặc nguyên nhóm.
function cauTrucMauDe()
{
    return [
        'listening' => [1 => [6, 6], 2 => [25, 25], 3 => [39, 13], 4 => [30, 10]],
        'reading' => [5 => [30, 30], 6 => [16, 4], 7 => [54, 15]],
        'speaking' => [1 => [2, 2], 2 => [2, 2], 3 => [3, 1], 4 => [3, 1], 5 => [1, 1]],
        'writing' => [1 => [5, 5], 2 => [2, 2], 3 => [1, 1]],
    ];
}

function kyNangTheoMau()
{
    return [
        'lr' => ['listening', 'reading'],
        'sw' => ['speaking', 'writing'],
        'all' => ['listening', 'reading', 'speaking', 'writing'],
    ];
}

function soDoanPart7($doanVan)
{
    $doanVan = str_replace("\r", '', (string) $doanVan);
    return count(explode("\n---\n", $doanVan));
}

// Ngữ liệu ảnh không có dấu phân đoạn. Đề mẫu có 5 câu cho nhóm
// nhiều đoạn và 2–4 câu cho một đoạn.
function loaiNhomPart7($nhom)
{
    $dau = $nhom[0];
    if (trim((string) $dau['passage']) === '' && $dau['image_url']) {
        return count($nhom) === 5 ? 2 : 1;
    }
    return soDoanPart7($dau['passage']);
}

function gomCauTheoPart($cacCau)
{
    $cacPart = [];
    foreach ($cacCau as $cau) {
        $cacPart[$cau['skill_code']][$cau['part_number']][$cau['question_group_id']][] = $cau;
    }
    return $cacPart;
}

// Trả về lý do đầu tiên để giao diện dẫn giảng viên về đúng Part.
function loiCauTrucMau($cacCau, $mau)
{
    $cacMau = kyNangTheoMau();
    if (!isset($cacMau[$mau])) {
        return 'Hãy chọn mẫu đề TOEIC.';
    }
    $cacKyNang = $cacMau[$mau];
    $cacPart = gomCauTheoPart($cacCau);
    if (array_keys($cacPart) !== $cacKyNang) {
        return 'Đề phải có đủ kỹ năng theo đúng thứ tự của mẫu.';
    }
    foreach ($cacKyNang as $kyNang) {
        $loi = loiCauTrucKyNang($kyNang, $cacPart[$kyNang]);
        if ($loi !== '') {
            return $loi;
        }
    }
    return '';
}

function loiCauTrucKyNang($kyNang, $cacPart)
{
    $quyTac = cauTrucMauDe();
    if (array_keys($cacPart) !== array_keys($quyTac[$kyNang])) {
        return ucfirst($kyNang) . ' phải có đủ Part theo đúng thứ tự.';
    }
    foreach ($quyTac[$kyNang] as $part => $chiTieu) {
        $nhom = $cacPart[$part];
        $nhan = ucfirst($kyNang) . ' Part ' . $part;
        $tongCau = 0;
        $soBo = [0, 0];
        $soCau = [0, 0];
        foreach ($nhom as $cacCauNhom) {
            $so = count($cacCauNhom);
            $tongCau += $so;
            if ($kyNang === 'reading' && $part === 7) {
                $soDoan = loaiNhomPart7($cacCauNhom);
                if ($soDoan > 3 || ($soDoan === 1 && ($so < 2 || $so > 4)) || ($soDoan > 1 && $so !== 5)) {
                    return $nhan . ' có nhóm không đúng cấu trúc.';
                }
                $loai = $soDoan === 1 ? 0 : 1;
                $soBo[$loai]++;
                $soCau[$loai] += $so;
            } elseif ($so !== intdiv($chiTieu[0], $chiTieu[1])) {
                return $nhan . ' có câu hoặc nhóm chưa đủ số câu.';
            }
        }
        if ($tongCau !== $chiTieu[0] || count($nhom) !== $chiTieu[1]) {
            return $nhan . ' cần đủ ' . $chiTieu[0] . ' câu.';
        }
        if ($kyNang === 'reading' && $part === 7 && ($soBo !== [10, 5] || $soCau !== [29, 25])) {
            return $nhan . ' cần 10 bộ đoạn đơn với 29 câu và 5 bộ đoạn kép/ba với 25 câu.';
        }
    }
    return '';
}

// Tìm một tổ hợp ngẫu nhiên khớp cả số bộ lẫn tổng số câu, không bốc lặp nhóm.
function chonBoDoc($cacNhom, $canNhom, $canCau)
{
    shuffle($cacNhom);
    $toHop = [0 => [0 => []]];
    foreach ($cacNhom as $nhom) {
        $soCau = count($nhom);
        for ($so = $canNhom - 1; $so >= 0; $so--) {
            if (!isset($toHop[$so])) {
                continue;
            }
            foreach ($toHop[$so] as $tong => $ds) {
                $tongMoi = $tong + $soCau;
                if ($tongMoi <= $canCau && !isset($toHop[$so + 1][$tongMoi])) {
                    $ds[] = $nhom;
                    $toHop[$so + 1][$tongMoi] = $ds;
                }
            }
        }
    }
    return $toHop[$canNhom][$canCau] ?? [];
}

function bocPartTheoMau($cacNhom, $kyNang, $part, $chiTieu)
{
    if ($kyNang === 'reading' && $part === 7) {
        $don = [];
        $nhieu = [];
        foreach ($cacNhom as $nhom) {
            $soDoan = loaiNhomPart7($nhom);
            if ($soDoan === 1 && count($nhom) >= 2 && count($nhom) <= 4) {
                $don[] = $nhom;
            }
            if ($soDoan >= 2 && $soDoan <= 3 && count($nhom) === 5) {
                $nhieu[] = $nhom;
            }
        }
        $boDon = chonBoDoc($don, 10, 29);
        $boNhieu = chonBoDoc($nhieu, 5, 25);
        kiemTra($boDon && $boNhieu, 'Reading Part 7: kho chưa có tổ hợp 10 bộ đoạn đơn (29 câu) và 5 bộ đoạn kép/ba (25 câu).');
        return array_merge($boDon, $boNhieu);
    }

    $soCauMotNhom = intdiv($chiTieu[0], $chiTieu[1]);
    $hopLe = [];
    foreach ($cacNhom as $nhom) {
        if (count($nhom) === $soCauMotNhom) {
            $hopLe[] = $nhom;
        }
    }
    $can = $chiTieu[1];
    $donVi = $soCauMotNhom === 1 ? ' câu' : ' nhóm';
    kiemTra(count($hopLe) >= $can, ucfirst($kyNang) . ' Part ' . $part . ': có ' . count($hopLe) . '/' . $can . $donVi . ' hợp lệ.');
    shuffle($hopLe);
    return array_slice($hopLe, 0, $can);
}
