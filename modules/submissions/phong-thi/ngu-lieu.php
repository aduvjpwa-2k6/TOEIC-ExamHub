<div class="the ben-trai">
    <div class="hang dau-the">
        <strong><?php echo $phamVi; ?></strong>
        <?php if (empty($xemTruocCauHoi)) { ?>
        <div>
            <button type="button" class="giam" aria-label="Smaller text">−</button>
            <button type="button" class="tang" aria-label="Larger text">+</button>
        </div>
        <?php } ?>
    </div>
    <div class="cuon tai-lieu">
        <?php if ($chiaGioViet && $part == 1) { ?>
            <p class="luu-y">Questions 1–5 share 8 minutes. Each email has 10 minutes. The essay has 30 minutes.</p>
        <?php } ?>
        <div class="chi-dan"><?php echo hienThi($dau['instruction']); ?></div>
        <?php if ($dau['image_url']) { ?>
            <?php if ($kyNang === 'reading' && (int) $part === 7) { ?>
                <a class="mo-tai-lieu" href="<?= hienThi($dau['image_url']) ?>" target="_blank" rel="noopener">Open reading material in a new tab</a>
                <img class="anh-tai-lieu-doc" loading="lazy" src="<?= hienThi($dau['image_url']) ?>" alt="Reading material for this question set">
            <?php } else { ?>
                <img loading="lazy" src="<?= hienThi($dau['image_url']) ?>" alt="<?= $part >= 3 && $kyNang === 'listening' ? 'Graphic for this listening set' : 'Question photograph' ?>">
            <?php } ?>
        <?php } ?>
        <?php if ($dau['audio_url'] && !empty($xemTruocCauHoi)) { ?>
            <audio controls preload="none" src="<?= hienThi($dau['audio_url']) ?>"></audio>
        <?php } elseif ($dau['audio_url']) { ?>
            <div class="am-thanh">
                <button type="button" class="phat" aria-label="Play audio"><svg viewBox="0 0 24 24"><path fill="currentColor" d="M7 4v16l12-8z"/></svg></button>
                <div><strong>Play recording</strong><progress value="0" max="1" aria-label="Playback"></progress></div>
                <span>00:00</span>
                <audio preload="none" src="<?php echo hienThi($dau['audio_url']); ?>"></audio>
            </div>
        <?php } ?>
        <?php
        // Một dòng --- tách hai văn bản trong cùng bộ câu hỏi Part 7.
        if ($dau['passage_text']) {
            $vanBan = str_replace("\r", "", $dau['passage_text']);
            $taiLieu = explode("\n---\n", $vanBan);
            foreach ($taiLieu as $i => $doan) { ?>
                <div class="van-ban">
                    <?php if (count($taiLieu) > 1) { ?>
                        <small>Document <?php echo $i + 1; ?> of <?php echo count($taiLieu); ?></small>
                    <?php } ?>
                    <div class="noi-dung"><?php echo hienThi($doan); ?></div>
                </div>
            <?php }
        } ?>
    </div>
</div>
