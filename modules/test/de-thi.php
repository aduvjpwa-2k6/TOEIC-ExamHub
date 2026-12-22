<?php
require_once __DIR__ . '/../../includes/de-thi.php';
$de = ['title' => ''];
$daDung = false;
if (!$guiBieuMau && !$ma && !$themMoi) {
    require __DIR__ . '/ngan-hang.php';
    return;
}
$cauDaChon = [];
$thoiLuong = [];

$cacKyNang = danhSach('SELECT * FROM skills ORDER BY id');
if ($ma > 0) {
    $de = motDong('SELECT * FROM tests WHERE id = ? AND created_by = ? FOR UPDATE', [$ma, $maNguoiDung]);
    kiemTra($de, 'Chỉ người soạn được sửa đề thi.');
    $daDung = motDong('SELECT id FROM session_tests WHERE test_id = ?', [$ma]);
    foreach (cacCauTrongDe($ma) as $cau) {
        $cauDaChon[] = array_intersect_key($cau, array_flip([
            'question_id', 'question_group_id', 'question_text', 'skill_name', 'skill_code',
            'part_number', 'criteria_set_id', 'image_url', 'audio_url'
        ]));
        $thoiLuong[$cau['skill_id']] = $cau['limit_time'];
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
    $cotBoMacDinh = cauTrucNhom9() ? 'criteria_set_id' : 'default_criteria_set_id';
    foreach ($sapXep as $viTri => $maCau) {
        $cau = motDong("SELECT question_group_id, part_id, skill_id, skill_code, questions.$cotBoMacDinh AS bo_mac_dinh FROM questions
            JOIN question_groups ON question_group_id = question_groups.id
            JOIN parts ON parts.id = part_id JOIN skills ON skills.id = skill_id
            WHERE questions.id = ? FOR UPDATE", [$maCau]);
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
            $maBo = (int) (docChu($boCham, $maCau) ?: $cau['bo_mac_dinh']);
            kiemTra(motDong('SELECT id FROM criteria_sets WHERE id = ? FOR UPDATE', [$maBo]), 'Chọn bộ chấm cho câu ' . $maCau);
        }
        thucHien('INSERT INTO test_questions (group_id, question_id, position, criteria_set_id)
                  VALUES (?, ?, ?, ?)', [$maNhomVuaLuu[$nhom], $maCau, $viTri, $maBo]);
    }
    kiemTraDe($ma);
    daLuu($trang, 'Đã lưu đề thi.');
}

$tieuDeTrang = $ma ? ($daDung ? 'Chi tiết đề thi' : 'Sửa đề thi') : 'Thêm đề thi';
$cacBo = danhSach('SELECT id, name, max_raw FROM criteria_sets ORDER BY name');
$cacPhan = danhSach('SELECT skill_id, part_number FROM parts ORDER BY part_number');
require $thuMucGiaoDien . '/header.php';
?>
<form method="post" id="test-editor">
    <?php maBaoVe(); ?>
    <article>
        <label>Tên đề<input name="ten" value="<?php echo hienThi($de['title']); ?>" maxlength="200" required></label>
        <h2>Thêm câu hỏi theo kỹ năng</h2>
        <div class="columns">
        <?php
        $macDinh = ['listening' => 2700, 'reading' => 4500, 'writing' => 3600, 'speaking' => 1200];
        foreach ($cacKyNang as $kyNang) {
            $soGiay = $thoiLuong[$kyNang['id']] ?? $macDinh[$kyNang['skill_code']] ?? '';
            ?>
            <div>
                <label for="time-<?= $kyNang['id'] ?>"><?= hienThi($kyNang['skill_name']) ?> (giây)</label>
                <input id="time-<?= $kyNang['id'] ?>" type="number" min="1" name="giay[<?= $kyNang['id'] ?>]" value="<?= $soGiay ?>">
                <button type="button" class="cancel" data-pick-skill="<?= $kyNang['id'] ?>">+ Câu <?= hienThi($kyNang['skill_name']) ?></button>
            </div>
        <?php } ?>
        </div>
    </article>
    <div class="gv-heading">
        <h2 id="chosen-count" aria-live="polite">Câu hỏi đã chọn</h2>
        <button type="button" id="open-rubrics" hidden>Gán bộ tiêu chí</button>
    </div>
    <p>Các câu cùng kỹ năng, phần và nhóm được xếp liền nhau theo lần xuất hiện đầu tiên.</p>
    <div id="chosen"></div>
    <div id="chosen-pages" class="actions"></div>
    <div id="fields"></div>
    <noscript>Hãy bật JavaScript để chọn và lưu câu hỏi.</noscript>
    <?php if (!$daDung) { ?>
        <button name="thao_tac" value="luu">Lưu đề thi</button>
        <?php if ($ma) { nutXoa(); } ?>
    <?php } else { ?><p>Đề đã gắn với ca thi. Mọi thay đổi cần lưu thành đề mới.</p><?php } ?>
    <?php if ($ma) { ?><button name="thao_tac" value="sao-chep">Lưu thành đề mới</button><?php } ?>
    <a class="nut cancel" href="?trang=de-thi">Hủy</a>
</form>
<dialog id="picker" aria-labelledby="picker-heading">
    <div class="gv-heading">
        <div>
            <h2 id="picker-heading">Chọn câu hỏi</h2>
            <small id="picker-count" aria-live="polite"></small>
        </div>
        <button type="button" class="cancel dialog-close" id="close-picker" aria-label="Đóng hộp chọn câu hỏi">×</button>
    </div>
    <form id="search" class="filters">
        <label>Từ khóa<input type="search" name="q" placeholder="Mã câu, nội dung, ngữ liệu"></label>
        <input type="hidden" name="skill">
        <label>Phần<select name="part"><option value="">Tất cả</option>
        </select></label>
        <button>Tìm kiếm</button>
    </form>
    <div id="results" aria-live="polite"></div>
    <div id="result-pages" class="actions"></div>
</dialog>
<dialog id="rubrics" aria-labelledby="rubrics-heading">
    <div class="gv-heading">
        <h2 id="rubrics-heading">Gán bộ tiêu chí cho câu hỏi</h2>
        <button type="button" class="cancel dialog-close" id="close-rubrics" aria-label="Đóng hộp gán bộ tiêu chí">×</button>
    </div>
    <p id="rubrics-summary" aria-live="polite"></p>
    <div id="rubrics-list"></div>
    <p>Nếu chưa có bộ phù hợp, hãy tạo bộ mới rồi quay lại tải danh sách.</p>
    <div class="actions">
        <button type="button" id="apply-rubrics" disabled>Áp dụng</button>
        <a class="nut cancel" target="_blank" rel="noopener" href="?trang=tieu-chi&amp;che_do=them">Tạo bộ tiêu chí (tab mới)</a>
        <button type="button" class="cancel" id="reload-rubrics">Tải lại bộ tiêu chí</button>
    </div>
    <p role="status" id="rubrics-status" hidden></p>
</dialog>
<script type="application/json" id="test-data"><?= json_encode([$cauDaChon, $cacBo, array_column($cacKyNang, 'skill_name', 'id'), $cacPhan], JSON_HEX_TAG) ?></script>
<script src="templates/assets/js/soan-de.js" defer></script>
