<?php
$bo = $cau['criteria_set_id'] ? motDong('SELECT name, max_raw FROM criteria_sets WHERE id = ?', [$cau['criteria_set_id']]) : null;
if (!$bo || !$diem) { ?>
    <div class="grading-panel grading-rubric">
        <h3>Phiếu chấm</h3>
        <p><?= !$bo ? 'Câu hỏi chưa có bộ tiêu chí chấm.' : 'Kỹ năng chưa có dữ liệu chấm.' ?></p>
    </div>
    <?php return;
}
$cacMuc = danhSach('SELECT * FROM criteria WHERE set_id = ? ORDER BY position', [$cau['criteria_set_id']]);
$chiTietPhieu = $phieu ? array_column(danhSach('SELECT criterion_id, score, comment FROM grade_details WHERE item_grade_id = ?',
    [$phieu['id']]), null, 'criterion_id') : [];
?>
<form class="grading-panel grading-rubric" method="post">
    <?php maBaoVe(); ?>
    <input type="hidden" name="ky_nang" value="<?= $maKyNang ?>">
    <input type="hidden" name="cau" value="<?= $cau['id'] ?>">
    <div class="grading-rubric-heading">
        <h3>Phiếu chấm</h3>
        <?php if ($phieu) { ?>
            <span class="grading-badge is-published"><?= $dinhDangDiem($phieu['raw_score']) ?> / <?= $dinhDangDiem($bo['max_raw']) ?> điểm</span>
        <?php } ?>
    </div>
    <fieldset <?= $daCongBo ? 'disabled' : '' ?>>
        <legend><?= hienThi($bo['name']) ?></legend>
        <?php if (!daTraLoi($cau)) { ?>
            <p class="grading-meta">Câu bỏ trống được ghi 0 điểm khi lưu phiếu.</p>
        <?php } elseif (!$cacMuc) { ?>
            <label class="grading-score-field">Điểm / <?= $dinhDangDiem($bo['max_raw']) ?>
                <input type="number" name="diem_chung" min="0" max="<?= $bo['max_raw'] ?>"
                    step="0.01" value="<?= $phieu['raw_score'] ?? '' ?>" required>
            </label>
        <?php } else { ?>
            <?php foreach ($cacMuc as $muc) {
                $maMuc = $muc['id'];
                $chiTiet = $chiTietPhieu[$maMuc] ?? null;
                ?>
                <div class="grading-criterion">
                    <h4><?= hienThi($muc['name']) ?></h4>
                    <?php if ($muc['description']) { ?><p class="grading-meta"><?= hienThi($muc['description']) ?></p><?php } ?>
                    <div class="grading-criterion-fields">
                        <label>Điểm / <?= $dinhDangDiem($muc['max_score']) ?>
                            <input type="number" name="diem[<?= $maMuc ?>]" min="0" max="<?= $muc['max_score'] ?>"
                                step="0.01" value="<?= $chiTiet['score'] ?? '' ?>" required>
                        </label>
                        <label>Nhận xét tiêu chí
                            <input name="nhan_xet[<?= $maMuc ?>]" value="<?= hienThi($chiTiet['comment'] ?? '') ?>">
                        </label>
                    </div>
                </div>
            <?php } ?>
        <?php } ?>
        <label>Nhận xét câu<textarea name="nhan_xet_cau" rows="3"><?= hienThi($phieu['comment'] ?? '') ?></textarea></label>
    </fieldset>
    <div class="grading-form-footer">
        <?php if ($phieu) { ?><p class="grading-meta">Chấm bởi <?= hienThi($phieu['full_name']) ?></p><?php } ?>
        <?php if (!$daCongBo) { ?><button class="grading-action" name="thao_tac" value="cham">Lưu phiếu chấm</button><?php } ?>
    </div>
</form>
