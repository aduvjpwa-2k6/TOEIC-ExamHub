<?php

function danhSachBoTieuChi()
{
    return danhSach('SELECT id, name, max_raw FROM criteria_sets ORDER BY name');
}

function timBoTieuChiDeGan($maBo)
{
    return motDong('SELECT id FROM criteria_sets WHERE id=? FOR UPDATE', [$maBo]);
}
