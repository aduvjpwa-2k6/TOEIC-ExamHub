<?php
require_once __DIR__ . '/../../includes/de-thi.php';
$de = ['title' => ''];
$daDung = false;
$cauDaChon = [];
$thoiLuong = [];
$thuTu = [];
$cacKyNang = danhSach('SELECT * FROM skills ORDER BY id');
if ($ma > 0) {
    $de = motDong('SELECT * FROM tests WHERE id = ? AND created_by = ? FOR UPDATE', [$ma, $maNguoiDung]);
    kiemTra($de, 'Chỉ người soạn được sửa đề thi.');
    $daDung = motDong('SELECT id FROM session_tests WHERE test_id = ?', [$ma]);
    foreach (cacCauTrongDe($ma) as $cau) {
        $cauDaChon[$cau['question_id']] = $cau['criteria_set_id'];
        $thoiLuong[$cau['skill_id']] = $cau['limit_time'];
        $thuTu[$cau['question_id']] = count($thuTu) + 1;
    }
}
if ($guiBieuMau) {
    if ($thaoTac === 'sao-chep') {
        $ma = 0;
    }
    if ($ma > 0) {
        kiemTra(!$daDung, 'Đề đã gắn với ca. Hãy tạo đề khác.');
        goCauKhoiDe($ma);
    }
    if ($thaoTac === 'xoa') {
        thucHien('DELETE FROM tests WHERE id = ?', [$ma]);
        daLuu($trang, 'Đã xóa đề, giữ nguyên câu trong ngân hàng.');
    }
    $ten = batBuoc('ten', 'Tên đề', 200);
    if ($ma > 0) {
        thucHien('UPDATE tests SET title = ? WHERE id = ?', [$ten, $ma]);
    } else {
        $ma = themMoi('INSERT INTO tests (title, created_by, created_at) VALUES (?, ?, UTC_TIMESTAMP(3))', [$ten, $maNguoiDung]);
    }

    // Số thứ tự trên biểu mẫu quyết định thứ tự kỹ năng, phần, nhóm rồi đến câu.
    $sapXep = [];
    foreach (docMang($_POST, 'cau') as $maCau => $viTri) {
        if ($viTri !== '') {
            $viTri = soDuong($viTri);
            kiemTra(!isset($sapXep[$viTri]), 'Hai câu đang trùng thứ tự ' . $viTri);
            $sapXep[$viTri] = $maCau;
        }
    }
    kiemTra(isset($_POST['du_bieu_mau']), 'Biểu mẫu quá dài. Hãy tăng max_input_vars trong php.ini.');
    ksort($sapXep);
    $maKyNangVuaLuu = [];
    $maPhanVuaLuu = [];
    $maNhomVuaLuu = [];
    $thoiGian = docMang($_POST, 'giay');
    $boCham = docMang($_POST, 'bo');
    foreach ($sapXep as $viTri => $maCau) {
        $cau = motDong('SELECT question_group_id, part_id, skill_id, skill_code FROM questions
            JOIN question_groups ON question_group_id = question_groups.id
            JOIN parts ON parts.id = part_id JOIN skills ON skills.id = skill_id
            WHERE questions.id = ? FOR UPDATE', [$maCau]);
        kiemTra($cau, 'Không tìm thấy câu hỏi đã chọn.');
        $kyNang = $cau['skill_id'];
        $phan = $cau['part_id'];
        $nhom = $cau['question_group_id'];
        if (!isset($maKyNangVuaLuu[$kyNang])) {
            $soGiay = soDuong(docChu($thoiGian, $kyNang));
            $maKyNangVuaLuu[$kyNang] = themMoi('INSERT INTO test_skills (test_id, skill_id, position, limit_time)
                VALUES (?, ?, ?, ?)', [$ma, $kyNang, $viTri, $soGiay]);
        }
        if (!isset($maPhanVuaLuu[$phan])) {
            $maPhanVuaLuu[$phan] = themMoi('INSERT INTO test_sections (test_skill_id, part_id, position)
                VALUES (?, ?, ?)', [$maKyNangVuaLuu[$kyNang], $phan, $viTri]);
        }
        if (!isset($maNhomVuaLuu[$nhom])) {
            $maNhomVuaLuu[$nhom] = themMoi('INSERT INTO test_groups (test_section_id, question_group_id, position)
                VALUES (?, ?, ?)', [$maPhanVuaLuu[$phan], $nhom, $viTri]);
        }
        $maBo = null;
        if (!tracNghiem($cau['skill_code'])) {
            $maBo = (int) docChu($boCham, $maCau);
            kiemTra(motDong('SELECT id FROM criteria_sets WHERE id = ? FOR UPDATE', [$maBo]), 'Chọn bộ chấm cho câu ' . $maCau);
        }
        thucHien('INSERT INTO test_questions (group_id, question_id, position, criteria_set_id)
                  VALUES (?, ?, ?, ?)', [$maNhomVuaLuu[$nhom], $maCau, $viTri, $maBo]);
    }
    kiemTraDe($ma);
    daLuu($trang, 'Đã lưu đề thi.');
}

$danhSachDe = danhSach('SELECT * FROM tests WHERE created_by = ? ORDER BY id DESC', [$maNguoiDung]);
$cacBo = danhSach('SELECT * FROM criteria_sets');
$nganHang = danhSach('SELECT questions.id, question_text, question_group_id, part_number, skill_name, skill_code, passage_text
                      FROM questions JOIN question_groups ON question_group_id = question_groups.id
                      JOIN parts ON parts.id = part_id JOIN skills ON skills.id = skill_id
                      ORDER BY skill_id, part_number, question_group_id, questions.id');
require $thuMucGiaoDien . '/header.php';
?>
<article>
    <h2>Đề của tôi</h2>
    <a href="?trang=de-thi">Soạn đề mới</a>
    <?php foreach ($danhSachDe as $dong) { ?>
        <p><a href="?trang=de-thi&id=<?php echo $dong['id']; ?>"><?php echo hienThi($dong['title']); ?></a></p>
    <?php } ?>
</article>
<form method="post">
    <?php maBaoVe(); ?>
    <article>
        <label>Tên đề<input name="ten" value="<?php echo hienThi($de['title']); ?>" maxlength="200" required></label>
        <p>Chỉ những kỹ năng có câu được chọn mới xuất hiện trong đề.</p>
        <div class="columns">
        <?php foreach ($cacKyNang as $kyNang) {
            $soGiay = '';
            if (isset($thoiLuong[$kyNang['id']])) {
                $soGiay = $thoiLuong[$kyNang['id']];
            } ?>
            <label><?php echo $kyNang['skill_name']; ?> (giây)
                <input type="number" min="1" name="giay[<?php echo $kyNang['id']; ?>]" value="<?php echo $soGiay; ?>">
            </label>
        <?php } ?>
        </div>
    </article>
    <p>Nhập số thứ tự để chọn câu, để trống để bỏ qua. Các câu cùng kỹ năng, phần và nhóm luôn đi liền nhau theo lần xuất hiện đầu tiên.</p>
    <div class="sheet"><table>
        <tr><th>Thứ tự</th><th>Nhóm</th><th>Câu hỏi</th><th>Bộ chấm</th></tr>
        <?php foreach ($nganHang as $cau) {
            $maCau = $cau['id'];
            $viTri = '';
            if (isset($thuTu[$maCau])) {
                $viTri = $thuTu[$maCau];
            } ?>
            <tr>
                <td><input type="number" min="1" max="65535" name="cau[<?php echo $maCau; ?>]" value="<?php echo $viTri; ?>"></td>
                <td><?php echo $cau['skill_name']; ?> phần <?php echo $cau['part_number']; ?> · Nhóm <?php echo $cau['question_group_id']; ?></td>
                <td><?php echo $maCau; ?>. <?php echo hienThi($cau['question_text']); ?><p><?php echo hienThi(mb_substr((string) $cau['passage_text'], 0, 120)); ?></p></td>
                <td><?php if (tracNghiem($cau['skill_code'])) { echo 'Tự động'; } else { ?>
                    <select name="bo[<?php echo $maCau; ?>]"><option value="">Chọn bộ</option>
                    <?php foreach ($cacBo as $bo) { ?>
                        <option value="<?php echo $bo['id']; ?>" <?php if (isset($cauDaChon[$maCau]) && $cauDaChon[$maCau] == $bo['id']) { echo 'selected'; } ?>>
                            <?php echo hienThi($bo['name']); ?> (<?php echo $bo['max_raw']; ?>)
                        </option>
                    <?php } ?>
                    </select>
                <?php } ?></td>
            </tr>
        <?php } ?>
    </table></div>
    <input type="hidden" name="du_bieu_mau" value="1">
    <?php if (!$daDung) { ?>
        <button name="thao_tac" value="luu">Lưu đề thi</button>
        <?php if ($ma) { nutXoa(); } ?>
    <?php } else { ?><p>Đề đã gắn với ca thi. Mọi thay đổi cần lưu thành đề mới.</p><?php } ?>
    <?php if ($ma) { ?><button name="thao_tac" value="sao-chep">Lưu thành đề mới</button><?php } ?>
</form>
