<?php
require_once __DIR__ . '/../../includes/de-thi.php';

function docGio($ten)
{
    $chu = docChu($_POST, $ten);
    $moc = strtotime($chu);
    kiemTra($moc && date('Y-m-d\TH:i', $moc) === $chu, 'Ngày giờ không hợp lệ.');
    return gmdate('Y-m-d H:i:s', $moc);
}

function kiemTraNguoi($danhSach, $vaiTroCan)
{
    foreach ($danhSach as $nguoi) {
        $hopLe = motDong('SELECT id FROM users WHERE id = ? AND role = ? AND is_active = 1 FOR UPDATE', [$nguoi, $vaiTroCan]);
        kiemTra($hopLe, 'Có tài khoản bị khóa hoặc sai vai trò. Hãy kiểm tra lại phân công.');
    }
}

function kiemTraKho($cacDe)
{
    kiemTra(count($cacDe) > 0, 'Chọn ít nhất một đề cho ca.');
    $mau = null;
    foreach ($cacDe as $maDe) {
        $ketQua = kiemTraDe($maDe);
        if ($mau === null) {
            $mau = $ketQua;
        }
        kiemTra($mau === $ketQua, 'Các đề phải cùng thứ tự kỹ năng, thời lượng, phần, số câu và thang điểm.');
    }
    return $mau;
}

$maKy = (int) docChu($_GET, 'ky');
if (!$ma && !$maKy && !$themMoi && !$guiBieuMau) {
    require __DIR__ . '/danh-sach-ca.php';
    return;
}
$cacKy = danhSach('SELECT id, title FROM exams WHERE created_by = ? ORDER BY id DESC', [$maNguoiDung]);
if (!$ma && $guiBieuMau) {
    $maKy = (int) docChu($_POST, 'ky');
}
$ca = ['name' => '', 'room' => '', 'published_at' => null];
$batDau = '';
$ketThuc = '';
$deDaChon = [];
$nguoiCham = [];
$thiSinh = [];
if ($ma > 0) {
    $ca = motDong('SELECT * FROM exam_sessions WHERE id = ? FOR UPDATE', [$ma]);
    kiemTra($ca, 'Không tìm thấy ca.');
    $maKy = $ca['exam_id'];
    $batDau = gioVietNam($ca['start_join_time'], 'Y-m-d\TH:i');
    $ketThuc = gioVietNam($ca['end_join_time'], 'Y-m-d\TH:i');
    $deDaChon = array_column(danhSach('SELECT test_id FROM session_tests WHERE session_id = ?', [$ma]), 'test_id');
    $nguoiCham = array_column(danhSach('SELECT grader_id FROM exam_session_grader WHERE exam_session_id = ?', [$ma]), 'grader_id');
    $thiSinh = array_column(danhSach('SELECT candidate_id FROM session_candidates WHERE session_id = ?', [$ma]), 'candidate_id');
}
$ky = motDong('SELECT * FROM exams WHERE id = ? AND created_by = ? FOR UPDATE', [$maKy, $maNguoiDung]);
kiemTra((!$maKy && !$ma && !$guiBieuMau) || $ky, 'Bạn không quản lý kỳ thi này.');

