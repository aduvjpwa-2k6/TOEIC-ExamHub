<?php
$motCot = $kyNang === 'reading' && $part == 5 && !$dau['passage_text'] && !$dau['image_url'];
$tieuDe = tenPart($kyNang, $part);
$phamVi = 'Directions';
if ($dau['image_url']) {
    $phamVi = 'Photograph';
} elseif ($dau['audio_url']) {
    $phamVi = 'Recording';
} elseif ($dau['passage_text']) {
    $phamVi = 'Task material';
}
if (count($nhom) > 1) {
    $cuoi = $nhom[count($nhom) - 1];
    $phamVi = 'Questions ' . $dau['so_cau'] . '–' . $cuoi['so_cau'];
}
?>
<section class="trang <?php if ($motCot) { echo 'don'; } ?>" <?php if (empty($xemTruocCauHoi)) { echo 'hidden'; } ?>
         data-part="<?php echo $part; ?>" data-ten="<?php echo $tieuDe; ?>">
    <?php if (!$motCot) { require __DIR__ . '/ngu-lieu.php'; } ?>
    <div class="the ben-phai">
        <div class="cuon">
        <?php foreach ($nhom as $cau) {
            $so = $cau['so_cau'];
            $maCau = $cau['id'];
            $deBai = $cau['question_text'];
            // Part 1–2 chỉ cho nghe, không in lời thoại hoặc nội dung đáp án.
            if ($kyNang === 'listening' && $part == 1) {
                $deBai = 'Which statement best describes the photograph?';
            }
            if ($kyNang === 'listening' && $part == 2) {
                $deBai = 'Select the best response.';
            }
            ?>
            <article data-so="<?php echo $so; ?>">
                <div class="hang">
                    <b class="so">Question <?php echo $so; ?></b>
                    <?php if (empty($xemTruocCauHoi) && ($kyNang === 'reading' || $kyNang === 'listening')) { ?>
                        <button type="button" class="co" aria-pressed="false">
                            <svg viewBox="0 0 24 24"><path d="M5 21V4c5-4 9 4 15 0v10c-6 4-10-4-15 0"/></svg>Flag
                        </button>
                    <?php } ?>
                </div>
                <?php if ($motCot && $cau['instruction']) { ?>
                    <p class="mo"><?php echo hienThi($cau['instruction']); ?></p>
                <?php } ?>
                <h2><?php echo hienThi($deBai); ?></h2>
                <?php if (tracNghiem($kyNang)) {
                    require __DIR__ . '/trac-nghiem.php';
                } elseif ($kyNang === 'writing') {
                    require __DIR__ . '/viet.php';
                } else {
                    require __DIR__ . '/noi.php';
                } ?>
            </article>
        <?php } ?>
        </div>
    </div>
</section>
