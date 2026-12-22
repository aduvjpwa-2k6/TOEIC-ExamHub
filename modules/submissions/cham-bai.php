<?php
require_once __DIR__ . '/../../includes/luot-thi.php';
require_once __DIR__ . '/../../includes/cham-diem.php';

$bai = motDong("SELECT session_id, full_name FROM submissions
    JOIN session_candidates ON session_candidate_id = session_candidates.id
    JOIN users ON users.id = candidate_id JOIN exam_session_grader ON exam_session_id = session_id
    WHERE submissions.id = ? AND grader_id = ? AND submissions.status IN ('submitted','expired') FOR UPDATE",
    [$ma, $maNguoiDung]);
kiemTra($bai, 'Bài chưa chốt hoặc bạn không được phân công chấm.');
$cacPhan = cacPhanCuaLuot($ma);
if ($guiBieuMau) {
    $maKyNang = (int) docChu($_POST, 'ky_nang');
    $phanCham = null;
    foreach ($cacPhan as $phan) {
        if ($phan['ma_ky_nang'] == $maKyNang && !tracNghiem($phan['skill_code'])) {
            $phanCham = $phan;
        }
    }
    kiemTra($phanCham, 'Kỹ năng không hợp lệ.');
    $diem = motDong('SELECT * FROM grades WHERE submission_id = ? AND skill = ? FOR UPDATE', [$ma, $maKyNang]);
    kiemTra($diem && !$diem['published_at'], 'Điểm đã công bố hoặc không tìm thấy.');
    $cacCau = cauCuaPhan($ma, $phanCham['skill_id']);
    if ($thaoTac === 'cham') {
        $maCau = (int) docChu($_POST, 'cau');
        $cauCham = null;
        foreach ($cacCau as $cau) {
            if ($cau['id'] == $maCau) {
                $cauCham = $cau;
            }
        }
        kiemTra($cauCham, 'Câu không thuộc kỹ năng này.');
        luuPhieu($cauCham, $maNguoiDung);
        tongHopDiem($cacCau, $diem['id'], $maNguoiDung);
    } else {
        thucHien('UPDATE grades SET comment = ? WHERE id = ?', [docChu($_POST, 'nhan_xet_chung'), $diem['id']]);
        if ($thaoTac === 'cong-bo') {
            kiemTra($diem['status'] === 'final' && tongHopDiem($cacCau, $diem['id'], $maNguoiDung), 'Chưa chấm đủ câu.');
            thucHien('UPDATE grades SET published_at = UTC_TIMESTAMP(3) WHERE id = ?', [$diem['id']]);
        }
    }
    daLuu('cham-bai&id=' . $ma . '#phan-' . $maKyNang, 'Đã cập nhật kết quả.');
}
require $thuMucGiaoDien . '/header.php';
?>
<a href="?trang=theo-doi&id=<?php echo $bai['session_id']; ?>">← Theo dõi ca</a>
<h2><?php echo hienThi($bai['full_name']); ?></h2>
<?php foreach ($cacPhan as $phan) {
    $maKyNang = $phan['ma_ky_nang'];
    $diem = motDong('SELECT * FROM grades WHERE submission_id = ? AND skill = ?', [$ma, $maKyNang]);
    $daCongBo = $diem['published_at'];
    ?>
    <h2 id="phan-<?php echo $maKyNang; ?>"><?php echo $phan['skill_name']; ?> ·
        <?php if ($diem['status'] === 'final') {
            echo $diem['raw_score'] . '/' . $diem['max_score'];
        } else {
            echo 'Chờ chấm';
        } ?>
    </h2>
    <?php if (tracNghiem($phan['skill_code'])) { continue; }
    foreach (cauCuaPhan($ma, $phan['skill_id']) as $cau) {
        $bo = motDong('SELECT * FROM criteria_sets WHERE id = ?', [$cau['criteria_set_id']]);
        $cacMuc = danhSach('SELECT * FROM criteria WHERE set_id = ? ORDER BY position', [$bo['id']]);
        $phieu = phieuMoiNhat($cau['id']);
        $diemCu = '';
        $nhanXetCu = '';
        if ($phieu) {
            $diemCu = $phieu['raw_score'];
            $nhanXetCu = $phieu['comment'];
        } ?>
        <article>
            <h3>Câu <?php echo $cau['display_position']; ?>. <?php echo hienThi($cau['question_text']); ?></h3>
            <?php hienNguLieu($cau); ?>
            <b>Bài của thí sinh</b>
            <?php hienBaiLam($cau); ?>
            <form method="post">
                <?php maBaoVe(); ?>
                <input type="hidden" name="ky_nang" value="<?php echo $maKyNang; ?>">
                <input type="hidden" name="cau" value="<?php echo $cau['id']; ?>">
                <fieldset <?php if ($daCongBo) { echo 'disabled'; } ?>>
                    <legend><?php echo hienThi($bo['name']); ?> · Tối đa <?php echo $bo['max_raw']; ?> điểm</legend>
                    <?php if (!daTraLoi($cau)) { ?>
                        <p>Câu bỏ trống được ghi 0 điểm khi lưu phiếu.</p>
                    <?php } elseif (!$cacMuc) { ?>
                        <label>Điểm câu<input type="number" name="diem_chung" min="0" max="<?php echo $bo['max_raw']; ?>"
                            step="0.01" value="<?php echo $diemCu; ?>" required></label>
                    <?php } else {
                        foreach ($cacMuc as $muc) {
                            $chiTiet = ['score' => '', 'comment' => ''];
                            if ($phieu) {
                                $chiTiet = motDong('SELECT * FROM grade_details WHERE item_grade_id = ? AND criterion_id = ?',
                                                  [$phieu['id'], $muc['id']]);
                            } ?>
                            <b><?php echo hienThi($muc['name']); ?></b> · <?php echo hienThi($muc['description']); ?>
                            <div class="columns">
                                <label>Điểm trên <?php echo $muc['max_score']; ?>
                                    <input type="number" name="diem[<?php echo $muc['id']; ?>]" min="0" max="<?php echo $muc['max_score']; ?>"
                                        step="0.01" value="<?php echo $chiTiet['score']; ?>" required>
                                </label>
                                <label>Nhận xét tiêu chí<input name="nhan_xet[<?php echo $muc['id']; ?>]" value="<?php echo hienThi($chiTiet['comment']); ?>"></label>
                            </div>
                        <?php }
                    } ?>
                    <label>Nhận xét câu<textarea name="nhan_xet_cau"><?php echo hienThi($nhanXetCu); ?></textarea></label>
                    <?php if ($phieu) { ?><p><?php echo hienThi($phieu['full_name']); ?> đã chấm <?php echo $diemCu; ?> điểm.</p><?php } ?>
                    <?php if (!$daCongBo) { ?>
                        <button name="thao_tac" value="cham"><?php if ($phieu) { echo 'Chấm lại'; } else { echo 'Lưu phiếu chấm'; } ?></button>
                    <?php } ?>
                </fieldset>
            </form>
        </article>
    <?php } ?>
    <?php if ($daCongBo) { ?>
        <p>Đã công bố lúc <?php echo gioVietNam($daCongBo); ?> · <?php echo hienThi($diem['comment']); ?></p>
    <?php } else { ?>
        <form method="post">
            <?php maBaoVe(); ?>
            <input type="hidden" name="ky_nang" value="<?php echo $maKyNang; ?>">
            <label>Nhận xét chung phần <?php echo $phan['skill_name']; ?><textarea name="nhan_xet_chung"><?php echo hienThi($diem['comment']); ?></textarea></label>
            <button name="thao_tac" value="nhan-xet">Lưu nhận xét chung</button>
            <?php if ($diem['status'] === 'final') { ?>
                <button name="thao_tac" value="cong-bo" onclick="return confirm('Sau khi công bố sẽ không thể chấm lại. Tiếp tục?')">Công bố điểm <?php echo $phan['skill_name']; ?></button>
            <?php } ?>
        </form>
    <?php }
} ?>
