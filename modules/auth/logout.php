<?php
if (!isset($guiBieuMau)) {
    header('Location: ../../logout.php');
    exit;
}
if ($nguoiDung && !$guiBieuMau) {
    chuyenTrang('dashboard.php');
}
dangXuat();
