<?php $tienTo = 'muc[' . $so . ']'; ?>
<div class="rubric-component">
    <label>Thứ tự<input id="thu-tu-<?= $so ?>" type="number" min="1" max="65535" name="<?= $tienTo ?>[thu_tu]" value="<?= hienThi($muc['position']) ?>"></label>
    <label>Tên tiêu chí<input id="ten-tieu-chi-<?= $so ?>" name="<?= $tienTo ?>[ten]" maxlength="150" value="<?= hienThi($muc['name']) ?>"></label>
    <label>Điểm tối đa<input id="diem-tieu-chi-<?= $so ?>" type="number" min="0.01" max="99999.99" step="0.01" name="<?= $tienTo ?>[diem]" value="<?= hienThi($muc['max_score']) ?>"></label>
    <label class="rubric-description">Mô tả<textarea name="<?= $tienTo ?>[mo_ta]" rows="2"><?= hienThi($muc['description']) ?></textarea></label>
    <button type="button" class="cancel remove-criterion">Bỏ tiêu chí</button>
</div>
