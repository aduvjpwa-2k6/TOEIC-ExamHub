<?php
require_once __DIR__ . '/../../includes/cau-hoi.php';
$loaiCau = 'SELECT questions.*, question_groups.part_id, question_groups.instruction,
                   passage_text, audio_url, image_url, skill_name, skill_code, part_number
            FROM questions JOIN question_groups ON question_group_id = question_groups.id
            JOIN parts ON part_id = parts.id JOIN skills ON skill_id = skills.id';
$cauSua = ['question_text' => '', 'explanation' => '', 'part_id' => 0, 'question_group_id' => 0,
           'instruction' => '', 'passage_text' => '', 'audio_url' => '', 'image_url' => ''];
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

if ($guiBieuMau) {
    $maCu = $ma;
    if ($thaoTac === 'sao-chep') {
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
        $maNhom = (int) docChu($_POST, 'nhom');
        if ($maNhom > 0) {
            $nhom = motDong('SELECT * FROM question_groups WHERE id = ? FOR UPDATE', [$maNhom]);
            kiemTra($nhom, 'Nhóm câu hỏi không tồn tại.');
            $maPhan = $nhom['part_id'];
            $amThanh = $nhom['audio_url'];
            $hinhAnh = $nhom['image_url'];
            $doanVan = $nhom['passage_text'];
        } else {
            $maPhan = (int) docChu($_POST, 'phan');
            $doanVan = docChu($_POST, 'doan_van');
            $amThanh = tepNguLieu('am_thanh', ['wav', 'mp3', 'ogg']);
            $hinhAnh = tepNguLieu('hinh_anh', ['png', 'jpg', 'jpeg', 'webp']);
            $huongDan = docChu($_POST, 'huong_dan');
            kiemTra($maPhan > 0, 'Hãy chọn kỹ năng và phần thi.');
            $maNhom = themMoi('INSERT INTO question_groups (part_id, passage_text, audio_url, image_url, instruction)
                               VALUES (?, ?, ?, ?, ?)', [$maPhan, $doanVan, $amThanh, $hinhAnh, $huongDan]);
        }
        $phan = motDong('SELECT skill_code, part_number FROM parts JOIN skills ON skills.id = skill_id
                         WHERE parts.id = ?', [$maPhan]);
        kiemTra($phan, 'Phần thi không hợp lệ.');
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
        $loiGiai = docChu($_POST, 'loi_giai');
        kiemTra($noiDung !== '' || $amThanh, 'Hãy nhập nội dung câu hỏi.');
        if ($maCu > 0) {
            thucHien('UPDATE questions SET question_group_id = ?, question_text = ?, explanation = ?,
                      edited_at = UTC_TIMESTAMP(3) WHERE id = ?', [$maNhom, $noiDung, $loiGiai, $maCu]);
            $maCau = $maCu;
        } else {
            $maCau = themMoi('INSERT INTO questions (question_group_id, created_by, question_text, explanation, created_at)
                              VALUES (?, ?, ?, ?, UTC_TIMESTAMP(3))', [$maNhom, $maNguoiDung, $noiDung, $loiGiai]);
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
                    thucHien('INSERT INTO question_options (question_id, option_text, is_correct) VALUES (?, ?, ?)',
                             [$maCau, $chu . '. ' . $noiDungChon, $dung]);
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
    daLuu($trang, 'Đã cập nhật ngân hàng câu hỏi.');
}

$cacPhan = danhSach('SELECT parts.*, skill_name FROM parts JOIN skills ON skills.id = skill_id ORDER BY skill_id, part_number');
if ($ma || $themMoi) {
    $tieuDeTrang = $ma ? 'Chi tiết câu hỏi' : 'Soạn câu hỏi';
    $cacNhom = danhSach('SELECT question_groups.*, skill_name, part_number FROM question_groups
                     JOIN parts ON parts.id = part_id JOIN skills ON skills.id = skill_id ORDER BY question_groups.id DESC');
    require $thuMucGiaoDien . '/header.php';
?>
<article class="editor wide">
    <form method="post" enctype="multipart/form-data">
        <?php maBaoVe(); ?>
        <label>Nhóm ngữ liệu
        <select name="nhom" onchange="document.getElementById('nhom-moi').hidden = this.value !== '0'">
            <option value="0">Tạo nhóm mới cho câu này</option>
            <?php foreach ($cacNhom as $nhom) { ?>
                <option value="<?php echo $nhom['id']; ?>" <?php if ($nhom['id'] == $cauSua['question_group_id']) { echo 'selected'; } ?>>
                    Nhóm <?php echo $nhom['id']; ?> · <?php echo $nhom['skill_name']; ?> phần <?php echo $nhom['part_number']; ?>
                    <?php echo hienThi(mb_substr((string) $nhom['passage_text'], 0, 65)); ?>
                </option>
            <?php } ?>
        </select></label>
        <p>Chọn nhóm có sẵn để dùng chung đoạn văn, ảnh và âm thanh. Muốn thay ngữ liệu, chọn tạo nhóm mới.</p>
        <fieldset id="nhom-moi" <?php if ($ma) { echo 'hidden'; } ?>>
            <legend>Ngữ liệu mới</legend>
            <label>Kỹ năng và phần thi<select name="phan">
            <?php foreach ($cacPhan as $phan) { ?>
                <option value="<?php echo $phan['id']; ?>" <?php if ($phan['id'] == $cauSua['part_id']) { echo 'selected'; } ?>>
                    <?php echo $phan['skill_name']; ?> phần <?php echo $phan['part_number']; ?> · <?php echo hienThi($phan['instruction']); ?>
                </option>
            <?php } ?>
            </select></label>
            <label>Hướng dẫn<input name="huong_dan" value="<?php echo hienThi($cauSua['instruction']); ?>"></label>
            <label>Đoạn văn<textarea name="doan_van"><?php echo hienThi($cauSua['passage_text']); ?></textarea></label>
            <p>Chọn tệp tối đa 2 MB hoặc nhập tên tệp đã có trong templates/uploads, ví dụ huong-dan.wav. Tệp tải lên được ưu tiên.</p>
            <div class="columns">
                <label>Tải âm thanh<input type="file" name="am_thanh" accept=".mp3,.wav,.ogg"></label>
                <label>Tải hình ảnh<input type="file" name="hinh_anh" accept=".jpg,.jpeg,.png,.webp"></label>
            </div>
            <div class="columns">
                <label>Tên tệp âm thanh có sẵn<input name="am_thanh" value="<?php echo hienThi(rawurldecode(basename((string) $cauSua['audio_url']))); ?>"></label>
                <label>Tên tệp hình ảnh có sẵn<input name="hinh_anh" value="<?php echo hienThi(rawurldecode(basename((string) $cauSua['image_url']))); ?>"></label>
            </div>
        </fieldset>
        <label>Câu hỏi<textarea name="noi_dung"><?php echo hienThi($cauSua['question_text']); ?></textarea></label>
        <fieldset><legend>Chỉ dành cho Nghe và Đọc</legend>
            <p>Nhập ít nhất hai lựa chọn và đánh dấu một đáp án đúng. Nếu phương án chỉ có trong bài nghe, nhập ký hiệu tương ứng.</p>
            <?php foreach (['A','B','C','D'] as $chu) { ?>
                <label><input type="radio" name="dap_an" value="<?php echo $chu; ?>" <?php if ($phuongAn['dap_an'] === $chu) { echo 'checked'; } ?>>
                    <?php echo $chu; ?><input name="<?php echo $chu; ?>" value="<?php echo hienThi(docChu($phuongAn['lua_chon'], $chu)); ?>">
                </label>
            <?php } ?>
        </fieldset>
        <label>Lời giải<textarea name="loi_giai"><?php echo hienThi($cauSua['explanation']); ?></textarea></label>
        <?php if (!$daDung) { ?>
            <button name="thao_tac" value="luu">Lưu câu hỏi</button>
            <?php if ($ma) { nutXoa(); } ?>
        <?php } else { ?><p>Câu đã có trong đề. Bạn có thể tạo một câu thay thế.</p><?php } ?>
        <?php if ($ma) { ?><button name="thao_tac" value="sao-chep">Lưu thành câu mới</button><?php } ?>
        <a class="nut cancel" href="?trang=cau-hoi">Hủy</a>
    </form>
</article>
<?php
    return;
}
$nutThem = 'Soạn câu hỏi';
$tuKhoa = docChu($_GET, 'tu_khoa');
$locPhan = (int) docChu($_GET, 'phan');
$locKyNang = (int) docChu($_GET, 'ky_nang');
$soTrang = max(1, (int) docChu($_GET, 'so_trang'));
$mau = '%' . $tuKhoa . '%';
$danhSachCau = danhSach($loaiCau . ' WHERE (? = 0 OR part_id = ?) AND (? = 0 OR skill_id = ?)
    AND (? = "" OR question_text LIKE ? OR passage_text LIKE ?) ORDER BY questions.id DESC LIMIT 11 OFFSET ?',
    [$locPhan, $locPhan, $locKyNang, $locKyNang, $tuKhoa, $mau, $mau, ($soTrang - 1) * 10]);
require $thuMucGiaoDien . '/header.php';
?>
<form method="get" class="filters">
    <input type="hidden" name="trang" value="cau-hoi">

        <label>Từ khóa<input name="tu_khoa" value="<?php echo hienThi($tuKhoa); ?>"></label>
        <label>Kỹ năng<select name="ky_nang"><option value="0">Tất cả</option>
        <?php foreach (danhSach('SELECT * FROM skills') as $kyNang) { ?>
            <option value="<?php echo $kyNang['id']; ?>" <?php if ($kyNang['id'] == $locKyNang) { echo 'selected'; } ?>><?php echo $kyNang['skill_name']; ?></option>
        <?php } ?>
        </select></label>
        <label>Phần thi<select name="phan"><option value="0">Tất cả</option>
        <?php foreach ($cacPhan as $phan) { ?>
            <option value="<?php echo $phan['id']; ?>" <?php if ($phan['id'] == $locPhan) { echo 'selected'; } ?>>
                <?php echo $phan['skill_name']; ?> phần <?php echo $phan['part_number']; ?>
            </option>
        <?php } ?>
        </select></label>
    <button>Tìm kiếm</button><a href="?trang=cau-hoi">Đặt lại</a>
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
        <td><?= hienThi($cau['skill_name']) ?> · Phần <?= $cau['part_number'] ?><small>Nhóm <?= $cau['question_group_id'] ?></small></td>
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
