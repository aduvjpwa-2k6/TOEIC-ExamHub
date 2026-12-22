<?php
// Hàm có cả đáp án đúng để chấm. Chỉ đưa danh sách lựa chọn ra HTML.
$phuongAn = layPhuongAn($cau['question_id']);
$chiHienChu = $kyNang === 'listening' && $part <= 2;
?>
<div class="lua-chon <?php if ($chiHienChu) { echo 'chu'; } ?>">
    <?php foreach ($phuongAn['lua_chon'] as $chu => $noiDung) { ?>
        <label>
            <input type="radio" name="tra_loi[<?php echo $maCau; ?>]" value="<?php echo $chu; ?>"
                   <?php if ($cau['chosen_option'] === $chu) { echo 'checked'; } ?>>
            <b><?php echo $chu; ?></b>
            <?php if (!$chiHienChu) { ?><span><?php echo hienThi($noiDung); ?></span><?php } ?>
        </label>
    <?php } ?>
</div>
