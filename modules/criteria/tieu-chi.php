<?php
$cotBoMacDinh = cauTrucNhom9() ? 'criteria_set_id' : 'default_criteria_set_id';
$bo = ['set_code' => '', 'name' => '', 'max_raw' => 5];
$thanhPhan = [];
$daDung = false;
$daGanMacDinh = false;
if ($ma > 0) {
    $bo = motDong('SELECT * FROM criteria_sets WHERE id = ? FOR UPDATE', [$ma]);
    kiemTra($bo, 'Không tìm thấy bộ tiêu chí.');
    $thanhPhan = danhSach('SELECT * FROM criteria WHERE set_id = ? ORDER BY position', [$ma]);
    $daDung = motDong('SELECT id FROM test_questions WHERE criteria_set_id = ?', [$ma])
        || motDong('SELECT id FROM attempt_item_grades WHERE criteria_set_id = ?', [$ma]);
    $daGanMacDinh = (bool) motDong("SELECT id FROM questions WHERE $cotBoMacDinh = ? LIMIT 1", [$ma]);
}

if ($guiBieuMau) {
    if ($thaoTac === 'xoa') {
        kiemTra($ma && !$daGanMacDinh, 'Bộ tiêu chí đang được gán mặc định cho câu hỏi. Hãy đổi bộ mặc định trước khi xóa.');
    }
    if ($thaoTac === 'sao-chep') {
        $ma = 0;
    }
    if ($ma > 0) {
        kiemTra(!$daDung, 'Bộ đã dùng. Hãy đặt mã khác và lưu thành bộ mới.');
        thucHien('DELETE FROM criteria WHERE set_id = ?', [$ma]);
    }
    if ($thaoTac === 'xoa') {
        thucHien('DELETE FROM criteria_sets WHERE id = ?', [$ma]);
        daLuu($trang, 'Đã xóa bộ tiêu chí.');
    }

    $kyHieu = batBuoc('ky_hieu', 'Mã bộ', 64);
    $ten = batBuoc('ten', 'Tên bộ', 150);
    $toiDa = phanTramDiem(docChu($_POST, 'toi_da'));
    kiemTra($toiDa > 0, 'Điểm tối đa phải lớn hơn 0.');
    kiemTra(!motDong('SELECT id FROM criteria_sets WHERE set_code = ? AND id <> ?', [$kyHieu, $ma]), 'Mã bộ đã tồn tại.');
    if ($ma > 0) {
        thucHien('UPDATE criteria_sets SET set_code = ?, name = ?, max_raw = ? WHERE id = ?', [$kyHieu, $ten, $toiDa / 100, $ma]);
    } else {
        $ma = themMoi('INSERT INTO criteria_sets (set_code, name, max_raw) VALUES (?, ?, ?)', [$kyHieu, $ten, $toiDa / 100]);
    }

    $tong = 0;
    $viTriDaDung = [];
    foreach (docMang($_POST, 'muc') as $muc) {
        if (isset($muc['bo'])) {
            continue;
        }
        $tenMuc = docChu($muc, 'ten');
        $diem = docChu($muc, 'diem');
        $moTa = docChu($muc, 'mo_ta');
        if ($tenMuc === '' && $diem === '' && $moTa === '') {
            continue;
        }
        $viTri = soDuong(docChu($muc, 'thu_tu'));
        kiemTra(!isset($viTriDaDung[$viTri]), 'Thứ tự tiêu chí bị trùng.');
        $viTriDaDung[$viTri] = true;
        $diemMuc = phanTramDiem($diem);
        kiemTra($tenMuc !== '' && mb_strlen($tenMuc) <= 150 && $diemMuc > 0, 'Cần tên tiêu chí và điểm dương.');
        $tong = $tong + $diemMuc;
        thucHien('INSERT INTO criteria (set_id, position, name, description, max_score) VALUES (?, ?, ?, ?, ?)',
                 [$ma, $viTri, $tenMuc, $moTa, $diemMuc / 100]);
    }
    kiemTra($tong === 0 || $tong === $toiDa, 'Tổng điểm tiêu chí phải bằng điểm tối đa của bộ.');
    daLuu($trang, 'Đã lưu bộ tiêu chí.');
}

