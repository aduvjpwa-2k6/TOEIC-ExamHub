<?php
require_once __DIR__ . '/../../includes/cau-hoi.php';
$nhom9 = cauTrucNhom9();
$cotAudio = $nhom9 ? 'audio' : 'audio_url';
$cotAnh = $nhom9 ? 'image' : 'image_url';
$cotBoMacDinh = $nhom9 ? 'criteria_set_id' : 'default_criteria_set_id';
$loaiCau = "SELECT questions.*, question_groups.part_id, question_groups.instruction,
                   passage_text, question_groups.$cotAudio AS audio_url, question_groups.$cotAnh AS image_url,
                   skill_name, skill_code, skill_id, part_number, questions.$cotBoMacDinh AS bo_mac_dinh,
                   criteria_sets.name AS ten_bo_tieu_chi
            FROM questions JOIN question_groups ON question_group_id = question_groups.id
            JOIN parts ON part_id = parts.id JOIN skills ON skill_id = skills.id
            LEFT JOIN criteria_sets ON criteria_sets.id = questions.$cotBoMacDinh";
$cauSua = ['question_text' => '', 'explanation' => null, 'part_id' => 0, 'question_group_id' => 0,
           'instruction' => '', 'passage_text' => '', 'audio_url' => '', 'image_url' => '',
           'bo_mac_dinh' => null];
$phuongAn = ['lua_chon' => [], 'dap_an' => ''];
$daDung = false;
if ($ma > 0) {
    $cauSua = motDong($loaiCau . ' WHERE questions.id = ? AND created_by = ? FOR UPDATE', [$ma, $maNguoiDung]);
    kiemTra($cauSua, 'Chỉ người tạo mới được sửa câu hỏi này.');
    $daDung = motDong('SELECT id FROM test_questions WHERE question_id = ?', [$ma]);
    if (tracNghiem($cauSua['skill_code'])) {
        $phuongAn = layPhuongAn($ma);
    }
}

