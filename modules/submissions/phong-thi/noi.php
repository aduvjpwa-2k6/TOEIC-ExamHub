<?php
$thuTuNoi = $trongPart;
if (!empty($xemTruocCauHoi)) {
    $thuTuNoi = $cau['thu_tu_noi_truoc'];
}
list($doc, $chuanBi, $noi) = mocNoi($part, $thuTuNoi);
?>
<div class="noi" data-id="<?php echo $maCau; ?>" data-doc="<?php echo $doc; ?>"
     data-chuan-bi="<?php echo $chuanBi; ?>" data-noi="<?php echo $noi; ?>"
     data-luu="<?php if ($cau['ban_ghi']) { echo '1'; } ?>">
    <svg viewBox="0 0 24 24"><rect x="9" y="2" width="6" height="13" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v4m-4 0h8"/></svg>
    <strong class="pha" role="status"><?php if ($cau['ban_ghi']) { echo 'Recording saved'; } else { echo 'Ready to speak'; } ?></strong>
    <p>
        <?php if ($doc) { echo 'Read ' . $doc . 's · '; } ?>
        Prepare <?php echo $chuanBi; ?>s · Speak <?php echo $noi; ?>s
    </p>
    <button type="button" class="chinh ghi" <?php if (!empty($xemTruocCauHoi)) { echo 'disabled'; } ?>>Start task</button>
    <button type="button" class="bo-ghi" hidden>Discard unsaved recording</button>
    <p class="tro-giup"><?php if (!empty($xemTruocCauHoi)) { ?>
        Bản xem trước không ghi âm.
    <?php } else { ?>
        Allow microphone access. Recording starts after preparation and stops automatically.
    <?php } ?></p>
</div>
