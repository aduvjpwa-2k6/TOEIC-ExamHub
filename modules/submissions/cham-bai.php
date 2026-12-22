<?php
require_once __DIR__ . '/../../includes/luot-thi.php';
require_once __DIR__ . '/../../includes/cham-diem.php';

$khoaBai = $guiBieuMau ? ' FOR UPDATE' : '';
$bai = motDong("SELECT full_name, exam_code, session_id, c.exam_id, e.title, c.name, submissions.submitted_at
    FROM submissions JOIN session_candidates ON session_candidate_id = session_candidates.id
    JOIN users ON users.id = candidate_id JOIN exam_session_grader ON exam_session_id = session_id
    JOIN exam_sessions c ON c.id = session_id JOIN exams e ON e.id = c.exam_id
    WHERE submissions.id = ? AND grader_id = ? AND submissions.status IN ('submitted','expired')" . $khoaBai,
    [$ma, $maNguoiDung]);
kiemTra($bai, 'Bài chưa chốt hoặc bạn không được phân công chấm.');
$duoiCa = '&ky=' . $bai['exam_id'] . '&ca=' . $bai['session_id'] . '&' . http_build_query([
    'q' => tuKhoaCham(),
    'ky_nang' => max(0, (int) docChu($_GET, 'ky_nang')),
    'trang_thai' => locTrangThaiCham()
]);
$cacPhan = cacPhanCuaLuot($ma);
$diemTheoKyNang = array_column(danhSach('SELECT * FROM grades WHERE submission_id = ?', [$ma]), null, 'skill');
$loiLuu = '';
$maKyNangGui = 0;
$maCauGui = 0;
if ($guiBieuMau) {
    $maKyNangGui = (int) docChu($_POST, 'ky_nang');
    if ($thaoTac === 'cham') {
        $maCauGui = (int) docChu($_POST, 'cau');
    }
    try {
        $phanCham = null;
        foreach ($cacPhan as $phan) {
            if ($phan['ma_ky_nang'] == $maKyNangGui && !tracNghiem($phan['skill_code'])) {
                $phanCham = $phan;
                break;
            }
        }
        kiemTra($phanCham, 'Kỹ năng không hợp lệ.');
        kiemTra(in_array($thaoTac, ['cham', 'nhan-xet', 'cong-bo'], true), 'Thao tác không hợp lệ.');
        $diem = motDong('SELECT * FROM grades WHERE submission_id = ? AND skill = ? FOR UPDATE', [$ma, $maKyNangGui]);
        kiemTra($diem && !$diem['published_at'], 'Điểm đã công bố hoặc không tìm thấy.');
        $cacCau = cauCuaPhan($ma, $phanCham['skill_id']);
        $viTri = 'phan-' . $maKyNangGui;
        $thongBao = 'Đã lưu nhận xét chung.';
        if ($thaoTac === 'cham') {
            $cauCham = null;
            foreach ($cacCau as $cau) {
                if ($cau['id'] == $maCauGui) {
                    $cauCham = $cau;
                    break;
                }
            }
            kiemTra($cauCham, 'Câu không thuộc kỹ năng này.');
            luuPhieu($cauCham, $maNguoiDung);
            tongHopDiem($cacCau, $diem['id'], $maNguoiDung);
            $viTri = 'cau-' . $maCauGui;
            $thongBao = 'Đã lưu phiếu chấm câu ' . $cauCham['so_cau'] . '.';
        } else {
            thucHien('UPDATE grades SET comment = ? WHERE id = ?', [docChu($_POST, 'nhan_xet_chung'), $diem['id']]);
            if ($thaoTac === 'cong-bo') {
                kiemTra($diem['status'] === 'final' && tongHopDiem($cacCau, $diem['id'], $maNguoiDung), 'Chưa chấm đủ câu để công bố điểm.');
                thucHien('UPDATE grades SET published_at = UTC_TIMESTAMP(3) WHERE id = ?', [$diem['id']]);
                $thongBao = 'Đã công bố điểm phần ' . $phanCham['skill_name'] . '.';
            }
        }
        daLuu('cham-bai&id=' . $ma . $duoiCa . '#' . $viTri, $thongBao);
    } catch (Exception $loi) {
        mysqli_rollback($ketNoi);
        $loiLuu = $loi->getMessage();
        if ($loi instanceof mysqli_sql_exception) {
            error_log($loiLuu);
            $loiLuu = 'Không lưu được thay đổi. Hãy thử lại.';
        }
        http_response_code(422);
        $diemTheoKyNang = array_column(danhSach('SELECT * FROM grades WHERE submission_id = ?', [$ma]), null, 'skill');
    }
}
$phieuTheoCau = cacPhieuCuaBai($ma);
$chiTietTheoPhieu = chiTietPhieuCuaBai($ma);
$cacTrangThai = cacTrangThaiCham();
$tieuDeTrang = $bai['full_name'];
require $thuMucGiaoDien . '/header.php';
?>
<nav class="grading-path" aria-label="Đường dẫn chấm bài">
    <a href="?trang=cham-bai">Chấm bài</a><span aria-hidden="true">›</span>
    <a href="?trang=cham-bai&amp;ky=<?= $bai['exam_id'] ?>"><?= hienThi($bai['title']) ?></a><span aria-hidden="true">›</span>
    <a href="?trang=cham-bai<?= hienThi($duoiCa) ?>"><?= hienThi($bai['name']) ?></a>
