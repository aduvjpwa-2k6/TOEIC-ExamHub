<?php
$tu = 0;
$den = $phan['limit_time'];
if ($chiaGioViet) {
    list($tu, $den) = mocViet($so);
}
?>
<div class="viet" data-tu="<?php echo $tu; ?>" data-den="<?php echo $den; ?>">
    <div class="hang">
        <strong>Your response</strong>
        <span class="gio-viet"></span>
    </div>
    <textarea name="tra_loi[<?php echo $maCau; ?>]" aria-label="Response to question <?php echo $so; ?>"
              maxlength="15000" spellcheck="false" autocorrect="off" autocomplete="off"
              placeholder="Start typing here…"><?php echo hienThi($cau['text_answer']); ?></textarea>
    <div class="hang">
        <span class="so-tu"></span>
        <?php if ($part == 3) { ?><span>Target · 300+ words</span><?php } ?>
    </div>
</div>
