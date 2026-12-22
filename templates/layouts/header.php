<?php
$daMoTrang = true;
$trangChu = false;
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?php echo $tenTrang[$trang]; ?> | TOEIC ExamHub</title>
    <link rel="stylesheet" href="templates/assets/css/style.css">
</head>
<body class="workspace">
<?php require __DIR__ . '/../../menu.php'; ?>
<main class="content quan-ly">
<h1><?php echo $tenTrang[$trang]; ?></h1>
<?php if (!empty($_SESSION['thong_bao'])) { ?>
    <p role="status" class="thong-bao"><?php echo hienThi($_SESSION['thong_bao']); ?></p>
    <?php unset($_SESSION['thong_bao']); ?>
<?php } ?>
