<?php
require_once __DIR__ . '/../../includes/de-thi.php';
require_once __DIR__ . '/../../includes/toeic.php';
require_once __DIR__ . '/../../includes/quy-doi-diem.php';
if (!$guiBieuMau && docChu($_GET, 'boc_de') === '1') {
    require __DIR__ . '/boc-de.php';
    return;
}
$de = ['title' => ''];
$mauHienTai = '';
$daDung = false;
$cheDo = docChu($_GET, 'che_do');
$trangKho = 'de-thi&' . http_build_query([
    'ky_nang' => (int) docChu($_GET, 'ky_nang'),
    'tu_khoa' => docChu($_GET, 'tu_khoa'),
]);
$duongDanGoc = $trangKho . '&id=' . $ma;
$taoBanSao = $ma > 0 && in_array($cheDo, ['sao-chep', 'tao-theo-mau'], true);
$tenDeGoc = '';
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
    $cacCauDaLuu = cacCauTrongDe($ma);
    foreach (kyNangTheoMau() as $maMau => $kyNangCuaMau) {
        if (loiCauTrucMau($cacCauDaLuu, $maMau) === '') {
            $mauHienTai = $maMau;
            break;
        }
    }
    foreach ($cacCauDaLuu as $cau) {
        $cau['la_nhom'] = soCauTrongNhom($cau) !== null;
        $cauDaChon[] = array_intersect_key($cau, array_flip([
            'question_id', 'question_group_id', 'question_text', 'skill_name', 'skill_code',
            'part_number', 'criteria_set_id', 'image_url', 'audio_url', 'passage', 'la_nhom'
        ]));
        $thoiLuong[$cau['skill_id']] = $cau['limit_time'];
    }
}
if ($taoBanSao) {
    $tenDeGoc = $de['title'];
    kiemTra($mauHienTai !== '' || $cheDo === 'tao-theo-mau', 'Hãy dùng Tạo đề theo mẫu TOEIC cho đề ngắn.');
    if ($cheDo === 'tao-theo-mau') {
        $cauDaChon = [];
        $thoiLuong = [];
        $mauHienTai = '';
        $de['title'] = mb_substr($tenDeGoc . ' · TOEIC', 0, 200);
    } else {
        $de['title'] = mb_substr('Bản sao · ' . $tenDeGoc, 0, 200);
    }
}
$chiXem = $daDung && !$taoBanSao;
if ($guiBieuMau) {
    if ($taoBanSao) {
        kiemTra($thaoTac === 'sao-chep', 'Biểu mẫu này chỉ dùng để lưu thành đề mới.');
    }
    $mauGui = docChu($_POST, 'mau_de');
    $kiemTraTheoMau = !$ma || $thaoTac === 'sao-chep' || $mauHienTai !== '' || $mauGui !== '';
    if ($thaoTac !== 'xoa' && $kiemTraTheoMau) {
        $cacMau = kyNangTheoMau();
        kiemTra(isset($cacMau[$mauGui]), 'Hãy chọn và tạo đề theo một mẫu TOEIC.');
    }
    if ($thaoTac === 'sao-chep') {
        $ma = 0;
    }
    if ($ma > 0) {
        kiemTra(!$daDung, 'Đề đã gắn với ca. Hãy tạo đề khác.');
        goCauKhoiDe($ma);
    }
    if ($thaoTac === 'xoa') {
        thucHien('DELETE FROM tests WHERE id = ?', [$ma]);
        daLuu($trangKho, 'Đã xóa đề, giữ nguyên câu trong ngân hàng.');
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
            kiemTra(timBoTieuChiDeGan($maBo), 'Chọn bộ chấm cho câu ' . $maCau);
        }
        thucHien('INSERT INTO test_questions (group_id, question_id, position, criteria_set_id)
                  VALUES (?, ?, ?, ?)', [$maNhomVuaLuu[$nhom], $maCau, $viTri, $maBo]);
    }
    if ($kiemTraTheoMau) {
        $cacCau = cacCauTrongDe($ma);
        $loi = loiCauTrucMau($cacCau, $mauGui);
        kiemTra($loi === '', $loi);
        $cacNhomDaKiem = [];
        foreach ($cacCau as $cau) {
            $maNhom = $cau['question_group_id'];
            if (!isset($cacNhomDaKiem[$maNhom])) {
                $demKho = motDong('SELECT COUNT(*) AS so_cau FROM questions WHERE question_group_id=?', [$maNhom]);
                $demDe = motDong('SELECT COUNT(*) AS so_cau FROM test_questions WHERE group_id=(SELECT group_id FROM test_questions WHERE id=?)', [$cau['id']]);
                kiemTra((int) $demKho['so_cau'] === (int) $demDe['so_cau'],
                    'Hãy chọn nguyên nhóm câu hỏi #' . $maNhom . '.');
                $cacNhomDaKiem[$maNhom] = true;
            }
            $truong = truongCauHoi($cau);
            kiemTra(!$truong['hinh_anh'] || $cau['image_url'], 'Thiếu ảnh ở câu #' . $cau['question_id'] . '.');
            kiemTra(!$truong['doan_van'] || $cau['passage'] || $cau['image_url'], 'Thiếu ngữ liệu ở câu #' . $cau['question_id'] . '.');
            if ($truong['lua_chon']) {
                $phuongAn = layPhuongAn($cau['question_id']);
                kiemTra(array_keys($phuongAn['lua_chon']) === $truong['lua_chon'],
                    'Chưa đủ phương án ở câu #' . $cau['question_id'] . '.');
            }
        }
    }
    kiemTraDe($ma);
    daLuu($trangKho, 'Đã lưu đề thi.');
}