if (!$ma && !$themMoi) {
    $nutThem = 'Thêm bộ tiêu chí';
    $cacBo = danhSach("SELECT b.*,
        (SELECT COUNT(*) FROM criteria WHERE set_id=b.id) so_muc,
        (SELECT GROUP_CONCAT(DISTINCT k.skill_name ORDER BY k.skill_name SEPARATOR ', ')
         FROM questions q
         JOIN question_groups n ON n.id=q.question_group_id JOIN parts p ON p.id=n.part_id
         JOIN skills k ON k.id=p.skill_id WHERE q.$cotBoMacDinh=b.id OR EXISTS (
            SELECT 1 FROM test_questions tq WHERE tq.question_id=q.id AND tq.criteria_set_id=b.id
         )) ky_nang,
        EXISTS(SELECT 1 FROM test_questions WHERE criteria_set_id=b.id) da_gan_de,
        EXISTS(SELECT 1 FROM attempt_item_grades WHERE criteria_set_id=b.id) da_cham
        FROM criteria_sets b ORDER BY b.id DESC");
    require $thuMucGiaoDien . '/header.php';
    ?>
    <p>Chọn bộ mặc định khi soạn câu Viết hoặc Nói trong <a href="?trang=cau-hoi">Ngân hàng câu hỏi</a>. Bạn có thể chọn bộ khác cho câu đó khi soạn đề.</p>
    <div class="sheet"><table>
    <tr><th>Tên</th><th>Kỹ năng</th><th>Số tiêu chí</th><th>Tổng điểm</th><th></th></tr>
    <?php foreach ($cacBo as $dong) { ?>
        <tr>
            <td><?= hienThi($dong['name']) ?><small><?= hienThi($dong['set_code']) ?></small></td>
            <td><?= hienThi($dong['ky_nang'] ?? 'Chưa gắn câu hỏi') ?></td>
            <td><?= $dong['so_muc'] ?: 'Chấm tổng thể' ?></td><td><?= (float)$dong['max_raw'] ?></td>
            <td><form class="actions" method="post" action="?trang=tieu-chi&id=<?= $dong['id'] ?>">
                <a href="?trang=tieu-chi&id=<?= $dong['id'] ?>"><?= $dong['da_gan_de'] || $dong['da_cham'] ? 'Xem / Sao chép' : 'Sửa' ?></a>
                <?php if (!$dong['ky_nang'] && !$dong['da_cham']) { maBaoVe(); nutXoa(); } ?>
            </form></td>
        </tr>
    <?php } ?>
    </table></div>
    <?php if (!$cacBo) { ?><p>Chưa có bộ tiêu chí.</p><?php }
    return;
}
$tieuDeTrang = !$ma ? 'Thêm bộ tiêu chí' : ($daDung ? 'Chi tiết bộ tiêu chí' : 'Sửa bộ tiêu chí');
require $thuMucGiaoDien . '/header.php';
?>
<article class="editor wide">
    <h2>Tiêu chí cho câu Viết hoặc Nói</h2>
    <form method="post">
        <?php maBaoVe(); ?>
        <div class="columns">
            <label>Mã bộ<input name="ky_hieu" value="<?php echo hienThi($bo['set_code']); ?>" maxlength="64" required></label>
            <label>Tên bộ<input name="ten" value="<?php echo hienThi($bo['name']); ?>" maxlength="150" required></label>
            <label>Điểm tối đa<input type="number" name="toi_da" value="<?php echo $bo['max_raw']; ?>" step="0.01" min="0.01" required></label>
        </div>
        <p>Để trống các dòng bên dưới để chấm một điểm chung. Khi chấm chi tiết, tổng điểm các tiêu chí phải bằng điểm tối đa.</p>
        <div class="sheet"><table id="criteria-rows">
            <tr><th>Thứ tự</th><th>Tiêu chí</th><th>Mô tả</th><th>Điểm</th><th>Bỏ</th></tr>
            <?php if (!$thanhPhan) {
                $thanhPhan[] = ['position' => count($thanhPhan) + 1, 'name' => '', 'description' => '', 'max_score' => ''];
            }
            foreach ($thanhPhan as $so => $muc) { ?>
                <tr>
                    <td><input type="number" min="1" name="muc[<?php echo $so; ?>][thu_tu]" value="<?php echo $muc['position']; ?>"></td>
                    <td><input name="muc[<?php echo $so; ?>][ten]" value="<?php echo hienThi($muc['name']); ?>"></td>
                    <td><input name="muc[<?php echo $so; ?>][mo_ta]" value="<?php echo hienThi($muc['description']); ?>"></td>
                    <td><input type="number" min="0.01" step="0.01" name="muc[<?php echo $so; ?>][diem]" value="<?php echo $muc['max_score']; ?>"></td>
                    <td><input type="checkbox" name="muc[<?php echo $so; ?>][bo]"></td>
                </tr>
            <?php } ?>
        </table></div>
        <button type="button" class="cancel" id="add-criterion">+ Thêm tiêu chí</button>
        <p id="total-score" aria-live="polite"></p>
        <?php if (!$daDung) { ?>
            <button name="thao_tac" value="luu">Lưu bộ tiêu chí</button>
            <?php if ($ma && !$daGanMacDinh) { nutXoa(); } ?>
        <?php } else { ?><p>Bộ này đã được sử dụng. Đặt mã khác để tạo bộ mới.</p><?php } ?>
        <?php if ($ma) { ?>
            <button name="thao_tac" value="sao-chep">Lưu thành bộ mới</button>
        <?php } ?>
        <a class="nut cancel" href="?trang=tieu-chi">Hủy</a>
    </form>
</article>
<script>
    const rows = document.getElementById('criteria-rows');
    function displayTotal() {
        let total = 0;
        for (const row of Array.from(rows.rows).slice(1)) {
            if (!row.querySelector('[type=checkbox]').checked) {
                total += Math.round(Number(row.querySelector('[name$="[diem]"]').value) * 100);
            }
        }
        document.getElementById('total-score').textContent = 'Tổng điểm các tiêu chí: ' + total / 100;
    }
    document.getElementById('add-criterion').onclick = () => {
        const index = rows.rows.length - 1;
        const next = rows.rows[index].cloneNode(true);
        const positions = Array.from(rows.querySelectorAll('[name$="[thu_tu]"]'), field => Number(field.value));
        for (const field of next.querySelectorAll('input')) {
            field.name = field.name.replace(/^muc\[\d+\]/, 'muc[' + index + ']');
            if (field.type === 'checkbox') field.checked = false;
            else field.value = field.name.endsWith('[thu_tu]') ? Math.max(...positions) + 1 : '';
        }
        rows.tBodies[0].append(next);
        next.querySelector('[name$="[ten]"]').focus();
    };
    rows.addEventListener('input', displayTotal);
    displayTotal();
</script>
