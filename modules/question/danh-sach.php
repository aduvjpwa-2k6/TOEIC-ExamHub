<?php
$cacKyNang = danhSach('SELECT id, skill_code FROM skills ORDER BY id');
$cacPart = danhSach('SELECT id, skill_id, part_number, instruction FROM parts ORDER BY skill_id, part_number');
$phamViKyNang = $phan ? $phan['skill_id'] : $locKyNang;
$tu = '%' . $tuKhoa . '%';
$danhSachNhom = danhSach("$chonNhom
    WHERE (?=0 OR k.id=?) AND (?=0 OR p.id=?)
      AND EXISTS (SELECT 1 FROM questions q WHERE q.question_group_id=g.id
          AND (?='' OR q.id=? OR q.question_text LIKE ? OR g.passage_text LIKE ?))
    ORDER BY g.id DESC LIMIT 11 OFFSET ?",
    [$phamViKyNang, $phamViKyNang, $locPhan, $locPhan, $tuKhoa, (int) $tuKhoa, $tu, $tu, ($soTrang - 1) * 10]);
$tieuDeTrang = $phan ? tenKyNang($phan['skill_code']) . ' · Part ' . $phan['part_number'] . ' · ' . $phan['instruction'] : 'Ngân hàng câu hỏi';
require $thuMucGiaoDien . '/header.php';
?>
<?php if (!$phan) { require __DIR__ . '/chon-phan.php'; } else { ?>
    <p><a href="?trang=cau-hoi&amp;ky_nang=<?= $phamViKyNang ?>">← Các Part của <?= hienThi(tenKyNang($phan['skill_code'])) ?></a></p>
    <p><a class="nut" href="?trang=<?= hienThi($kho) ?>&amp;che_do=them">
        <?= soCauTrongNhom($phan) === null ? '+ Tạo câu hỏi' : '+ Tạo nhóm câu hỏi' ?>
    </a></p>
<?php } ?>
<h2>Danh sách câu hỏi</h2>
<form method="get" class="filters" id="question-search">
    <input type="hidden" name="trang" value="cau-hoi">
    <label>Từ khóa<input type="search" name="tu_khoa" value="<?= hienThi($tuKhoa) ?>" placeholder="Mã hoặc nội dung…"></label>
    <label>Kỹ năng
        <select name="ky_nang">
            <option value="0">Tất cả kỹ năng</option>
            <?php foreach ($cacKyNang as $item) { ?>
                <option value="<?= $item['id'] ?>" <?= $item['id'] == $phamViKyNang ? 'selected' : '' ?>><?= hienThi(tenKyNang($item['skill_code'])) ?></option>
            <?php } ?>
        </select>
    </label>
    <label>Part / Dạng bài
        <select name="phan">
            <option value="0">Tất cả Part</option>
            <?php foreach ($cacPart as $item) { ?>
                <option data-skill="<?= $item['skill_id'] ?>" value="<?= $item['id'] ?>" <?= $item['id'] == $locPhan ? 'selected' : '' ?>>
                    Part <?= $item['part_number'] ?> · <?= hienThi($item['instruction']) ?>
                </option>
            <?php } ?>
        </select>
    </label>
    <button>Tìm câu hỏi</button>
    <a href="?trang=cau-hoi">Đặt lại</a>
</form>
<script src="templates/assets/js/loc-cau.js" defer></script>
<?php if (!$danhSachNhom) { ?><p>Không tìm thấy câu hỏi phù hợp.</p><?php } ?>
<div class="bank-results">
<?php foreach (array_slice($danhSachNhom, 0, 10) as $muc) {
    $cacCauMuc = danhSach("SELECT q.id, q.question_text, q.created_by, b.name AS ten_bo FROM questions q
        LEFT JOIN criteria_sets b ON b.id=q.$cotBo WHERE q.question_group_id=? ORDER BY q.id", [$muc['id']]);
    $laNhom = soCauTrongNhom($muc) !== null;
    ?>
    <article class="bank-result">
        <p><?= hienThi(tenKyNang($muc['skill_code'])) ?> · Part <?= $muc['part_number'] ?> · <?= hienThi($muc['ten_part']) ?></p>
        <?php if ($laNhom) { ?>
            <h3><a href="?trang=<?= hienThi($kho) ?>&amp;nhom=<?= $muc['id'] ?>">Nhóm <?= $muc['id'] ?> · <?= count($cacCauMuc) ?> câu</a></h3>
        <?php } ?>
        <?php if ($muc['audio_url'] || $muc['image_url'] || $muc['passage_text'] || $muc['instruction']) { ?>
            <details><summary><?= $laNhom ? 'Xem ngữ liệu chung' : 'Xem ngữ liệu' ?></summary><?php hienNguLieu($muc); ?></details>
        <?php } ?>
        <ul>
            <?php foreach ($cacCauMuc as $dong) {
                $khop = $tuKhoa !== '' && ((string) $dong['id'] === $tuKhoa || mb_stripos((string) $dong['question_text'], $tuKhoa) !== false);
                ?>
                <li>
                    <a href="?trang=<?= hienThi($kho) ?>&amp;id=<?= $dong['id'] ?>">
                        #<?= $dong['id'] ?> · <?= hienThi(mb_strimwidth($dong['question_text'] ?: 'Nghe đoạn ghi âm', 0, 140, '…')) ?>
                    </a>
                    <?php if ($khop) { ?><small>Khớp tìm kiếm</small><?php } ?>
                    <?php if (!tracNghiem($muc['skill_code'])) { ?><small><?= hienThi($dong['ten_bo'] ?? 'Chưa gán tiêu chí') ?></small><?php } ?>
                </li>
            <?php } ?>
        </ul>
        <?php foreach ($cacCauMuc as $dong) { ?>
            <a class="nut cancel" href="?trang=<?= hienThi($kho) ?>&amp;che_do=xem-truoc&amp;id=<?= $dong['id'] ?>">Xem trước</a>
            <?php if ($laNhom) { break; } ?>
        <?php } ?>
    </article>
<?php } ?>
</div>
<?php if ($danhSachNhom || $soTrang > 1) { ?>
    <nav class="actions" aria-label="Trang kết quả">
        <?php if ($soTrang > 1) { ?><a href="?trang=cau-hoi&amp;<?= hienThi(http_build_query(array_replace($locKho, ['so_trang' => $soTrang - 1]))) ?>">Trang trước</a><?php } ?>
        <span>Trang <?= $soTrang ?></span>
        <?php if (count($danhSachNhom) > 10) { ?><a href="?trang=cau-hoi&amp;<?= hienThi(http_build_query(array_replace($locKho, ['so_trang' => $soTrang + 1]))) ?>">Trang sau</a><?php } ?>
    </nav>
<?php } ?>
