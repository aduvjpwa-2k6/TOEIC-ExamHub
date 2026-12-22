<?php
$bo = ['set_code' => '', 'name' => '', 'max_raw' => 5];
$thanhPhan = [];
$daDung = false;
if ($ma > 0) {
    $bo = motDong('SELECT * FROM criteria_sets WHERE id = ? FOR UPDATE', [$ma]);
    kiemTra($bo, 'Không tìm thấy bộ tiêu chí.');
    $thanhPhan = danhSach('SELECT * FROM criteria WHERE set_id = ? ORDER BY position', [$ma]);
    $daDung = motDong('SELECT id FROM test_questions WHERE criteria_set_id = ?', [$ma])
        || motDong('SELECT id FROM attempt_item_grades WHERE criteria_set_id = ?', [$ma]);
}

if ($guiBieuMau) {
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

require $thuMucGiaoDien . '/header.php';
?>
<article>
    <h2>Tiêu chí cho câu Viết hoặc Nói</h2>
    <form method="post">
        <?php maBaoVe(); ?>
        <div class="columns">
            <label>Mã bộ<input name="ky_hieu" value="<?php echo hienThi($bo['set_code']); ?>" maxlength="64" required></label>
            <label>Tên bộ<input name="ten" value="<?php echo hienThi($bo['name']); ?>" maxlength="150" required></label>
            <label>Điểm tối đa<input type="number" name="toi_da" value="<?php echo $bo['max_raw']; ?>" step="0.01" min="0.01" required></label>
        </div>
        <p>Để trống các dòng bên dưới để chấm một điểm chung. Khi chấm chi tiết, tổng điểm các tiêu chí phải bằng điểm tối đa.</p>
        <div class="sheet"><table>
            <tr><th>Thứ tự</th><th>Tiêu chí</th><th>Mô tả</th><th>Điểm</th><th>Bỏ</th></tr>
            <?php for ($so = 1; $so <= 4; $so++) {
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
        <?php if (!$daDung) { ?>
            <button name="thao_tac" value="luu">Lưu bộ tiêu chí</button>
            <?php if ($ma) { nutXoa(); } ?>
        <?php } else { ?><p>Bộ này đã được sử dụng. Đặt mã khác để tạo bộ mới.</p><?php } ?>
        <?php if ($ma) { ?>
            <button name="thao_tac" value="sao-chep">Lưu thành bộ mới</button>
            <a href="?trang=tieu-chi">Hủy</a>
        <?php } ?>
    </form>
</article>
<div class="sheet"><table>
    <tr><th>Mã bộ</th><th>Tên bộ</th><th>Điểm tối đa</th></tr>
    <?php foreach (danhSach('SELECT * FROM criteria_sets ORDER BY id DESC') as $bo) { ?>
    <tr>
        <td><a href="?trang=tieu-chi&id=<?php echo $bo['id']; ?>"><?php echo hienThi($bo['set_code']); ?></a></td>
        <td><?php echo hienThi($bo['name']); ?></td><td><?php echo $bo['max_raw']; ?></td>
    </tr>
    <?php } ?>
</table></div>