</nav>
<p>Số báo danh <strong><?= hienThi($bai['exam_code']) ?></strong>
    <?php if ($bai['submitted_at']) { ?> · Chốt bài lúc <?= gioVietNam($bai['submitted_at'], 'H:i d/m/Y') ?><?php } ?>
</p>
<?php if ($loiLuu !== '') { ?>
    <p class="error" role="alert"><?= hienThi($loiLuu) ?>
        <?php if ($maCauGui > 0) { ?><a href="#cau-<?= $maCauGui ?>">Về câu đang chấm</a>
        <?php } elseif (isset($diemTheoKyNang[$maKyNangGui])) { ?><a href="#phan-<?= $maKyNangGui ?>">Về kỹ năng đang chấm</a><?php } ?>
    </p>
<?php } ?>
<nav class="grading-path grading-tabs" aria-label="Kỹ năng trong bài thi">
    <?php foreach ($cacPhan as $phan) { ?>
        <a href="#phan-<?= $phan['ma_ky_nang'] ?>"><?= hienThi($phan['skill_name']) ?></a>
    <?php } ?>
</nav>
<?php foreach ($cacPhan as $phan) {
    $maKyNang = $phan['ma_ky_nang'];
    $diem = $diemTheoKyNang[$maKyNang] ?? null;
    $tuDong = tracNghiem($phan['skill_code']);
    if (!$diem) { ?>
        <section class="grading-section" id="phan-<?= $maKyNang ?>">
            <h2><?= hienThi($phan['skill_name']) ?></h2>
            <p>Chưa có dữ liệu điểm cho kỹ năng này.</p>
        </section>
        <?php continue;
    }
    $daCongBo = $diem['published_at'];
    $trangThai = trangThaiDiem($diem);
    ?>
    <section class="grading-section" id="phan-<?= $maKyNang ?>">
        <h2><?= hienThi($phan['skill_name']) ?></h2>
        <?php if ($diem['status'] === 'final') { ?>
            <p><strong><?= hienThi($diem['raw_score']) ?>/<?= hienThi($diem['max_score']) ?> điểm</strong>
                · <?= $cacTrangThai[$trangThai] ?><?= $tuDong ? ' · Chấm tự động' : '' ?></p>
        <?php } ?>
        <?php if (!$tuDong) {
            $cacCau = cauCuaPhan($ma, $phan['skill_id']);
            $soDaCham = 0;
            foreach ($cacCau as $cau) {
                if (isset($phieuTheoCau[$cau['id']])) {
                    $soDaCham++;
                }
            }
            ?>
            <p><strong><?= $soDaCham ?>/<?= count($cacCau) ?> câu đã chấm</strong></p>
            <nav class="grading-path grading-questions" aria-label="Các câu phần <?= hienThi($phan['skill_name']) ?>">
                <?php foreach ($cacCau as $cau) { ?>
                    <a href="#cau-<?= $cau['id'] ?>" class="<?= isset($phieuTheoCau[$cau['id']]) ? 'graded' : '' ?>"
                        aria-label="Câu <?= $cau['so_cau'] ?>, <?= isset($phieuTheoCau[$cau['id']]) ? 'đã chấm' : 'chưa chấm' ?>"><?= $cau['so_cau'] ?></a>
                <?php } ?>
            </nav>
            <?php foreach ($cacCau as $cau) {
                require __DIR__ . '/phieu-cham-cau.php';
            } ?>
            <?php if ($daCongBo) { ?>
                <p>Đã công bố lúc <?= gioVietNam($daCongBo) ?></p>
                <?php if ($diem['comment']) { ?><p class="van-ban"><strong>Nhận xét chung</strong><br><?= hienThi($diem['comment']) ?></p><?php } ?>
            <?php } else {
                $nhanXetChung = $diem['comment'];
                if ($loiLuu !== '' && $maKyNangGui == $maKyNang && $maCauGui === 0) {
                    $nhanXetChung = docChu($_POST, 'nhan_xet_chung');
                }
                ?>
                <form method="post">
                    <?php maBaoVe(); ?>
                    <input type="hidden" name="ky_nang" value="<?= $maKyNang ?>">
                    <label>Nhận xét chung phần <?= hienThi($phan['skill_name']) ?>
                        <textarea name="nhan_xet_chung"><?= hienThi($nhanXetChung) ?></textarea>
                    </label>
                    <div class="actions">
                        <button name="thao_tac" value="nhan-xet">Lưu nhận xét chung</button>
                        <?php if ($diem['status'] === 'final') { ?>
                            <button name="thao_tac" value="cong-bo" onclick="return confirm('Sau khi công bố sẽ không thể chấm lại. Tiếp tục?')">Công bố điểm <?= hienThi($phan['skill_name']) ?></button>
                        <?php } ?>
                    </div>
                </form>
            <?php }
        } ?>
    </section>
<?php } ?>
