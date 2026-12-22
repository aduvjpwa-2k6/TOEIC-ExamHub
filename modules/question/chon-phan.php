<?php
if ($locKyNang) {
    $cacMuc = [];
    foreach ($cacPart as $muc) {
        if ((int) $muc['skill_id'] === $locKyNang) {
            $cacMuc[] = $muc;
        }
    }
    kiemTra($cacMuc, 'Không tìm thấy kỹ năng này.');
} else {
    $cacMuc = $cacKyNang;
}
?>
<?php if ($locKyNang) { ?><p><a href="?trang=cau-hoi">← Tất cả kỹ năng</a></p><?php } ?>
<div class="bank-categories">
    <?php foreach ($cacMuc as $muc) { ?>
        <article>
            <?php if ($locKyNang) { ?>
                <h2><a href="?trang=cau-hoi&amp;phan=<?= $muc['id'] ?>">Part <?= $muc['part_number'] ?> · <?= hienThi($muc['instruction']) ?></a></h2>
            <?php } else { ?>
                <h2><a href="?trang=cau-hoi&amp;ky_nang=<?= $muc['id'] ?>">Kỹ năng <?= hienThi(tenKyNang($muc['skill_code'])) ?></a></h2>
            <?php } ?>
        </article>
    <?php } ?>
</div>