$tieuDeTrang = 'Thêm đề thi';
if ($taoBanSao) {
    $tieuDeTrang = $cheDo === 'tao-theo-mau' ? 'Tạo đề theo mẫu TOEIC' : 'Tạo bản sao đề thi';
} elseif ($ma) {
    $tieuDeTrang = $chiXem ? 'Chi tiết đề thi' : 'Sửa đề thi';
}
$cacBo = danhSachBoTieuChi();
$cacPhan = danhSach('SELECT skill_id, skill_code, part_number FROM parts JOIN skills ON skills.id = parts.skill_id ORDER BY part_number');
foreach ($cacPhan as $i => $muc) {
    $cacPhan[$i]['ghep_trang'] = ghepCauCungTrang($muc['skill_code'], $muc['part_number']);
}
require $thuMucGiaoDien . '/header.php';
?>
<?php if ($taoBanSao) { ?>
    <p>Đề nguồn: <strong><?= hienThi($tenDeGoc) ?></strong></p>
    <p><?= $cheDo === 'tao-theo-mau' ? 'Chọn mẫu và bốc đủ câu để lưu đề mới.' : 'Có thể chỉnh tên, thời lượng và nội dung trước khi lưu đề mới.' ?></p>
<?php } elseif ($ma) { ?>
    <div class="actions">
        <a href="?trang=<?= hienThi($trangKho) ?>">← Ngân hàng đề thi</a>
        <?php if ($mauHienTai !== '') { ?>
            <a class="nut cancel" href="?trang=<?= hienThi($duongDanGoc) ?>&amp;che_do=sao-chep">Tạo bản sao</a>
        <?php } else { ?>
            <a class="nut cancel" href="?trang=<?= hienThi($duongDanGoc) ?>&amp;che_do=tao-theo-mau">Tạo đề theo mẫu TOEIC</a>
        <?php } ?>
    </div>
    <?php if ($chiXem) { ?><p>Đề đã gắn với ca thi và đang ở chế độ xem.</p><?php } ?>
<?php } ?>
<form method="post" id="test-editor">
    <?php maBaoVe(); ?>
    <article class="ui-card test-config">
        <label>Tên đề<input name="ten" value="<?php echo hienThi($de['title']); ?>" maxlength="200" required <?= $chiXem ? 'readonly' : '' ?>></label>
        <fieldset class="test-template" <?= $chiXem ? 'hidden' : '' ?>>
            <legend>Mẫu đề TOEIC</legend>
            <div class="test-template-control">
                <label>Cấu hình đề
                    <select name="mau_de" id="mau-de">
                        <option value="">Chọn mẫu đề</option>
                        <option value="lr" <?= $mauHienTai === 'lr' ? 'selected' : '' ?>>Listening + Reading · 200 câu</option>
                        <option value="sw" <?= $mauHienTai === 'sw' ? 'selected' : '' ?>>Speaking + Writing · 19 câu</option>
                        <option value="all" <?= $mauHienTai === 'all' ? 'selected' : '' ?>>Toàn bộ 4 kỹ năng · 219 câu</option>
                    </select>
                </label>
                <button type="button" class="ui-button ui-button-primary" id="boc-de">Tạo đề ngẫu nhiên</button>
            </div>
            <p id="trang-thai-de" role="status"></p>
        </fieldset>
        <div id="cau-truc-mau"></div>
        <div id="thoi-luong-rieng">
        <h2>Thời lượng theo kỹ năng</h2>
        <div class="test-time-grid" id="thoi-luong-de">
        <?php
        $macDinh = ['listening' => 2700, 'reading' => 4500, 'writing' => 3600, 'speaking' => 1200];
        foreach ($cacKyNang as $kyNang) {
            $soGiay = $thoiLuong[$kyNang['id']] ?? $macDinh[$kyNang['skill_code']] ?? '';
            ?>
            <div data-time-skill="<?= hienThi($kyNang['skill_code']) ?>">
                <label for="time-<?= $kyNang['id'] ?>" data-skill-time-label><?= hienThi(tenKyNang($kyNang['skill_code'])) ?> (giây)</label>
                <input id="time-<?= $kyNang['id'] ?>" type="number" min="1" name="giay[<?= $kyNang['id'] ?>]" value="<?= $soGiay ?>" <?= $chiXem ? 'readonly' : '' ?>>
                <button type="button" class="ui-button ui-button-outline" data-pick-skill="<?= $kyNang['id'] ?>">+ Câu <?= hienThi(tenKyNang($kyNang['skill_code'])) ?></button>
            </div>
        <?php } ?>
        </div>
        </div>
    </article>
    <div class="test-editor-toolbar">
        <h2 id="chosen-count" aria-live="polite">Câu hỏi đã chọn</h2>
        <?php if (!$chiXem) { ?>
            <div class="ui-actions">
                <button type="button" class="ui-button ui-button-outline" id="open-rubrics" hidden>Gán bộ tiêu chí</button>
                <button type="button" class="ui-button ui-button-outline" id="open-preview" disabled>Xem trước cấu trúc</button>
                <button type="button" class="ui-button ui-button-outline" id="open-candidate-preview" disabled>Xem trước</button>
            </div>
        <?php } ?>
    </div>
    <?php if (!$chiXem) { ?><p id="preview-availability" class="test-preview-note"></p><?php } ?>
    <div id="chosen"></div>
    <div id="fields"></div>
    <noscript>Hãy bật JavaScript để chọn và lưu câu hỏi.</noscript>
    <?php if (!$chiXem) { ?>
        <div class="test-editor-footer ui-card">
            <p id="trang-thai-luu" role="status"></p>
            <div class="ui-actions">
                <a class="ui-button ui-button-quiet" href="?trang=<?= hienThi($taoBanSao ? $duongDanGoc : $trangKho) ?>">Hủy</a>
                <button class="ui-button ui-button-primary" id="luu-de-thi" name="thao_tac"
                    value="<?= $taoBanSao ? 'sao-chep' : 'luu' ?>" aria-describedby="trang-thai-luu"><?= $taoBanSao ? 'Lưu thành đề mới' : 'Lưu đề thi' ?></button>
                <?php if ($ma && !$taoBanSao) { nutXoa(); } ?>
            </div>
        </div>
    <?php } ?>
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
<?php if (!$chiXem) { ?>
<dialog id="test-preview" aria-labelledby="preview-heading">
    <div class="gv-heading">
        <h2 id="preview-heading">Xem trước cấu trúc đề</h2>
        <button type="button" class="cancel" id="close-preview">Đóng</button>
    </div>
    <div id="preview-content"></div>
</dialog>
<dialog id="candidate-preview" aria-labelledby="candidate-preview-heading">
    <div class="gv-heading">
        <h2 id="candidate-preview-heading">Xem trước</h2>
        <button type="button" class="cancel" id="close-candidate-preview">Đóng</button>
    </div>
    <div class="actions">
        <button type="button" class="cancel" id="preview-previous">Trước</button>
        <p id="preview-position" role="status"></p>
        <button type="button" class="cancel" id="preview-next">Sau</button>
    </div>
    <iframe id="preview-page" title="Câu hỏi trong phòng thi"></iframe>
</dialog>
<?php } ?>
<dialog id="rubrics" aria-labelledby="rubrics-heading">
    <div class="gv-heading">
        <h2 id="rubrics-heading">Gán bộ tiêu chí cho câu hỏi</h2>
        <button type="button" class="cancel dialog-close" id="close-rubrics" aria-label="Đóng hộp gán bộ tiêu chí">×</button>
    </div>
    <p id="rubrics-summary" aria-live="polite"></p>
    <p>Đề đủ cấu trúc dùng trọng số TOEIC của từng câu. Bộ có thang riêng sẽ được chuẩn hóa theo tỷ lệ trước khi quy đổi.</p>
    <div id="rubrics-list"></div>
    <p>Nếu chưa có bộ phù hợp, hãy tạo bộ mới rồi quay lại tải danh sách.</p>
    <div class="actions">
        <button type="button" id="apply-rubrics" disabled>Áp dụng</button>
        <a class="nut cancel" target="_blank" rel="noopener" href="?trang=tieu-chi&amp;che_do=them">Tạo bộ tiêu chí (tab mới)</a>
        <button type="button" class="cancel" id="reload-rubrics">Tải lại bộ tiêu chí</button>
    </div>
    <p role="status" id="rubrics-status" hidden></p>
</dialog>
<script type="application/json" id="test-data"><?= json_encode([$cauDaChon, $cacBo, array_map('tenKyNang', array_column($cacKyNang, 'skill_code', 'id')), $cacPhan, cauTrucMauDe(), kyNangTheoMau(), $ma > 0 && !$taoBanSao, $chiXem, thangChamTuLuan()], JSON_HEX_TAG) ?></script>
<script src="templates/assets/js/soan-de.js" defer></script>