if ($guiBieuMau) {
    $daThi = motDong('SELECT submissions.id FROM submissions JOIN session_candidates
        ON session_candidate_id = session_candidates.id WHERE session_id = ?', [$ma]);
    kiemTra(!$daThi, 'Ca đã có lượt thi.');
    if ($thaoTac === 'thu-hoi') {
        kiemTra($ca['published_at'] && $ca['start_join_time'] > gmdate('Y-m-d H:i:s'), 'Không thể thu hồi khi ca đã mở.');
        thucHien('UPDATE exam_sessions SET published_at = NULL WHERE id = ?', [$ma]);
        daLuu('ca-thi&id=' . $ma, 'Đã chuyển ca về bản nháp.');
    }
    kiemTra(!$ca['published_at'], 'Ca đã công bố. Hãy thu hồi trước khi sửa.');
    if ($thaoTac === 'cong-bo') {
        kiemTra($ma > 0 && $thiSinh, 'Hãy lưu ca và phân công ít nhất một thí sinh.');
        $mau = kiemTraKho($deDaChon);
        kiemTraNguoi($thiSinh, 'candidate');
        kiemTraNguoi($nguoiCham, 'lecturer');
        kiemTra(!$mau['tu_luan'] || $nguoiCham, 'Phần Viết và Nói cần giảng viên chấm.');
        foreach ($mau['cau_truc'] as $dong) {
            if ($dong['ky_nang'] === 'speaking') {
                chuanBiThuMucGhiAm();
                break;
            }
        }
        $lenh = thucHien('UPDATE exam_sessions SET published_at = UTC_TIMESTAMP(3)
            WHERE id = ? AND start_join_time > UTC_TIMESTAMP(3) AND end_join_time > start_join_time', [$ma]);
        kiemTra(mysqli_stmt_affected_rows($lenh) === 1, 'Chỉ công bố trước giờ mở. Hãy chỉnh lịch trong bản nháp.');
        daLuu('ca-thi', 'Đã công bố ca thi.');
    }

    thucHien('DELETE FROM exam_session_grader WHERE exam_session_id = ?', [$ma]);
    thucHien('DELETE FROM session_tests WHERE session_id = ?', [$ma]);
    if ($thaoTac === 'xoa') {
        kiemTra(!$thiSinh, 'Hãy gỡ hết thí sinh và lưu bản nháp trước khi xóa.');
        thucHien('DELETE FROM exam_sessions WHERE id = ?', [$ma]);
        daLuu('ca-thi', 'Đã xóa ca.');
    }

    $ten = batBuoc('ten', 'Tên ca', 150);
    $phong = docChu($_POST, 'phong');
    $mo = docGio('mo');
    $dong = docGio('dong');
    kiemTra($dong > $mo, 'Giờ ngừng nhận phải sau giờ mở.');
    $kho = docMang($_POST, 'de');
    $cham = docMang($_POST, 'cham');
    $duThi = docMang($_POST, 'thi');
    kiemTra(isset($_POST['du_bieu_mau']), 'Biểu mẫu quá dài. Hãy tăng max_input_vars trong php.ini.');
    kiemTraKho($kho);
    kiemTraNguoi($cham, 'lecturer');
    kiemTraNguoi($duThi, 'candidate');
    if ($ma > 0) {
        thucHien('UPDATE exam_sessions SET name = ?, room = ?, start_join_time = ?, end_join_time = ?
                  WHERE id = ?', [$ten, $phong, $mo, $dong, $ma]);
    } else {
        $ma = themMoi('INSERT INTO exam_sessions (exam_id, name, room, start_join_time, end_join_time)
                       VALUES (?, ?, ?, ?, ?)', [$maKy, $ten, $phong, $mo, $dong]);
    }
    foreach ($kho as $maDe) {
        thucHien('INSERT INTO session_tests (session_id, test_id) VALUES (?, ?)', [$ma, $maDe]);
    }
    foreach ($cham as $giangVien) {
        thucHien('INSERT INTO exam_session_grader (exam_session_id, grader_id) VALUES (?, ?)', [$ma, $giangVien]);
    }
    // Giữ mã cũ của người vẫn còn trong danh sách.
    foreach ($thiSinh as $nguoi) {
        if (!in_array($nguoi, $duThi)) {
            thucHien('DELETE FROM session_candidates WHERE session_id = ? AND candidate_id = ?', [$ma, $nguoi]);
        }
    }
    foreach ($duThi as $nguoi) {
        if (!in_array($nguoi, $thiSinh)) {
            do {
                $maThi = strtoupper(bin2hex(random_bytes(5)));
            } while (motDong('SELECT id FROM session_candidates WHERE exam_code = ?', [$maThi]));
            thucHien('INSERT INTO session_candidates (session_id, candidate_id, exam_code) VALUES (?, ?, ?)', [$ma, $nguoi, $maThi]);
        }
    }
    daLuu('ca-thi&id=' . $ma, 'Đã lưu bản nháp. Hãy kiểm tra và công bố trước giờ mở.');
}
$tieuDeTrang = $ma ? ($ca['published_at'] ? 'Chi tiết ca thi' : 'Sửa ca thi') : 'Thêm ca thi';
require $thuMucGiaoDien . '/header.php';
?>
<a href="?trang=ca-thi">← Danh sách ca thi</a>
<?php if (!$cacKy) { ?><p>Hãy <a href="?trang=quan-ly-ky-thi&che_do=them">thêm kỳ thi</a> trước khi tạo ca.</p><?php return; } ?>
<article>
    <?php if ($ma) { ?>
    <h2><?= hienThi($ky['title']) ?></h2>
    <form method="post">
        <?php maBaoVe(); ?>
        <?php if ($ca['published_at']) { ?>
            <p>Đã công bố lúc <?php echo gioVietNam($ca['published_at']); ?>.</p>
            <?php if ($ca['start_join_time'] > gmdate('Y-m-d H:i:s')) { ?>
                <button name="thao_tac" value="thu-hoi">Thu hồi công bố</button>
            <?php } ?>
        <?php } else { ?>
            <p>Chỉ bản nháp đã lưu được công bố. Hãy lưu mọi thay đổi bên dưới trước.</p>
            <button name="thao_tac" value="cong-bo">Công bố bản đã lưu</button>
        <?php } ?>
        <a href="?trang=theo-doi&id=<?php echo $ma; ?>">Theo dõi ca</a>
    </form>
    <?php } ?>
    <form method="post">
        <?php maBaoVe(); ?>
        <?php if (!$ma) { ?>
            <label>Kỳ thi<select name="ky" required>
                <option value="">Chọn kỳ thi</option>
                <?php foreach ($cacKy as $dongKy) { ?>
                    <option value="<?= $dongKy['id'] ?>" <?= $dongKy['id'] == $maKy ? 'selected' : '' ?>><?= hienThi($dongKy['title']) ?></option>
                <?php } ?>
            </select></label>
        <?php } ?>
        <fieldset <?php if ($ca['published_at']) { echo 'disabled'; } ?>>
            <legend>Lịch thi theo giờ Việt Nam</legend>
            <div class="columns">
                <label>Tên ca<input name="ten" value="<?php echo hienThi($ca['name']); ?>" maxlength="150" required></label>
                <label>Phòng thi<input name="phong" value="<?php echo hienThi($ca['room']); ?>" maxlength="50"></label>
            </div>
            <div class="columns">
                <label>Mở ca<input type="datetime-local" name="mo" value="<?php echo $batDau; ?>" required></label>
                <label>Ngừng nhận lượt mới<input type="datetime-local" name="dong" value="<?php echo $ketThuc; ?>" required></label>
            </div>
            <h2>Kho đề</h2>
            <?php foreach (danhSach('SELECT id, title FROM tests ORDER BY id DESC') as $de) { ?>
                <label><input type="checkbox" name="de[]" value="<?php echo $de['id']; ?>" <?php if (in_array($de['id'], $deDaChon)) { echo 'checked'; } ?>>
                    <?php echo $de['id']; ?> · <?php echo hienThi($de['title']); ?></label>
            <?php } ?>
            <div class="columns">
            <?php foreach (['lecturer', 'candidate'] as $quyen) {
                $tenO = 'thi';
                $daChon = $thiSinh;
                if ($quyen === 'lecturer') {
                    $tenO = 'cham';
                    $daChon = $nguoiCham;
                } ?>
                <div><h2><?php echo $tenVaiTro[$quyen]; ?></h2>
                <?php foreach (danhSach('SELECT id, username, full_name, is_active FROM users WHERE role = ? ORDER BY full_name', [$quyen]) as $nguoi) { ?>
                    <label><input type="checkbox" name="<?php echo $tenO; ?>[]" value="<?php echo $nguoi['id']; ?>"
                        <?php if (in_array($nguoi['id'], $daChon)) { echo 'checked'; } ?>>
                        <?php echo hienThi($nguoi['full_name']); ?> (<?php echo hienThi($nguoi['username']); ?>)
                        <?php if (!$nguoi['is_active']) { echo ' · Đã khóa'; } ?>
                    </label>
                <?php } ?>
                </div>
            <?php } ?>
            </div>
            <input type="hidden" name="du_bieu_mau" value="1">
            <?php if (!$ca['published_at']) { ?>
                <button name="thao_tac" value="luu">Lưu bản nháp</button>
                <?php if ($ma) { nutXoa(); } ?>
            <?php } ?>
        </fieldset>
    </form>
</article>
