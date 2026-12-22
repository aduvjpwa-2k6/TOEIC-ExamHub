<?php
$daMoTrang = true;
$trangChu = false;
$laGiangVien = $vaiTro === 'lecturer';
$laAdmin = $vaiTro === 'admin';
$tieuDeTrang = $tieuDeTrang ?? $tenTrang[$trang];
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?php echo hienThi($tieuDeTrang); ?> | TOEIC ExamHub</title>
    <link rel="stylesheet" href="templates/assets/css/style.css">
    <?php if ($trang === 'ket-qua') { ?>
        <link rel="stylesheet" href="templates/assets/css/ket-qua.css">
    <?php } ?>
    <?php if ($laGiangVien) { ?>
        <link rel="stylesheet" href="templates/assets/css/giang-vien.css">
        <link rel="stylesheet" href="templates/assets/css/ui-components.css">
        <?php if ($trang === 'cham-bai') { ?>
            <link rel="stylesheet" href="templates/assets/css/cham-bai.css">
        <?php } ?>
    <?php } elseif ($laAdmin) { ?>
        <link rel="stylesheet" href="templates/assets/css/admin.css">
    <?php } ?>
</head>
<body class="workspace">
<?php require __DIR__ . '/menu.php'; ?>
<main class="content quan-ly<?php if ($trang === 'ky-thi-cua-toi') { echo ' exam-list'; } if ($trang === 'ket-qua') { echo ' results-page'; } ?>">
<?php if ($laGiangVien) { ?>
<div class="gv-heading">
    <h1><?= hienThi($tieuDeTrang) ?></h1>
    <?php if (isset($nutThem)) { ?>
        <a class="nut" href="?trang=<?= hienThi($trang) ?>&amp;che_do=them">+ <?= hienThi($nutThem) ?></a>
    <?php } ?>
</div>
<?php } elseif (!$laAdmin) { ?><h1><?php echo hienThi($tieuDeTrang); ?></h1><?php } ?>
<?php if (!empty($_SESSION['thong_bao'])) { ?>
    <p role="status" class="thong-bao"><?php echo hienThi($_SESSION['thong_bao']); ?></p>
    <?php unset($_SESSION['thong_bao']); ?>
<?php } ?>
<?php if ($laAdmin) { ?>
<div class="admin-heading">
    <h1><?php echo hienThi($tieuDeTrang); ?></h1>
    <?php if (!empty($hienNutThem)) { ?>
        <a class="nut" href="?trang=quan-ly-tai-khoan&amp;che_do=them">+ Thêm tài khoản</a>
    <?php } ?>
</div>
<?php } ?>
