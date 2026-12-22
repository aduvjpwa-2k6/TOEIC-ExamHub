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
