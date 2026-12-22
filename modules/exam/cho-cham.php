<?php
require __DIR__ . '/pham-vi.php';
$cacBai = danhSach("SELECT s.id, s.submitted_at, u.full_name, sc.exam_code, c.name, c.title, cho.submission_id
    $luot JOIN (SELECT c.id, c.name, e.title $phamVi) c ON c.id = sc.session_id
    JOIN users u ON u.id = sc.candidate_id
    WHERE cho.submission_id IS NOT NULL OR EXISTS (
        SELECT 1 FROM grades WHERE submission_id = s.id AND published_at IS NULL
    ) ORDER BY s.submitted_at DESC, s.id DESC", $thamSo);
require $thuMucGiaoDien . '/header.php';
?>
<div class="grading-page">
    <?php if (!$cacBai) { ?>
        <div class="grading-panel grading-empty">
            <h2>Chưa có bài cần xử lý</h2>
            <p>Bài thi được phân công sẽ xuất hiện khi đã nộp và còn phần cần chấm hoặc công bố.</p>
        </div>
    <?php } else { ?>
        <ul class="grading-queue" aria-label="Bài thi cần chấm hoặc công bố">
            <?php foreach ($cacBai as $bai) {
                $choCham = $bai['submission_id'] !== null;
                $hanhDong = $choCham ? 'Chấm bài' : 'Xem bài chấm';
                ?>
                <li class="grading-panel grading-queue-row">
                    <div>
                        <h2><?= hienThi($bai['full_name']) ?></h2>
                        <p><?= hienThi($bai['title']) ?> · <?= hienThi($bai['name']) ?></p>
                        <p class="grading-meta">
                            Mã dự thi <?= hienThi($bai['exam_code']) ?>
                            <?php if ($bai['submitted_at']) { ?>
                                · <time datetime="<?= gioVietNam($bai['submitted_at'], 'c') ?>"><?= gioVietNam($bai['submitted_at'], 'H:i · d/m/Y') ?></time>
                            <?php } ?>
                        </p>
                    </div>
                    <span class="grading-badge <?= $choCham ? 'is-pending' : 'is-ready' ?>"><?= $choCham ? 'Chờ chấm' : 'Chờ công bố' ?></span>
                    <a class="nut grading-action" href="?trang=cham-bai&amp;id=<?= $bai['id'] ?>"
                        aria-label="<?= hienThi($hanhDong . ' của ' . $bai['full_name']) ?>"><?= $hanhDong ?></a>
                </li>
            <?php } ?>
        </ul>
    <?php } ?>
</div>
