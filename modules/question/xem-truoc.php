<?php
require_once __DIR__ . '/../../includes/toeic.php';
$kyNang = $phan['skill_code'];
$part = (int) $phan['part_number'];
$tenDang = tenPart($kyNang, $part);
$xemTruocCauHoi = true;
$chiaGioViet = false;
$trongPart = 1;
$phan['limit_time'] = 0;
$cacCauXem = [];
$nhungTrang = docChu($_GET, 'nhung') === '1';
$viTri = 1;
$thuTuTrongPart = 1;
if ($nhungTrang) {
    $viTri = max(1, (int) docChu($_GET, 'bat_dau'));
    $thuTuTrongPart = max(1, (int) docChu($_GET, 'trong_part'));
    $maCacCau = explode(',', docChu($_GET, 'ds_cau'));
    kiemTra($cau && count($maCacCau) <= 219 && $maCacCau[0] === (string) $cau['id']
        && count(array_unique($maCacCau)) === count($maCacCau), 'Danh sách câu xem trước không hợp lệ.');
    kiemTra(ghepCauCungTrang($kyNang, $part) || count($maCacCau) === 1, 'Dạng bài này chỉ hiện một câu trên mỗi trang.');

    $cauTheoMa = [];
    $cacCauCungNhom = danhSach('SELECT id, question_text FROM questions WHERE question_group_id=?', [$nhom['id']]);
    foreach ($cacCauCungNhom as $dong) {
        $cauTheoMa[$dong['id']] = $dong;
    }
    foreach ($maCacCau as $maCau) {
        kiemTra(ctype_digit($maCau) && isset($cauTheoMa[$maCau]), 'Câu hỏi không thuộc ngữ liệu đang xem.');
        $cacCauXem[] = $cauTheoMa[$maCau];
    }
} elseif (soCauTrongNhom($phan) === null && $cau) {
    $cacCauXem[] = $cau;
} else {
    $cacCauXem = danhSach('SELECT id, question_text FROM questions WHERE question_group_id=? ORDER BY id', [$nhom['id']]);
}
kiemTra($cacCauXem, 'Chưa có câu hỏi để xem.');
$cacCauPhongThi = [];
foreach ($cacCauXem as $dong) {
    $dong['question_id'] = $dong['id'];
    $dong['so_cau'] = $viTri;
    $dong['thu_tu_noi_truoc'] = $thuTuTrongPart;
    $dong['part_number'] = $part;
    $dong['instruction'] = $nhom['instruction'];
    $dong['passage_text'] = $nhom['passage_text'];
    $dong['audio_url'] = $nhom['audio_url'];
    $dong['image_url'] = $nhom['image_url'];
    $dong['chosen_option'] = null;
    $dong['text_answer'] = '';
    $dong['ban_ghi'] = false;
    $cacCauPhongThi[] = $dong;
    $viTri++;
    $thuTuTrongPart++;
}
$nhom = $cacCauPhongThi;
$dau = $nhom[0];
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Xem trước câu hỏi | TOEIC ExamHub</title>
    <link rel="stylesheet" href="templates/assets/css/lam-bai.css">
</head>
<body class="xem-truoc-cau-hoi">
<header>
    <?php if (!$nhungTrang) { ?>
    <div class="hang rong">
        <strong>Xem trước như thí sinh</strong>
        <a href="?trang=<?= hienThi($kho) ?>">← Ngân hàng câu hỏi</a>
    </div>
    <?php } ?>
</header>
<main class="rong">
    <div class="hang tieu-de">
        <h1><?= hienThi($tenDang) ?></h1>
        <span><?= count($nhom) ?> câu</span>
    </div>
    <?php require __DIR__ . '/../submissions/phong-thi/trang-cau-hoi.php'; ?>
</main>
</body>
</html>
<?php exit; ?>
