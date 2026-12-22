<?php
require_once __DIR__ . '/../../includes/luot-thi.php';

function luuGhiAm($tep, $hanNop)
{
    global $thuMucGhiAm;
    kiemTra($tep['error'] === UPLOAD_ERR_OK && $tep['size'] > 0 && $tep['size'] <= 2097152, 'Bản ghi phải nhỏ hơn hoặc bằng 2 MB.');
    $loai = mime_content_type($tep['tmp_name']);
    kiemTra(in_array($loai, ['audio/webm', 'video/webm'], true), 'Chỉ nhận bản ghi WebM.');
    chuanBiThuMucGhiAm();
    do {
        $maTep = random_int(100000000000, 999999999999);
        $duongDan = $thuMucGhiAm . '/' . $maTep . '.webm';
    } while (file_exists($duongDan));
    kiemTra(move_uploaded_file($tep['tmp_name'], $duongDan), 'Không thể lưu tệp.');
    if (gioMayChu() >= $hanNop) {
        unlink($duongDan);
        throw new Exception('Bản ghi đến sau hạn.');
    }
    return $maTep;
}

$chuBai = motDong('SELECT submissions.id FROM submissions JOIN session_candidates
    ON session_candidate_id = session_candidates.id WHERE submissions.id = ? AND candidate_id = ?', [$ma, $maNguoiDung]);
kiemTra($chuBai, 'Bạn không có quyền mở bài này.');
if (!$guiBieuMau) {
    mysqli_begin_transaction($ketNoi);
}
$phan = capNhatDongHo($ma);
$maPhanGui = (int) docChu($_POST, 'ma_phan');
if (!$phan || ($guiBieuMau && $phan['id'] != $maPhanGui)) {
    mysqli_commit($ketNoi);
    if ($thaoTac === 'tu-luu') {
        http_response_code(409);
        exit('Phần thi đã đóng.');
    }
    if (!$phan) {
        chuyenTrang('?trang=ket-qua&id=' . $ma);
    }
    chuyenTrang('?trang=lam-bai&id=' . $ma);
}

$cacCau = cauCuaPhan($ma, $phan['skill_id']);
$kyNang = $phan['skill_code'];
if ($guiBieuMau) {
    $traLoi = docMang($_POST, 'tra_loi');
    $maCauGhiAm = (int) docChu($_POST, 'cau_ghi_am');
    $daGhiAm = false;
    $tepCu = null;
    // Chỉ nhận câu thuộc phần đang mở, lấy danh sách từ MySQL.
    foreach ($cacCau as $cau) {
        $maCau = $cau['id'];
        $luaChon = null;
        $baiViet = null;
        $maTep = null;
        if ($kyNang === 'speaking') {
            if ($maCau !== $maCauGhiAm) {
                continue;
            }
            kiemTra(isset($_FILES['ghi_am']), 'Thiếu bản ghi.');
            $maTep = luuGhiAm($_FILES['ghi_am'], $phan['deadline_at']);
            $tepCu = $cau['audio_asset_id'];
            $daGhiAm = true;
        } else {
            if (!isset($traLoi[$maCau])) {
                continue;
            }
            $noiDung = docChu($traLoi, $maCau);
            unset($traLoi[$maCau]);
            if ($kyNang === 'writing') {
                if ($noiDung === $cau['text_answer']) {
                    continue;
                }
                $baiViet = $noiDung;
            } else {
                if ($noiDung === $cau['chosen_option']) {
                    continue;
                }
                $luaChon = $noiDung;
                $cacLuaChon = layPhuongAn($cau['question_id']);
                kiemTra(isset($cacLuaChon['lua_chon'][$luaChon]), 'Lựa chọn không thuộc câu hỏi.');
            }
        }
        if ($cau['chosen_option'] === null && $cau['text_answer'] === null && $cau['audio_asset_id'] === null) {
            thucHien('INSERT INTO answers (submission_item_id, chosen_option, text_answer, audio_asset_id, updated_at)
                VALUES (?, ?, ?, ?, UTC_TIMESTAMP(3))', [$maCau, $luaChon, $baiViet, $maTep]);
        } else {
            thucHien('UPDATE answers SET chosen_option = ?, text_answer = ?, audio_asset_id = ?, updated_at = UTC_TIMESTAMP(3)
                WHERE submission_item_id = ?', [$luaChon, $baiViet, $maTep, $maCau]);
        }
    }
    kiemTra(!$traLoi && (!$maCauGhiAm || $daGhiAm), 'Câu trả lời không thuộc phần đang mở.');
    if ($thaoTac === 'tu-luu') {
        mysqli_commit($ketNoi);
        // Chỉ bỏ bản cũ khi MySQL đã xác nhận lưu bản thay thế.
        if ($tepCu && is_file($thuMucGhiAm . '/' . $tepCu . '.webm')) {
            unlink($thuMucGhiAm . '/' . $tepCu . '.webm');
        }
        exit('Đã lưu');
    }
    $tiepTheo = capNhatDongHo($ma, $thaoTac, $maPhanGui);
    if (!$tiepTheo) {
        daLuu('ket-qua&id=' . $ma, 'Đã chốt bài.');
    }
    daLuu('lam-bai&id=' . $ma, 'Đã lưu bài làm.');
}

mysqli_commit($ketNoi);
$conLai = motDong('SELECT TIMESTAMPDIFF(MICROSECOND, UTC_TIMESTAMP(3), ?) AS thoi_gian', [$phan['deadline_at']]);
require $thuMucGiaoDien . '/header.php';
?>
<div class="dong-ho">
    <strong><?php echo $phan['skill_name']; ?> · <span id="dong-ho" data-mili-giay="<?php echo (int) ($conLai['thoi_gian'] / 1000); ?>"></span></strong>
    · Hạn <?php echo gioVietNam($phan['deadline_at'], 'H:i:s'); ?>
    · <span id="tinh-trang" role="status">Sẵn sàng</span>
</div>
<p>Hết giờ sẽ tự chuyển phần. Bạn không thể quay lại phần đã đóng.</p>
<form method="post" id="bai-thi">
    <?php maBaoVe(); ?>
    <input type="hidden" name="ma_phan" value="<?php echo $phan['id']; ?>">
    <?php $nhomTruoc = 0;
    foreach ($cacCau as $cau) {
        $maCau = $cau['id'];
        if ($nhomTruoc !== $cau['group_id']) {
            $nhomTruoc = $cau['group_id']; ?>
            <article>
                <h2>Phần <?php echo $cau['part_number']; ?> · <?php echo hienThi($cau['ten_phan']); ?></h2>
                <?php hienNguLieu($cau); ?>
            </article>
        <?php } ?>
        <article>
            <h3>Câu <?php echo $cau['display_position']; ?>. <?php echo hienThi($cau['question_text']); ?></h3>
            <?php if (tracNghiem($kyNang)) {
                $phuongAn = layPhuongAn($cau['question_id']);
                foreach ($phuongAn['lua_chon'] as $chu => $noiDung) { ?>
                    <label class="lua-chon">
                        <input type="radio" name="tra_loi[<?php echo $maCau; ?>]" value="<?php echo $chu; ?>"
                            <?php if ($cau['chosen_option'] === $chu) { echo 'checked'; } ?>>
                        <?php echo $chu; ?>. <?php echo hienThi($noiDung); ?>
                    </label>
                <?php }
            } elseif ($kyNang === 'writing') { ?>
                <label>Bài viết<textarea rows="9" name="tra_loi[<?php echo $maCau; ?>]"><?php echo hienThi($cau['text_answer']); ?></textarea></label>
            <?php } else { ?>
                <p>Nhấn dừng để gửi bản ghi WebM (tối đa 2 MB). Hãy chờ báo đã lưu trước khi nộp.</p>
                <button type="button" data-cau="<?php echo $maCau; ?>">Bắt đầu ghi âm</button>
                <span><?php if ($cau['audio_asset_id']) { echo 'Đã có bản ghi'; } ?></span>
            <?php } ?>
        </article>
    <?php } ?>
    <button name="thao_tac" value="luu">Lưu bài</button>
    <button name="thao_tac" value="tiep" onclick="return confirm('Kết thúc kỹ năng này và chuyển tiếp?')">Kết thúc kỹ năng</button>
    <button class="xoa" name="thao_tac" value="nop" onclick="return confirm('Nộp toàn bài ngay cả khi còn phần chưa làm?')">Nộp toàn bài</button>
</form>
<script src="templates/assets/js/lam-bai.js" defer></script>
