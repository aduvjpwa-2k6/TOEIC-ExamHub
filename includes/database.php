<?php
require_once __DIR__ . '/connect.php';

// Mỗi dấu ? trong SQL tương ứng với một giá trị trong mảng, theo đúng thứ tự.
// PHP 8.1 cho phép truyền mảng này trực tiếp cho mysqli_stmt_execute.
function thucHien($cauLenh, $giaTri = [])
{
    global $ketNoi;
    $lenh = mysqli_prepare($ketNoi, $cauLenh);
    mysqli_stmt_execute($lenh, $giaTri);
    return $lenh;
}

function danhSach($cauLenh, $giaTri = [])
{
    $lenh = thucHien($cauLenh, $giaTri);
    $ketQua = mysqli_stmt_get_result($lenh);
    return mysqli_fetch_all($ketQua, MYSQLI_ASSOC);
}

function motDong($cauLenh, $giaTri = [])
{
    $lenh = thucHien($cauLenh, $giaTri);
    $ketQua = mysqli_stmt_get_result($lenh);
    return mysqli_fetch_assoc($ketQua);
}

function themMoi($cauLenh, $giaTri)
{
    $lenh = thucHien($cauLenh, $giaTri);
    return mysqli_stmt_insert_id($lenh);
}

// CSDL cũ lưu mã tệp, cấu trúc nhom9 lưu bản ghi trực tiếp trong answers.audio.
function cauTrucNhom9()
{
    static $nhom9 = null;
    if ($nhom9 === null) {
        $nhom9 = (bool) motDong("SELECT 1 FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'answers' AND COLUMN_NAME = 'audio'");
    }
    return $nhom9;
}