$locPhan = $ma ? (int) $cauSua['part_id'] : (int) docChu($_GET, 'phan');
$locKyNang = (int) docChu($_GET, 'ky_nang');
$phan = $locPhan ? motDong('SELECT p.*, k.skill_name, k.skill_code FROM parts p
    JOIN skills k ON k.id = p.skill_id WHERE p.id = ?', [$locPhan]) : null;
kiemTra(!$locPhan || $phan, 'Không tìm thấy Part này.');
if ($phan) {
    $locKyNang = (int) $phan['skill_id'];
}
$khoCauHoi = 'cau-hoi&phan=' . $locPhan;
$canBoTieuChi = $phan && in_array($phan['skill_code'], ['writing', 'speaking'], true);

if ($guiBieuMau) {
    kiemTra($phan, 'Hãy chọn Part trước khi soạn câu hỏi.');
    $maBo = null;
    if ($canBoTieuChi && $thaoTac !== 'xoa') {
        $maBo = docChu($_POST, 'bo_tieu_chi');
        kiemTra(ctype_digit($maBo) && motDong('SELECT id FROM criteria_sets WHERE id = ? FOR SHARE', [$maBo]),
            'Hãy chọn bộ tiêu chí cho câu ' . $phan['skill_name'] . '.');
    }
    if ($thaoTac === 'luu-bo-mac-dinh') {
        kiemTra($ma && $canBoTieuChi, 'Không thể gán bộ tiêu chí mặc định cho câu hỏi này.');
        thucHien("UPDATE questions SET $cotBoMacDinh = ?, edited_at = UTC_TIMESTAMP(3) WHERE id = ?",
            [$maBo, $ma]);
        daLuu('cau-hoi&id=' . $ma, 'Đã lưu bộ tiêu chí mặc định cho câu hỏi.');
    }
    $maCu = $ma;
    if (in_array($thaoTac, ['sao-chep', 'sao-chep-vao-nhom'], true)) {
        $maCu = 0;
    }
    if ($maCu > 0) {
        kiemTra(!$daDung, 'Câu đã nằm trong đề. Hãy tạo câu thay thế.');
        thucHien('DELETE FROM question_options WHERE question_id = ?', [$maCu]);
    }
    if ($thaoTac === 'xoa') {
        kiemTra($maCu > 0, 'Không tìm thấy câu hỏi.');
        thucHien('DELETE FROM questions WHERE id = ?', [$maCu]);
    } else {
        $kieu = docChu($_POST, 'kieu');
        kiemTra(in_array($kieu, ['don', 'nhom-moi', 'nhom-co-san'], true), 'Hãy chọn cách dùng ngữ liệu.');
        if ($kieu === 'nhom-co-san') {
            $maNhom = (int) docChu($_POST, 'nhom');
            $nhom = motDong('SELECT * FROM question_groups WHERE id = ? AND part_id = ? FOR UPDATE', [$maNhom, $locPhan]);
            kiemTra($nhom, 'Chọn nhóm có sẵn thuộc Part này.');
            $amThanh = $nhom[$cotAudio];
            $hinhAnh = $nhom[$cotAnh];
            $doanVan = $nhom['passage_text'];
        } else {
            $doanVan = docChu($_POST, 'doan_van');
            $amThanh = tepNguLieu('am_thanh', ['wav', 'mp3', 'ogg']);
            $hinhAnh = tepNguLieu('hinh_anh', ['png', 'jpg', 'jpeg', 'webp']);
            $huongDan = docChu($_POST, 'huong_dan');
            $maNhom = themMoi("INSERT INTO question_groups (part_id, passage_text, $cotAudio, $cotAnh, instruction)
                               VALUES (?, ?, ?, ?, ?)", [$locPhan, $doanVan, $amThanh, $hinhAnh, $huongDan]);
        }
        $kyNang = $phan['skill_code'];
        $soPhan = $phan['part_number'];
        if ($kyNang === 'listening') {
            kiemTra($amThanh, 'Câu Nghe cần tệp âm thanh.');
        }
        if (($kyNang === 'listening' && $soPhan == 1) || ($kyNang === 'writing' && $soPhan == 1)
            || ($kyNang === 'speaking' && $soPhan == 2)) {
            kiemTra($hinhAnh, 'Dạng mô tả tranh cần tệp hình ảnh.');
        }
        if ($kyNang === 'reading' && $soPhan >= 6) {
            kiemTra($doanVan !== '' || $hinhAnh, 'Phần Đọc này cần đoạn văn hoặc hình ảnh.');
        }
        $noiDung = docChu($_POST, 'noi_dung');
        kiemTra($noiDung !== '' || $amThanh, 'Hãy nhập nội dung câu hỏi.');
        if ($maCu > 0) {
            thucHien("UPDATE questions SET question_group_id = ?, question_text = ?, $cotBoMacDinh = ?,
                      edited_at = UTC_TIMESTAMP(3) WHERE id = ?", [$maNhom, $noiDung, $maBo, $maCu]);
            $maCau = $maCu;
        } else {
            $maCau = themMoi("INSERT INTO questions
                (question_group_id, created_by, question_text, explanation, $cotBoMacDinh, created_at)
                VALUES (?, ?, ?, ?, ?, UTC_TIMESTAMP(3))", [$maNhom, $maNguoiDung, $noiDung, $cauSua['explanation'], $maBo]);
        }
        if (tracNghiem($kyNang)) {
            $dapAn = docChu($_POST, 'dap_an');
            foreach (['A', 'B', 'C', 'D'] as $chu) {
                $noiDungChon = docChu($_POST, $chu);
                if ($noiDungChon !== '') {
                    $dung = 0;
                    if ($dapAn === $chu) {
                        $dung = 1;
                    }
                    if ($nhom9) {
                        thucHien('INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (?, ?, ?, ?)',
                            [$maCau, $chu, $noiDungChon, $dung]);
                    } else {
                        thucHien('INSERT INTO question_options (question_id, option_text, is_correct) VALUES (?, ?, ?)',
                            [$maCau, $chu . '. ' . $noiDungChon, $dung]);
                    }
                }
            }
            layPhuongAn($maCau);
        }
    }
    if ($maCu > 0) {
        thucHien('DELETE FROM question_groups WHERE id = ?
                  AND NOT EXISTS (SELECT 1 FROM questions WHERE question_group_id = question_groups.id)
                  AND NOT EXISTS (SELECT 1 FROM test_groups WHERE question_group_id = question_groups.id)',
                 [$cauSua['question_group_id']]);
    }
    if (in_array($thaoTac, ['them-vao-nhom', 'sao-chep-vao-nhom'], true) && $kieu !== 'don') {
        daLuu($khoCauHoi . '&che_do=them&nhom=' . $maNhom, 'Đã lưu câu hỏi. Bạn có thể thêm câu tiếp theo vào nhóm.');
    }
    daLuu($khoCauHoi, 'Đã cập nhật ngân hàng câu hỏi.');
}

if (!$phan) {
    require __DIR__ . '/chon-phan.php';
    return;
}
if ($ma || $themMoi) {
    $tieuDeTrang = ($ma ? 'Chi tiết câu hỏi' : 'Soạn câu hỏi') . ' · ' . $phan['skill_name'] . ' · Part ' . $phan['part_number'];
    $cacNhom = danhSach('SELECT g.id, g.passage_text, g.instruction,
        (SELECT COUNT(*) FROM questions WHERE question_group_id = g.id) so_cau
        FROM question_groups g WHERE g.part_id = ? ORDER BY g.id DESC', [$locPhan]);
    $nhomChon = $cauSua['question_group_id'] ?: (int) docChu($_GET, 'nhom');
    $dungNhomCoSan = in_array($nhomChon, array_column($cacNhom, 'id'));
    $canAnh = ($phan['skill_code'] === 'listening' && $phan['part_number'] == 1)
        || ($phan['skill_code'] === 'writing' && $phan['part_number'] == 1)
        || ($phan['skill_code'] === 'speaking' && $phan['part_number'] == 2);
    $canAmThanh = $phan['skill_code'] === 'listening';
    $canNguLieuDoc = $phan['skill_code'] === 'reading' && $phan['part_number'] >= 6;
    $cacBo = $canBoTieuChi ? danhSach('SELECT id, name, max_raw FROM criteria_sets ORDER BY name') : [];
    require $thuMucGiaoDien . '/header.php';
?>
<p><a href="?trang=<?= hienThi($khoCauHoi) ?>">← Kho câu hỏi Part <?= $phan['part_number'] ?></a></p>
<article class="editor wide">
    <?php if ($phan['instruction']) { ?><p><?= hienThi($phan['instruction']) ?></p><?php } ?>
    <form method="post" enctype="multipart/form-data" id="question-editor">
        <?php maBaoVe(); ?>
        <label for="kieu-cau-hoi">Câu hỏi dùng ngữ liệu nào?
            <select id="kieu-cau-hoi" name="kieu" aria-describedby="mo-ta-kieu">
                <option value="don" data-help="Dùng khi câu này đứng riêng. Thêm ảnh, âm thanh hoặc đoạn văn nếu Part yêu cầu.">Câu riêng lẻ</option>
                <option value="nhom-moi" data-help="Thêm ngữ liệu một lần rồi bấm “Lưu và thêm câu cùng nhóm” để soạn câu tiếp theo.">Tạo nhóm câu hỏi mới</option>
                <?php if ($cacNhom) { ?>
                <option value="nhom-co-san" data-help="Chọn nhóm bên dưới để dùng lại ảnh, âm thanh hoặc đoạn văn." <?= $dungNhomCoSan ? 'selected' : '' ?>>Dùng ngữ liệu của nhóm có sẵn</option>
                <?php } ?>
            </select>
            <small id="mo-ta-kieu" aria-live="polite"></small>
        </label>
        <fieldset id="nhom-co-san" <?= $dungNhomCoSan ? '' : 'hidden disabled' ?>>
        <legend>Ngữ liệu có sẵn</legend>
        <label>Chọn nhóm trong Part này<select name="nhom" required>
            <option value="">Chọn nhóm</option>
            <?php foreach ($cacNhom as $nhom) { ?>
                <option value="<?= $nhom['id'] ?>" <?= $nhom['id'] == $nhomChon ? 'selected' : '' ?>>
                    Nhóm <?= $nhom['id'] ?> · <?= $nhom['so_cau'] ?> câu
                    <?= hienThi(mb_strimwidth($nhom['passage_text'] ?: ($nhom['instruction'] ?? ''), 0, 65, '…')) ?>
                </option>
            <?php } ?>
        </select></label>
        </fieldset>
        <fieldset id="nhom-moi" <?= $dungNhomCoSan ? 'hidden disabled' : '' ?>>
            <legend id="tieu-de-ngu-lieu">Ngữ liệu cho câu riêng lẻ</legend>
            <label>Hướng dẫn<input name="huong_dan" value="<?php echo hienThi($cauSua['instruction']); ?>"></label>
            <label>Đoạn văn<?= $canNguLieuDoc ? ' (cần đoạn văn hoặc ảnh)' : '' ?><textarea name="doan_van"><?= hienThi($cauSua['passage_text']) ?></textarea></label>
            <?php foreach ([
                'am_thanh' => [$canAmThanh || $cauSua['audio_url'], $canAmThanh, 'âm thanh', '.mp3,.wav,.ogg'],
                'hinh_anh' => [true, $canAnh, 'hình ảnh', '.jpg,.jpeg,.png,.webp'],
            ] as $tenTep => [$hien, $batBuoc, $nhan, $dinhDang]) {
                if (!$hien) { continue; } ?>
                <label>Tải <?= $nhan ?><?= $batBuoc ? ' (bắt buộc)' : '' ?>
                    <input type="file" name="<?= $tenTep ?>" accept="<?= $dinhDang ?>">
                </label>
            <?php } ?>
            <small>Mỗi tệp tối đa 2 MB.</small>
        </fieldset>
        <label>Câu hỏi<textarea name="noi_dung" <?= $canAmThanh ? '' : 'required' ?>><?php echo hienThi($cauSua['question_text']); ?></textarea></label>
        <?php if (tracNghiem($phan['skill_code'])) { ?>
        <fieldset><legend>Phương án và đáp án đúng</legend>
            <p>Nhập ít nhất hai lựa chọn và đánh dấu một đáp án đúng. Nếu phương án chỉ có trong bài nghe, nhập ký hiệu tương ứng.</p>
            <?php foreach (['A','B','C','D'] as $chu) { ?>
                <label><input type="radio" name="dap_an" value="<?php echo $chu; ?>" <?php if ($phuongAn['dap_an'] === $chu) { echo 'checked'; } ?>>
                    <?php echo $chu; ?><input name="<?php echo $chu; ?>" value="<?php echo hienThi(docChu($phuongAn['lua_chon'], $chu)); ?>">
                </label>
            <?php } ?>
        </fieldset>
        <?php } ?>
        <?php if ($canBoTieuChi) { ?>
        <fieldset>
            <legend>Bộ tiêu chí chấm</legend>
            <label for="bo-tieu-chi-cau">Bộ tiêu chí mặc định
                <select id="bo-tieu-chi-cau" name="bo_tieu_chi" aria-describedby="goi-y-bo-tieu-chi" required>
                    <option value="">Chọn bộ tiêu chí</option>
                    <?php foreach ($cacBo as $bo) { ?>
                    <option value="<?= $bo['id'] ?>" <?= $bo['id'] == $cauSua['bo_mac_dinh'] ? 'selected' : '' ?>>
                        <?= hienThi($bo['name']) ?> · <?= hienThi($bo['max_raw']) ?> điểm
                    </option>
                    <?php } ?>
                </select>
            </label>
            <p id="goi-y-bo-tieu-chi">Bộ này được chọn sẵn khi thêm câu vào đề. Bạn có thể đổi bộ tiêu chí trong từng đề.</p>
            <div class="actions">
                <a class="nut cancel" href="?trang=tieu-chi&amp;che_do=them" target="_blank" rel="noopener">Tạo bộ tiêu chí (tab mới)</a>
                <button type="button" class="cancel" id="tai-bo-tieu-chi">Tải lại danh sách</button>
                <?php if ($daDung) { ?>
                <button name="thao_tac" value="luu-bo-mac-dinh" formnovalidate>Lưu bộ mặc định</button>
                <?php } ?>
            </div>
            <p id="trang-thai-bo-tieu-chi" role="status" <?= $cacBo ? 'hidden' : '' ?>>Chưa có bộ tiêu chí nào.</p>
        </fieldset>
        <?php } ?>
        <?php if (!$daDung) { ?>
            <button name="thao_tac" value="luu">Lưu câu hỏi</button>
            <?php if ($ma) { nutXoa(); } ?>
        <?php } else { ?><p>Câu đã có trong đề. Bạn có thể tạo một câu thay thế.</p><?php } ?>
        <?php if ($ma) { ?><button name="thao_tac" value="sao-chep">Lưu thành câu mới</button><?php } ?>
        <button name="thao_tac" value="<?= $daDung ? 'sao-chep-vao-nhom' : 'them-vao-nhom' ?>" id="them-vao-nhom" <?= $dungNhomCoSan ? '' : 'hidden' ?>><?= $daDung ? 'Sao chép và thêm câu cùng nhóm' : 'Lưu và thêm câu cùng nhóm' ?></button>
        <a class="nut cancel" href="?trang=<?= hienThi($khoCauHoi) ?>">Hủy</a>
    </form>
</article>
<script src="templates/assets/js/soan-cau.js" defer></script>
<?php
    return;
}
$tieuDeTrang = $phan['skill_name'] . ' · Part ' . $phan['part_number'];
$tuKhoa = docChu($_GET, 'tu_khoa');
$soTrang = max(1, (int) docChu($_GET, 'so_trang'));
$mau = '%' . $tuKhoa . '%';
$danhSachCau = danhSach($loaiCau . ' WHERE part_id = ?
    AND (? = "" OR question_text LIKE ? OR passage_text LIKE ?) ORDER BY questions.id DESC LIMIT 11 OFFSET ?',
    [$locPhan, $tuKhoa, $mau, $mau, ($soTrang - 1) * 10]);
require $thuMucGiaoDien . '/header.php';
?>
<div class="actions">
    <a href="?trang=cau-hoi&amp;ky_nang=<?= $locKyNang ?>">← Các Part của <?= hienThi($phan['skill_name']) ?></a>
    <a class="nut" href="?trang=<?= hienThi($khoCauHoi) ?>&amp;che_do=them">+ Soạn câu hỏi</a>
</div>
<form method="get" class="filters">
    <input type="hidden" name="trang" value="cau-hoi">

    <input type="hidden" name="phan" value="<?= $locPhan ?>">
    <label>Từ khóa<input name="tu_khoa" value="<?= hienThi($tuKhoa) ?>"></label>
    <button>Tìm kiếm</button><a href="?trang=<?= hienThi($khoCauHoi) ?>">Đặt lại</a>
</form>
<?php
if (!$danhSachCau) {
    echo '<p>Không tìm thấy câu hỏi.</p>';
}
?>
<div class="sheet"><table>
<tr><th>Mã</th><th>Kỹ năng / Phần</th><th>Câu hỏi</th><th></th></tr>
<?php foreach (array_slice($danhSachCau, 0, 10) as $cau) { ?>
    <tr>
        <td>#<?= $cau['id'] ?></td>
        <td><?= hienThi($cau['skill_name']) ?> · Phần <?= $cau['part_number'] ?><small>Nhóm <?= $cau['question_group_id'] ?></small>
        <?php if ($canBoTieuChi) { ?><small><?= hienThi($cau['ten_bo_tieu_chi'] ?? 'Chưa gán bộ tiêu chí') ?></small><?php } ?></td>
        <td><details><summary><?= hienThi(mb_strimwidth($cau['question_text'] ?: 'Nghe đoạn ghi âm', 0, 110, '…')) ?></summary>
        <?php hienNguLieu($cau); ?>
        <p><?= hienThi($cau['question_text']) ?></p>
        <?php if (tracNghiem($cau['skill_code'])) {
            $phuongAn = layPhuongAn($cau['id']);
            foreach ($phuongAn['lua_chon'] as $chu => $noiDung) {
                echo '<p>' . $chu . '. ' . hienThi($noiDung);
                if ($chu === $phuongAn['dap_an']) { echo ' ✓'; }
                echo '</p>';
            }
        } ?>
        <p><?php echo hienThi($cau['explanation']); ?></p>
        </details></td>
        <td><?php if ($cau['created_by'] == $maNguoiDung) { ?>
            <a href="?trang=cau-hoi&id=<?php echo $cau['id']; ?>">Chi tiết</a>
        <?php } ?>
        </td>
    </tr>
<?php } ?>
</table></div>
<div class="actions"><span>Trang <?= $soTrang ?></span>
<?php
$duongDan = '?trang=cau-hoi&phan=' . $locPhan . '&ky_nang=' . $locKyNang . '&tu_khoa=' . urlencode($tuKhoa) . '&so_trang=';
if ($soTrang > 1) { ?><a href="<?php echo $duongDan . ($soTrang - 1); ?>">Trang trước</a><?php }
if (count($danhSachCau) > 10) { ?><a href="<?php echo $duongDan . ($soTrang + 1); ?>">Trang sau</a><?php } ?>
</div>
