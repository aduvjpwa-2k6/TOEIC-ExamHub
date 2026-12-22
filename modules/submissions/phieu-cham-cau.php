<?php
$cacPhieu = $phieuTheoCau[$cau['id']] ?? [];
$phieu = $cacPhieu[0] ?? null;
$bo = motDong('SELECT * FROM criteria_sets WHERE id = ?', [$cau['criteria_set_id']]);
$cacMuc = [];
if ($bo && !$daCongBo) {
    $cacMuc = danhSach('SELECT * FROM criteria WHERE set_id = ? ORDER BY position', [$bo['id']]);
}
$diemCu = $phieu['raw_score'] ?? '';
$nhanXetCu = $phieu['comment'] ?? '';
$chiTietCu = [];
if ($phieu && $cacMuc) {
    $chiTietCu = $chiTietTheoPhieu[$phieu['id']] ?? [];
}
$giuDuLieu = !$daCongBo && $loiLuu !== '' && $maKyNangGui == $maKyNang && $maCauGui == $cau['id'];
if ($giuDuLieu) {
    $diemCu = docChu($_POST, 'diem_chung');
    $nhanXetCu = docChu($_POST, 'nhan_xet_cau');
    $diemDaNhap = docMang($_POST, 'diem');
    $nhanXetDaNhap = docMang($_POST, 'nhan_xet');
}
?>
<article class="grading-question" id="cau-<?= $cau['id'] ?>">
    <p class="grading-part"><?= hienThi($cau['ten_phan']) ?></p>
    <h3>Câu <?= $cau['so_cau'] ?><?php if ($cau['question_text']) { ?> · <?= hienThi($cau['question_text']) ?><?php } ?></h3>
    <?php hienNguLieu($cau); ?>
    <b>Bài của thí sinh</b>
    <?php hienBaiLam($cau); ?>
    <?php if ($giuDuLieu) { ?><p class="error"><?= hienThi($loiLuu) ?></p><?php } ?>
    <?php if ($phieu) { ?>
        <p><strong><?= hienThi($phieu['raw_score']) ?> điểm</strong> · <?= hienThi($phieu['full_name']) ?>
            · <?= gioVietNam($phieu['graded_at']) ?></p>
    <?php } ?>
    <?php if (!$bo) { ?>
        <p>Không tìm thấy bộ tiêu chí của câu.</p>
    <?php } elseif (!$daCongBo) { ?>
        <form method="post">
            <?php maBaoVe(); ?>
            <input type="hidden" name="ky_nang" value="<?= $maKyNang ?>">
            <input type="hidden" name="cau" value="<?= $cau['id'] ?>">
            <fieldset>
                <legend><?= hienThi($bo['name']) ?> · Tối đa <?= $bo['max_raw'] ?> điểm</legend>
                <?php if (!daTraLoi($cau)) { ?>
                    <p>Câu bỏ trống được ghi 0 điểm khi lưu phiếu.</p>
                <?php } elseif (!$cacMuc) { ?>
                    <label>Điểm câu<input type="number" name="diem_chung" min="0" max="<?= $bo['max_raw'] ?>"
                        step="0.01" value="<?= hienThi($diemCu) ?>" required></label>
                <?php } else {
                    foreach ($cacMuc as $muc) {
                        $maMuc = $muc['id'];
                        $diemMuc = $chiTietCu[$maMuc]['score'] ?? '';
                        $nhanXetMuc = $chiTietCu[$maMuc]['comment'] ?? '';
                        if ($giuDuLieu) {
                            $diemMuc = docChu($diemDaNhap, $maMuc);
                            $nhanXetMuc = docChu($nhanXetDaNhap, $maMuc);
                        }
                        ?>
                        <p><strong><?= hienThi($muc['name']) ?></strong> · <?= hienThi($muc['description']) ?></p>
                        <div class="columns">
                            <label>Điểm trên <?= $muc['max_score'] ?>
                                <input type="number" name="diem[<?= $maMuc ?>]" min="0" max="<?= $muc['max_score'] ?>"
                                    step="0.01" value="<?= hienThi($diemMuc) ?>" required>
                            </label>
                            <label>Nhận xét tiêu chí<input name="nhan_xet[<?= $maMuc ?>]" value="<?= hienThi($nhanXetMuc) ?>"></label>
                        </div>
                    <?php }
                } ?>
                <label>Nhận xét câu<textarea name="nhan_xet_cau"><?= hienThi($nhanXetCu) ?></textarea></label>
                <button name="thao_tac" value="cham"><?= $phieu ? 'Lưu lần chấm lại' : 'Lưu phiếu chấm' ?></button>
            </fieldset>
        </form>
    <?php } elseif ($phieu && $phieu['comment']) { ?>
        <p class="van-ban"><?= hienThi($phieu['comment']) ?></p>
    <?php } ?>
    <?php if ($cacPhieu) { ?>
        <details class="grading-history">
            <summary>Lịch sử chấm (<?= count($cacPhieu) ?>)</summary>
            <?php foreach ($cacPhieu as $viTriPhieu => $lanCham) { ?>
                <div>
                    <p><strong>Lần <?= count($cacPhieu) - $viTriPhieu ?> · <?= hienThi($lanCham['raw_score']) ?> điểm</strong>
                        · <?= hienThi($lanCham['full_name']) ?> · <?= gioVietNam($lanCham['graded_at']) ?></p>
                    <?php if ($lanCham['comment']) { ?><p class="van-ban"><?= hienThi($lanCham['comment']) ?></p><?php } ?>
                    <?php $chiTietLanCham = $chiTietTheoPhieu[$lanCham['id']] ?? [];
                    if ($chiTietLanCham) { ?>
                        <ul>
                            <?php foreach ($chiTietLanCham as $mucCham) { ?>
                                <li><?= hienThi($mucCham['name']) ?> · <?= hienThi($mucCham['score']) ?>/<?= hienThi($mucCham['max_score']) ?>
                                    <?php if ($mucCham['comment']) { ?> · <?= hienThi($mucCham['comment']) ?><?php } ?>
                                </li>
                            <?php } ?>
                        </ul>
                    <?php } ?>
                </div>
            <?php } ?>
        </details>
    <?php } ?>
</article>
