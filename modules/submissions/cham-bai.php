<?php
require_once __DIR__ . '/../../includes/luot-thi.php';
require_once __DIR__ . '/../../includes/cham-diem.php';

$khoaBai = $guiBieuMau ? ' FOR UPDATE' : '';
$bai = motDong("SELECT full_name, exam_code, session_id, c.exam_id, e.title, c.name, submissions.submitted_at, submissions.status
    FROM submissions JOIN session_candidates ON session_candidate_id = session_candidates.id
    JOIN users ON users.id = candidate_id JOIN exam_session_grader ON exam_session_id = session_id
    JOIN exam_sessions c ON c.id = session_id JOIN exams e ON e.id = c.exam_id
    WHERE submissions.id = ? AND grader_id = ? AND submissions.status IN ('submitted','expired')" . $khoaBai,
    [$ma, $maNguoiDung]);
kiemTra($bai, 'Bài chưa chốt hoặc bạn không được phân công chấm.');
$tabChoCham = docChu($_GET, 'tab') === 'cho-cham';
$boLoc = '&' . http_build_query([
    'q' => tuKhoaCham(),
    'ky_nang' => max(0, (int) docChu($_GET, 'ky_nang')),
    'trang_thai' => locTrangThaiCham()
]);
$duoiCa = '&ky=' . $bai['exam_id'] . '&ca=' . $bai['session_id'];
$duoiDanhSach = ($tabChoCham ? '&tab=cho-cham' : $duoiCa) . $boLoc;
$duongDanBai = 'cham-bai&id=' . $ma . $duoiCa . $boLoc;
if ($tabChoCham) {
    $duongDanBai .= '&tab=cho-cham';
}
$cacPhan = array_column(cacPhanCuaLuot($ma), null, 'ma_ky_nang');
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
        $dichLuu = $duongDanBai . '&phan_cham=' . $maKyNangGui;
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
            $dichLuu .= '&cau=' . $maCauGui;
            $thongBao = 'Đã lưu phiếu chấm câu ' . $cauCham['so_cau'] . '.';
        } else {
            thucHien('UPDATE grades SET comment = ? WHERE id = ?', [docChu($_POST, 'nhan_xet_chung'), $diem['id']]);
            if ($thaoTac === 'cong-bo') {
                kiemTra($diem['status'] === 'final' && tongHopDiem($cacCau, $diem['id'], $maNguoiDung), 'Chưa chấm đủ câu để công bố điểm.');
                thucHien('UPDATE grades SET published_at = UTC_TIMESTAMP(3) WHERE id = ?', [$diem['id']]);
                $thongBao = 'Đã công bố điểm phần ' . tenKyNang($phanCham['skill_code']) . '.';
            }
        }
        daLuu($dichLuu, $thongBao);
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
$mauTrangThai = ['cho-cham' => 'is-pending', 'cho-cong-bo' => 'is-ready', 'da-cong-bo' => 'is-published'];
$maKyNang = (int) docChu($_GET, 'phan_cham');
if ($loiLuu !== '' && isset($cacPhan[$maKyNangGui])) {
    $maKyNang = $maKyNangGui;
}
if (!isset($cacPhan[$maKyNang])) {
    $maKyNang = array_key_first($cacPhan);
    foreach ($cacPhan as $maPhan => $phan) {
        if (!tracNghiem($phan['skill_code']) && empty($diemTheoKyNang[$maPhan]['published_at'])) {
            $maKyNang = $maPhan;
            break;
        }
    }
}
$tieuDeTrang = $bai['full_name'];
require $thuMucGiaoDien . '/header.php';
?>
<div class="grading-page">
    <nav class="grading-path" aria-label="Đường dẫn chấm bài">
        <a href="?trang=cham-bai">Chấm bài</a><span aria-hidden="true">›</span>
        <a href="?trang=cham-bai&amp;ky=<?= $bai['exam_id'] ?>"><?= hienThi($bai['title']) ?></a><span aria-hidden="true">›</span>
        <a href="?trang=cham-bai<?= hienThi($duoiCa . ($tabChoCham ? '' : $boLoc)) ?>"><?= hienThi($bai['name']) ?></a>
    </nav>
    <?php if ($tabChoCham) { ?>
        <a class="ui-button ui-button-quiet grading-queue-back" href="?trang=cham-bai<?= hienThi($duoiDanhSach) ?>">← Về danh sách chờ chấm</a>
    <?php } ?>
    <div class="grading-panel grading-context">
        <dl>
            <div><dt>Số báo danh</dt><dd><?= hienThi($bai['exam_code']) ?></dd></div>
            <?php if ($bai['submitted_at']) { ?>
                <div>
                    <dt><?= $bai['status'] === 'expired' ? 'Hết giờ lúc' : 'Nộp lúc' ?></dt>
                    <dd><time datetime="<?= gioVietNam($bai['submitted_at'], 'c') ?>"><?= gioVietNam($bai['submitted_at'], 'H:i · d/m/Y') ?></time></dd>
                </div>
            <?php } ?>
        </dl>
    </div>
    <?php if ($loiLuu !== '') { ?>
        <p class="error" role="alert"><?= hienThi($loiLuu) ?>
            <?php if ($maCauGui > 0) { ?><a href="#cau-<?= $maCauGui ?>">Về câu đang chấm</a>
            <?php } elseif (isset($cacPhan[$maKyNangGui])) { ?><a href="#phan-<?= $maKyNangGui ?>">Về kỹ năng đang chấm</a><?php } ?>
        </p>
    <?php } ?>
    <?php if (!$cacPhan) { ?>
        <p>Bài thi chưa có dữ liệu kỹ năng.</p>
        <?php echo '</div>'; return;
    } ?>
    <nav class="grading-skills" aria-label="Kỹ năng trong bài thi">
        <?php foreach ($cacPhan as $maPhan => $phan) {
            $diemPhan = $diemTheoKyNang[$maPhan] ?? null;
            $nhan = 'Chưa có dữ liệu điểm';
            $mau = '';
            if ($diemPhan) {
                $trangThai = trangThaiDiem($diemPhan);
                $nhan = tracNghiem($phan['skill_code']) ? 'Chấm tự động' : $cacTrangThai[$trangThai];
                $mau = $mauTrangThai[$trangThai];
            }
            ?>
            <a class="grading-skill" href="<?= hienThi('?trang=' . $duongDanBai . '&phan_cham=' . $maPhan) ?>"
                <?= $maPhan == $maKyNang ? 'aria-current="page"' : '' ?>>
                <strong><?= hienThi(tenKyNang($phan['skill_code'])) ?></strong><span class="grading-badge <?= $mau ?>"><?= $nhan ?></span>
            </a>
        <?php } ?>
    </nav>
    <?php
    $phan = $cacPhan[$maKyNang];
    $diem = $diemTheoKyNang[$maKyNang] ?? null;
    $tuDong = tracNghiem($phan['skill_code']);
    $tenPhan = hienThi(tenKyNang($phan['skill_code']));
    ?>
    <section id="phan-<?= $maKyNang ?>">
        <div class="grading-section-heading">
            <h2>Phần <?= $tenPhan ?></h2>
            <?php if ($diem && $diem['status'] === 'final') { ?>
                <div>
                    <strong><?= hienThi($diem['raw_score']) ?> / <?= hienThi($diem['max_score']) ?> điểm thô</strong>
                    <?php if ($diem['raw_score_scaled'] !== null) { ?>
                        <p class="grading-meta">TOEIC mô phỏng <?= (int) $diem['raw_score_scaled'] ?>/<?= (int) $diem['max_score_scaled'] ?></p>
                    <?php } ?>
                </div>
            <?php } ?>
        </div>
        <?php if (!$diem) { ?>
            <p>Chưa có dữ liệu điểm cho kỹ năng này.</p>
        <?php } elseif ($tuDong) { ?>
            <p>Điểm được chấm tự động khi chốt bài thi.</p>
        <?php } else {
            $daCongBo = $diem['published_at'];
            $cacCau = array_column(cauCuaPhan($ma, $phan['skill_id']), null, 'id');
            $soDaCham = 0;
            $cauChoCham = null;
            foreach ($cacCau as $idCau => $cau) {
                if (isset($phieuTheoCau[$idCau])) {
                    $soDaCham++;
                } elseif ($cauChoCham === null) {
                    $cauChoCham = $idCau;
                }
            }
            $maCau = (int) docChu($_GET, 'cau');
            if ($loiLuu !== '' && isset($cacCau[$maCauGui])) {
                $maCau = $maCauGui;
            }
            if (!isset($cacCau[$maCau])) {
                $maCau = $cauChoCham ?? array_key_first($cacCau);
            }
            $urlPhan = '?trang=' . $duongDanBai . '&phan_cham=' . $maKyNang;
            ?>
            <p class="grading-meta"><?= $soDaCham ?>/<?= count($cacCau) ?> câu đã chấm</p>
            <?php if ($maCau !== null) { ?>
                <nav class="grading-questions" aria-label="Câu hỏi phần <?= $tenPhan ?>">
                    <?php foreach ($cacCau as $idCau => $cau) {
                        $daCham = isset($phieuTheoCau[$idCau]);
                        ?>
                        <a class="grading-question-link<?= $daCham ? ' is-graded' : '' ?>"
                            href="<?= hienThi($urlPhan . '&cau=' . $idCau) ?>"
                            aria-label="Câu <?= $cau['so_cau'] ?>, <?= $daCham ? 'đã chấm' : 'chưa chấm' ?>"
                            <?= $idCau == $maCau ? 'aria-current="page"' : '' ?>><?= $cau['so_cau'] ?>
                            <?php if ($daCham) { ?><span aria-hidden="true">✓</span><?php } ?>
                        </a>
                    <?php } ?>
                </nav>
                <?php $cau = $cacCau[$maCau]; ?>
                <div class="grading-work" id="cau-<?= $maCau ?>">
                    <article class="grading-panel grading-task">
                        <p class="grading-meta">Câu <?= $cau['so_cau'] ?> · <?= hienThi($cau['ten_phan']) ?></p>
                        <h3>Đề bài</h3>
                        <?php if ($cau['question_text']) { ?><p class="grading-prompt"><?= hienThi($cau['question_text']) ?></p><?php } ?>
                        <?php if ($cau['instruction'] || $cau['passage_text'] || $cau['image_url'] || $cau['audio_url']) { ?>
                            <div class="grading-material">
                                <h3>Ngữ liệu</h3>
                                <?php hienNguLieu($cau); ?>
                            </div>
                        <?php } ?>
                    </article>
                    <div class="grading-response">
                        <section class="grading-panel grading-answer">
                            <h3>Bài làm của thí sinh</h3>
                            <?php hienBaiLam($cau); ?>
                        </section>
                        <?php require __DIR__ . '/phieu-cham.php'; ?>
                    </div>
                </div>
            <?php } ?>
            <?php if ($daCongBo) { ?>
                <div class="grading-panel grading-overall">
                    <h3>Kết quả phần <?= $tenPhan ?></h3>
                    <?php if ($diem['comment']) { ?><p class="grading-remarks"><?= hienThi($diem['comment']) ?></p><?php } ?>
                    <p class="grading-meta">Đã công bố lúc <?= gioVietNam($daCongBo) ?></p>
                </div>
            <?php } else {
                $nhanXetChung = $diem['comment'];
                if ($loiLuu !== '' && $maKyNangGui == $maKyNang && $maCauGui === 0) {
                    $nhanXetChung = docChu($_POST, 'nhan_xet_chung');
                }
                ?>
                <form class="grading-panel grading-overall" method="post">
                    <?php maBaoVe(); ?>
                    <input type="hidden" name="ky_nang" value="<?= $maKyNang ?>">
                    <h3>Kết quả phần <?= $tenPhan ?></h3>
                    <label>Nhận xét chung<textarea name="nhan_xet_chung" rows="3"><?= hienThi($nhanXetChung) ?></textarea></label>
                    <div class="grading-form-footer">
                        <button class="ui-button ui-button-outline grading-action" name="thao_tac" value="nhan-xet">Lưu nhận xét chung</button>
                        <?php if ($diem['status'] === 'final') { ?>
                            <button class="ui-button ui-button-primary grading-action" name="thao_tac" value="cong-bo"
                                onclick="return confirm('Sau khi công bố sẽ không thể chấm lại. Tiếp tục?')">Công bố điểm <?= $tenPhan ?></button>
                        <?php } ?>
                    </div>
                </form>
            <?php }
        } ?>
    </section>
</div>
