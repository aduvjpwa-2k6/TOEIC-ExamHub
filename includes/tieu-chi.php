<?php

function danhSachBoTieuChi()
{
    return danhSach('SELECT id, set_code, name, max_raw FROM criteria_sets ORDER BY name');
}

function timBoTieuChiDeGan($maBo)
{
    return motDong('SELECT id FROM criteria_sets WHERE id=? FOR UPDATE', [$maBo]);
}

function kiemTraBoCham($bo, $cacMuc)
{
    kiemTra($bo && $bo['max_raw'] > 0, 'Câu tự luận cần bộ tiêu chí hợp lệ.');
    $cheDo = $bo['aggregation'] ?? 'sum';
    $toiDa = phanTramDiem($bo['max_raw']);
    if ($cheDo === 'levels') {
        kiemTra(!$cacMuc && $toiDa % 100 === 0, 'Chấm theo mức phải dùng thang điểm nguyên chung cho câu.');
    } elseif ($cheDo === 'average') {
        kiemTra(count($cacMuc) >= 2 && $toiDa % 100 === 0, 'Chấm trung bình cần ít nhất hai tiêu chí và thang điểm nguyên.');
        foreach ($cacMuc as $muc) {
            kiemTra(phanTramDiem($muc['max_score']) === $toiDa, 'Điểm tối đa của từng tiêu chí phải bằng điểm tối đa của bộ.');
        }
    } elseif ($cacMuc) {
        $tong = 0;
        foreach ($cacMuc as $muc) {
            $tong += phanTramDiem($muc['max_score']);
        }
        kiemTra($tong === $toiDa, 'Tổng điểm tiêu chí không khớp.');
    }
}
