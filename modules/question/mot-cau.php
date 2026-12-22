<?php
$prefix = 'cau[' . $i . ']';
$phuongAn = !empty($dong['id']) && $truong['lua_chon'] ? layPhuongAn($dong['id']) : ['lua_chon' => [], 'dap_an' => ''];
?>
<fieldset class="bank-question" <?= !$choLuu && !$choSaoChep && !($cauDaDung && $coQuyen && !$truong['lua_chon']) ? 'disabled' : '' ?>>
    <legend><?= $taoNhom ? (is_int($i) ? 'Câu ' . ($i + 1) : 'Câu mới') : 'Nội dung câu hỏi' ?></legend>
    <label>Câu hỏi<textarea name="<?= $prefix ?>[noi_dung]" <?= $truong['am_thanh'] ? '' : 'required' ?>><?= hienThi($dong['question_text'] ?? '') ?></textarea></label>
    <details<?= !empty($dong['explanation']) ? ' open' : '' ?>>
        <summary>Lời giải (không bắt buộc)</summary>
        <label>Nội dung lời giải<textarea name="<?= $prefix ?>[loi_giai]"><?= hienThi($dong['explanation'] ?? '') ?></textarea></label>
    </details>
    <?php if ($truong['lua_chon']) { ?>
        <?php if ($truong['am_thanh']) { ?><p>Có thể để trống nội dung phương án được đọc trong audio.</p><?php } ?>
        <div class="columns">
            <?php foreach ($truong['lua_chon'] as $chu) { ?>
                <label>Phương án <?= $chu ?>
                    <input name="<?= $prefix ?>[<?= $chu ?>]" value="<?= hienThi($phuongAn['lua_chon'][$chu] ?? '') ?>" <?= $truong['am_thanh'] ? '' : 'required' ?>>
                </label>
            <?php } ?>
        </div>
        <label>Đáp án đúng
            <select name="<?= $prefix ?>[dap_an]" required>
                <option value="">Chọn đáp án</option>
                <?php foreach ($truong['lua_chon'] as $chu) { ?>
                    <option value="<?= $chu ?>" <?= $phuongAn['dap_an'] === $chu ? 'selected' : '' ?>><?= $chu ?></option>
                <?php } ?>
            </select>
        </label>
    <?php } else { ?>
        <label>Bộ tiêu chí mặc định
            <select class="question-rubric" name="<?= $prefix ?>[bo_tieu_chi]" required>
                <option value="">Chọn bộ tiêu chí</option>
                <?php foreach ($cacBo as $bo) { ?>
                    <option value="<?= $bo['id'] ?>" <?= $bo['id'] == ($dong['bo_mac_dinh'] ?? null) ? 'selected' : '' ?>>
                        <?= hienThi($bo['name']) ?> · <?= $bo['max_raw'] ?> điểm
                    </option>
                <?php } ?>
            </select>
        </label>
    <?php } ?>
</fieldset>
