<?php
$chiXemNoi = !empty($xemTruocCauHoi);
$thuTuNoi = $trongPart;
if ($chiXemNoi) {
    $thuTuNoi = $cau['thu_tu_noi_truoc'];
}
list($doc, $chuanBi, $noi) = mocNoi($part, $thuTuNoi);
$daLuuGhiAm = !$chiXemNoi && $cau['ban_ghi'] !== null;
$daMoGhiAm = !$chiXemNoi && (bool) $cau['co_dong_tra_loi'];
?>
<div class="noi" data-id="<?php echo $maCau; ?>" data-doc="<?php echo $doc; ?>"
     data-chuan-bi="<?php echo $chuanBi; ?>" data-noi="<?php echo $noi; ?>"
     data-luu="<?php echo (int) $daLuuGhiAm; ?>" data-da-bat-dau="<?php echo (int) $daMoGhiAm; ?>"
     data-luot="<?php if (!$chiXemNoi && !$daMoGhiAm) { echo bin2hex(random_bytes(16)); } ?>">
    <svg viewBox="0 0 24 24"><rect x="9" y="2" width="6" height="13" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v4m-4 0h8"/></svg>
    <strong class="pha" role="status"><?php echo $daLuuGhiAm ? 'Recording saved' : ($daMoGhiAm ? 'Recording attempt used' : 'Ready to speak'); ?></strong>
    <p>
        <?php if ($doc) { echo 'Read ' . $doc . 's · '; } ?>
        Prepare <?php echo $chuanBi; ?>s · Speak <?php echo $noi; ?>s
    </p>
    <button type="button" class="chinh ghi" <?php if ($daMoGhiAm) { echo 'hidden disabled'; } elseif ($chiXemNoi) { echo 'disabled'; } ?>>Start task</button>
    <button type="button" class="bo-ghi" hidden>Discard unsaved recording</button>
    <p class="tro-giup"><?php if ($chiXemNoi) { ?>
        Bản xem trước không ghi âm.
    <?php } elseif ($daMoGhiAm) { ?>
        You can move to the next question.
    <?php } else { ?>
        Allow microphone access. You have one recording attempt per question.
    <?php } ?></p>
</div>
