<?php
$kyNang = $locKyNang ? motDong('SELECT id, skill_name FROM skills WHERE id = ?', [$locKyNang]) : null;
kiemTra(!$locKyNang || $kyNang, 'Không tìm thấy kỹ năng này.');
if ($kyNang) {
    $tieuDeTrang = 'Chọn Part · ' . $kyNang['skill_name'];
    $mucNganHang = danhSach('SELECT p.id, p.part_number, p.instruction,
        (SELECT COUNT(*) FROM question_groups g JOIN questions q ON q.question_group_id = g.id
         WHERE g.part_id = p.id) so_cau
        FROM parts p WHERE p.skill_id = ? ORDER BY p.part_number', [$locKyNang]);
} else {
    $mucNganHang = danhSach('SELECT k.id, k.skill_name,
        (SELECT COUNT(*) FROM parts WHERE skill_id = k.id) so_phan
        FROM skills k ORDER BY k.id');
}
require $thuMucGiaoDien . '/header.php';
?>
<?php if ($kyNang) { ?><p><a href="?trang=cau-hoi">← Chọn kỹ năng</a></p><?php } ?>
<div class="columns">
    <?php foreach ($mucNganHang as $muc) { ?>
        <article>
            <?php if ($kyNang) { ?>
                <h2><a href="?trang=cau-hoi&amp;phan=<?= $muc['id'] ?>">Part <?= $muc['part_number'] ?></a></h2>
                <p><?= $muc['so_cau'] ?> câu hỏi</p>
                <?php if ($muc['instruction']) { ?><p><?= hienThi($muc['instruction']) ?></p><?php } ?>
            <?php } else { ?>
                <h2><a href="?trang=cau-hoi&amp;ky_nang=<?= $muc['id'] ?>"><?= hienThi($muc['skill_name']) ?></a></h2>
                <p><?= $muc['so_phan'] ?> Part</p>
            <?php } ?>
        </article>
    <?php } ?>
</div>
