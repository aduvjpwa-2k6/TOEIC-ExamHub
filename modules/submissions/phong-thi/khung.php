<?php
$tenKyNang = ucfirst($kyNang);
$tenNut = 'Submit test';
foreach ($cacPhan as $muc) {
    if ($muc['status'] === 'pending') {
        $tenNut = 'Finish ' . $tenKyNang;
        break;
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?php echo $tenKyNang; ?> · TOEIC ExamHub</title>
    <link rel="stylesheet" href="templates/assets/css/lam-bai.css">
</head>
<body>
<header>
    <div class="hang rong">
        <div class="hieu"><b>E</b><span>ExamHub</span></div>
        <ol aria-label="Test sections">
            <?php foreach ($cacPhan as $i => $muc) { ?>
                <li class="<?php echo $muc['status']; ?>">
                    <i><?php echo $i + 1; ?></i>
                    <?php echo ucfirst($muc['skill_code']); ?>
                </li>
            <?php } ?>
        </ol>
        <div class="gio">
            <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 6v6l4 2"/></svg>
            <strong id="dong-ho" role="timer" data-ms="<?php echo $miliGiay; ?>">--:--</strong>
        </div>
    </div>
</header>
<form method="post" id="bai-thi" data-ma="<?php echo $phan['id']; ?>" data-giay="<?php echo $phan['limit_time']; ?>"
      data-mon="<?php echo $kyNang; ?>">
    <?php maBaoVe(); ?>
    <input type="hidden" name="ma_phan" value="<?php echo $phan['id']; ?>">
    <div class="hang rong tieu-de">
        <div><span id="part"></span><h1 id="ten"></h1></div>
        <div class="nhom">
            <span id="dem"></span>
            <progress max="<?php echo count($cacCau); ?>" value="0" aria-label="Answered"></progress>
            <button type="button" id="danh-sach" aria-label="Questions">
                <svg viewBox="0 0 24 24"><path d="M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z"/></svg>
                <span>Questions</span>
            </button>
        </div>
    </div>
    <main class="rong">
    <?php
    $partTruoc = 0;
    foreach ($cacTrang as $viTri => $nhom) {
        $dau = $nhom[0];
        $part = $dau['part_number'];
        if ($part != $partTruoc) {
            $trongPart = 0;
        }
        $trongPart++;
        $partTruoc = $part;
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
        <section class="trang <?php if ($motCot) { echo 'don'; } ?>" hidden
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
                            <?php if ($kyNang === 'reading' || $kyNang === 'listening') { ?>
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
    <?php } ?>
    </main>
    <footer>
        <div class="hang rong">
            <div class="nhom luu">
                <span id="tinh-trang" role="status">Ready</span>
                <button type="button" id="thu-lai" hidden>Retry</button>
            </div>
            <div class="nhom chuyen">
                <button type="button" id="truoc">← Previous</button>
                <button type="button" class="chinh" id="sau">Next →</button>
            </div>
            <button type="button" id="ket-thuc"><?php echo $tenNut; ?></button>
        </div>
    </footer>
    <dialog id="bang" aria-label="Questions">
        <div class="hang"><h2><?php echo $tenKyNang; ?></h2><button type="button" class="dong" aria-label="Close question list">×</button></div>
        <p id="thong-ke"></p>
        <div id="luoi"></div>
        <p class="mo">Filled squares show saved or selected answers. A gold dot marks a flagged question.</p>
    </dialog>
    <dialog id="xac-nhan" aria-label="Confirm submission">
        <div class="hang">
            <h2><?php echo $tenNut; ?>?</h2>
            <button type="button" class="dong" aria-label="Close confirmation">×</button>
        </div>
        <p id="canh-bao"></p>
        <p>You cannot return to this section once you finish.</p>
        <div class="hang">
            <button class="chinh" name="thao_tac" value="tiep"><?php echo $tenNut; ?></button>
        </div>
        <?php if ($tenNut !== 'Submit test') { ?>
            <details>
                <summary>End the entire test early</summary>
                <p>This also closes every remaining section, including unanswered questions.</p>
                <button name="thao_tac" value="nop">Submit all sections now</button>
            </details>
        <?php } ?>
    </dialog>
</form>
<noscript>Enable JavaScript to take this test.</noscript>
<script src="templates/assets/js/lam-bai.js"></script>
<?php if ($kyNang === 'speaking') { ?>
    <script src="templates/assets/js/noi.js"></script>
<?php } ?>
</body>
</html>
