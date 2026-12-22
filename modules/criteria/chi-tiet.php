<?php
$tieuDeTrang = 'Thêm bộ tiêu chí';
if ($taoBanSao) {
    $tieuDeTrang = 'Tạo bản sao bộ tiêu chí';
} elseif ($ma) {
    $tieuDeTrang = $chiXem ? 'Chi tiết bộ tiêu chí' : 'Sửa bộ tiêu chí';
}
require $thuMucGiaoDien . '/header.php';
?>
<article class="editor wide rubric-editor">
    <?php if ($taoBanSao) { ?>
        <p>Bộ nguồn: <strong><?= hienThi($tenBoGoc) ?></strong></p>
    <?php } elseif ($ma) { ?>
        <div class="actions">
            <a href="?trang=tieu-chi">← Bộ tiêu chí chấm điểm</a>
            <a class="nut cancel" href="?trang=tieu-chi&amp;id=<?= $ma ?>&amp;che_do=sao-chep">Tạo bản sao</a>
        </div>
    <?php } ?>
    <?php if ($loiBieuMau !== '' && $viTriLoi !== 'tong-diem') { ?>
        <p id="rubric-save-error" class="error" role="alert"><?= hienThi($loiBieuMau) ?></p>
    <?php } ?>
    <?php if ($chiXem) { ?>
        <p>Bộ đã gắn vào đề hoặc được dùng để chấm.</p>
        <dl class="rubric-facts">
            <div><dt>Tên bộ</dt><dd><?= hienThi($bo['name']) ?></dd></div>
            <div><dt>Mã bộ</dt><dd><?= hienThi($bo['set_code']) ?></dd></div>
            <div><dt>Cách chấm</dt><dd><?= $tenCachCham[$kieuCham] ?></dd></div>
            <div><dt>Điểm tối đa</dt><dd><?= (float) $bo['max_raw'] ?></dd></div>
        </dl>
        <?php if (!empty($bo['scoring_guide'])) { ?>
            <h2>Hướng dẫn chấm</h2><p class="van-ban"><?= hienThi($bo['scoring_guide']) ?></p>
        <?php } ?>
        <?php if ($thanhPhan) { ?>
            <h2>Tiêu chí thành phần</h2>
            <div class="sheet"><table>
                <tr><th>Tiêu chí</th><th>Mô tả</th><th>Điểm tối đa</th></tr>
                <?php foreach ($thanhPhan as $muc) { ?>
                    <tr><td><?= hienThi($muc['name']) ?></td><td><?= hienThi($muc['description']) ?></td><td><?= (float) $muc['max_score'] ?></td></tr>
                <?php } ?>
            </table></div>
        <?php } ?>
    <?php } else { ?>
        <form method="post" id="rubric-editor" data-loi="<?= hienThi($loiBieuMau !== '' ? $viTriLoi : '') ?>">
            <?php maBaoVe(); ?>
            <fieldset class="criteria-fields">
                <legend>Thông tin bộ tiêu chí</legend>
                <div class="columns">
                    <label><?= $taoBanSao ? 'Mã bộ mới' : 'Mã bộ' ?><input id="ky-hieu" name="ky_hieu" value="<?= hienThi($bo['set_code']) ?>" maxlength="64" required></label>
                    <label>Tên bộ<input id="ten-bo" name="ten" value="<?= hienThi($bo['name']) ?>" maxlength="150" required></label>
                    <label>Điểm tối đa<input id="diem-toi-da" name="toi_da" type="number" min="0.01" step="0.01" value="<?= hienThi($bo['max_raw']) ?>" required></label>
                </div>
            </fieldset>
            <fieldset class="criteria-fields">
                <legend>Cách chấm</legend>
                <div class="rubric-modes">
                    <label><input type="radio" name="kieu_cham" id="kieu-cham" value="tong-the" <?= $kieuCham === 'tong-the' ? 'checked' : '' ?>> Chấm tổng thể</label>
                    <label><input type="radio" name="kieu_cham" value="chi-tiet" <?= $kieuCham === 'chi-tiet' ? 'checked' : '' ?>> Cộng điểm tiêu chí</label>
                    <label><input type="radio" name="kieu_cham" value="trung-binh" <?= $kieuCham === 'trung-binh' ? 'checked' : '' ?>> Trung bình tiêu chí</label>
                    <label><input type="radio" name="kieu_cham" value="theo-muc" <?= $kieuCham === 'theo-muc' ? 'checked' : '' ?>> Chấm theo mức</label>
                </div>
                <p id="rubric-mode-help"></p>
                <label>Hướng dẫn chấm<textarea id="huong-dan-cham" name="huong_dan_cham" maxlength="6000"
                    rows="4"><?= hienThi($bo['scoring_guide'] ?? '') ?></textarea></label>
                <div id="rubric-components">
                    <div id="criteria-rows">
                        <?php
                        if (!$thanhPhan) {
                            $thanhPhan[] = ['position' => 1, 'name' => '', 'description' => '', 'max_score' => ''];
                        }
                        foreach ($thanhPhan as $so => $muc) {
                            require __DIR__ . '/mot-tieu-chi.php';
                        }
                        ?>
                    </div>
                    <template id="criterion-template">
                        <?php $so = '__index__'; $muc = ['position' => '', 'name' => '', 'description' => '', 'max_score' => '']; require __DIR__ . '/mot-tieu-chi.php'; ?>
                    </template>
                    <div class="actions">
                        <button type="button" class="cancel" id="add-criterion">+ Thêm tiêu chí</button>
                        <p id="total-score" role="status"></p>
                    </div>
                    <p id="tong-diem" class="error" role="alert" tabindex="-1" <?= $viTriLoi === 'tong-diem' ? '' : 'hidden' ?>>
                        <?= $viTriLoi === 'tong-diem' ? hienThi($loiBieuMau) : '' ?>
                    </p>
                </div>
            </fieldset>
            <div class="actions">
                <?php if ($taoBanSao) { ?>
                    <button name="thao_tac" value="sao-chep">Lưu thành bộ mới</button>
                <?php } else { ?>
                    <button name="thao_tac" value="luu">Lưu bộ tiêu chí</button>
                    <?php if ($ma && !$daGanMacDinh) { nutXoa(); } ?>
                <?php } ?>
                <a class="nut cancel" href="?trang=tieu-chi<?= $taoBanSao ? '&amp;id=' . $maBoGoc : '' ?>">Hủy</a>
            </div>
        </form>
        <script src="templates/assets/js/tieu-chi.js" defer></script>
    <?php } ?>
</article>
