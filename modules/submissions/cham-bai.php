<?php
require_once __DIR__ . '/../../includes/luot-thi.php';
require_once __DIR__ . '/../../includes/cham-diem.php';

$bai = motDong("SELECT u.full_name, sc.exam_code, c.name AS ca_thi, e.title AS ky_thi, s.submitted_at, s.status
    FROM submissions s JOIN session_candidates sc ON s.session_candidate_id = sc.id
    JOIN users u ON u.id = sc.candidate_id JOIN exam_sessions c ON c.id = sc.session_id
    JOIN exams e ON e.id = c.exam_id JOIN exam_session_grader g ON g.exam_session_id = c.id
    WHERE s.id = ? AND g.grader_id = ? AND s.status IN ('submitted','expired')" . ($guiBieuMau ? ' FOR UPDATE' : ''),
    [$ma, $maNguoiDung]);
kiemTra($bai, 'Bài chưa chốt hoặc bạn không được phân công chấm.');
$tenKyNangCham = ['speaking' => 'Nói', 'writing' => 'Viết'];
$cacPhan = array_column(array_filter(cacPhanCuaLuot($ma), static fn ($phan) => isset($tenKyNangCham[$phan['skill_code']])),
    null, 'ma_ky_nang');
$urlBai = '?trang=cham-bai&id=' . $ma;
if ($guiBieuMau) {
    $maKyNang = (int) docChu($_POST, 'ky_nang');
    $phanCham = $cacPhan[$maKyNang] ?? null;
    kiemTra($phanCham, 'Kỹ năng không hợp lệ.');
    kiemTra(in_array($thaoTac, ['cham', 'nhan-xet', 'cong-bo'], true), 'Thao tác không hợp lệ.');
    $diem = motDong('SELECT * FROM grades WHERE submission_id = ? AND skill = ? FOR UPDATE', [$ma, $maKyNang]);
    kiemTra($diem && !$diem['published_at'], 'Điểm đã công bố hoặc không tìm thấy.');
    $cacCau = array_column(cauCuaPhan($ma, $phanCham['skill_id']), null, 'id');
    $maCau = (int) docChu($_POST, 'cau');
    $trangDich = 'cham-bai&id=' . $ma . '&ky=' . $maKyNang;
    if ($thaoTac === 'cham') {
        kiemTra(isset($cacCau[$maCau]), 'Câu không thuộc kỹ năng này.');
        luuPhieu($cacCau[$maCau], $maNguoiDung);
        tongHopDiem($cacCau, $diem['id'], $maNguoiDung);
        $trangDich .= '&cau=' . $maCau;
    } else {
        thucHien('UPDATE grades SET comment = ? WHERE id = ?', [docChu($_POST, 'nhan_xet_chung'), $diem['id']]);
        if ($thaoTac === 'cong-bo') {
            kiemTra($diem['status'] === 'final' && tongHopDiem($cacCau, $diem['id'], $maNguoiDung), 'Chưa chấm đủ câu.');
            thucHien('UPDATE grades SET published_at = UTC_TIMESTAMP(3) WHERE id = ?', [$diem['id']]);
        }
    }
    $thongBao = ['cham' => 'Đã lưu phiếu chấm.', 'nhan-xet' => 'Đã lưu nhận xét chung.', 'cong-bo' => 'Đã công bố điểm.'];
    daLuu($trangDich, $thongBao[$thaoTac]);
}

$diemTheoKyNang = array_column(danhSach('SELECT * FROM grades WHERE submission_id = ?', [$ma]), null, 'skill');
$maKyNang = (int) docChu($_GET, 'ky');
if (!isset($cacPhan[$maKyNang])) {
    $maKyNang = array_key_first($cacPhan);
    foreach ($cacPhan as $maPhan => $phan) {
        if (empty($diemTheoKyNang[$maPhan]['published_at'])) {
            $maKyNang = $maPhan;
            break;
        }
    }
}
$trangThaiCham = static function ($diem) {
    if (!$diem) {
        return ['Chưa có dữ liệu chấm', ''];
    }
    if ($diem['published_at']) {
        return ['Đã công bố', 'is-published'];
    }
    return $diem['status'] === 'final' ? ['Chờ công bố', 'is-ready'] : ['Chờ chấm', 'is-pending'];
};
$dinhDangDiem = static fn ($so) => rtrim(rtrim(number_format((float) $so, 2, ',', '.'), '0'), ',');
require $thuMucGiaoDien . '/header.php';
?>
<div class="grading-page">
    <a class="grading-back" href="?trang=cham-bai">← Danh sách chấm bài</a>
    <header class="grading-panel grading-context">
        <div>
            <h2><?= hienThi($bai['full_name']) ?></h2>
            <p><?= hienThi($bai['ky_thi']) ?> · <?= hienThi($bai['ca_thi']) ?></p>
        </div>
        <dl>
            <div><dt>Mã dự thi</dt><dd><?= hienThi($bai['exam_code']) ?></dd></div>
            <?php if ($bai['submitted_at']) { ?>
                <div>
                    <dt><?= $bai['status'] === 'expired' ? 'Hết giờ lúc' : 'Nộp lúc' ?></dt>
                    <dd><time datetime="<?= gioVietNam($bai['submitted_at'], 'c') ?>"><?= gioVietNam($bai['submitted_at'], 'H:i · d/m/Y') ?></time></dd>
                </div>
            <?php } ?>
        </dl>
    </header>

    <?php if (!$cacPhan) { ?>
        <div class="grading-panel grading-empty grading-overall">
            <h2>Bài thi này không có phần cần giảng viên chấm</h2>
        </div>
    <?php } else { ?>
        <nav class="grading-skills" aria-label="Kỹ năng cần chấm">
            <?php foreach ($cacPhan as $maPhan => $phan) {
                [$nhan, $mau] = $trangThaiCham($diemTheoKyNang[$maPhan] ?? null);
                ?>
                <a class="grading-skill" href="<?= hienThi($urlBai . '&ky=' . $maPhan) ?>" <?= $maPhan === $maKyNang ? 'aria-current="page"' : '' ?>>
                    <strong><?= $tenKyNangCham[$phan['skill_code']] ?></strong>
                    <span class="grading-badge <?= $mau ?>"><?= $nhan ?></span>
                </a>
            <?php } ?>
        </nav>
        <?php
        $phan = $cacPhan[$maKyNang];
        $tenPhan = $tenKyNangCham[$phan['skill_code']];
        $diem = $diemTheoKyNang[$maKyNang] ?? null;
        $urlPhan = $urlBai . '&ky=' . $maKyNang;
        $cacCau = array_column(cauCuaPhan($ma, $phan['skill_id']), null, 'id');
        $cacPhieu = [];
        foreach ($cacCau as $idCau => $cau) {
            $cacPhieu[$idCau] = phieuMoiNhat($idCau);
        }
        $soDaCham = count(array_filter($cacPhieu));
        $maCau = (int) docChu($_GET, 'cau');
        if (!isset($cacCau[$maCau])) {
            $maCau = array_key_first(array_filter($cacPhieu, static fn ($phieu) => !$phieu)) ?? array_key_first($cacCau);
        }
        ?>
        <section aria-labelledby="grading-section">
            <div class="grading-section-heading">
                <div>
                    <h2 id="grading-section">Phần <?= $tenPhan ?></h2>
                    <p class="grading-meta">Đã chấm <?= $soDaCham ?>/<?= count($cacCau) ?> câu</p>
                </div>
                <?php if ($diem && $diem['status'] === 'final') { ?>
                    <strong><?= $dinhDangDiem($diem['raw_score']) ?> / <?= $dinhDangDiem($diem['max_score']) ?> điểm</strong>
                <?php } ?>
            </div>
            <?php if (!$cacCau) { ?>
                <div class="grading-panel"><p>Phần <?= $tenPhan ?> không có câu hỏi.</p></div>
            <?php } else { ?>
                <nav class="grading-questions" aria-label="Câu hỏi phần <?= $tenPhan ?>">
                    <?php foreach ($cacCau as $idCau => $cau) {
                        $daCham = (bool) $cacPhieu[$idCau];
                        ?>
                        <a class="grading-question-link<?= $daCham ? ' is-graded' : '' ?>"
                            href="<?= hienThi($urlPhan . '&cau=' . $idCau) ?>"
                            aria-label="Câu <?= $cau['so_cau'] ?>, <?= $daCham ? 'đã chấm' : 'chưa chấm' ?>"
                            <?= $idCau === $maCau ? 'aria-current="page"' : '' ?>><?= $cau['so_cau'] ?>
                            <?php if ($daCham) { ?><span aria-hidden="true">✓</span><?php } ?>
                        </a>
                    <?php } ?>
                </nav>
                <?php
                $cau = $cacCau[$maCau];
                $phieu = $cacPhieu[$maCau];
                $daCongBo = $diem['published_at'] ?? null;
                ?>
                <div class="grading-work">
                    <article class="grading-panel grading-task">
                        <p class="grading-meta">Câu <?= $cau['so_cau'] ?> · Part <?= $cau['part_number'] ?></p>
                        <h3>Đề bài</h3>
                        <?php if ($cau['question_text']) { ?><p class="grading-prompt"><?= hienThi($cau['question_text']) ?></p><?php } ?>
                        <div class="grading-answer">
                            <h3>Bài làm của thí sinh</h3>
                            <?php hienBaiLam($cau); ?>
                        </div>
                        <?php if ($cau['instruction'] || $cau['passage_text'] || $cau['image_url'] || $cau['audio_url']) { ?>
                            <div class="grading-material">
                                <h3>Ngữ liệu</h3>
                                <?php hienNguLieu($cau); ?>
                            </div>
                        <?php } ?>
                    </article>
                    <?php require __DIR__ . '/phieu-cham.php'; ?>
                </div>
                <?php if ($daCongBo) { ?>
                    <div class="grading-panel grading-overall">
                        <h3>Nhận xét chung</h3>
                        <?php if (trim($diem['comment'] ?? '') !== '') { ?><p class="grading-remarks"><?= hienThi($diem['comment']) ?></p><?php } ?>
                        <p class="grading-meta">Đã công bố lúc <time datetime="<?= gioVietNam($daCongBo, 'c') ?>"><?= gioVietNam($daCongBo, 'H:i · d/m/Y') ?></time></p>
                    </div>
                <?php } elseif ($diem) { ?>
                    <form class="grading-panel grading-overall" method="post">
                        <?php maBaoVe(); ?>
                        <input type="hidden" name="ky_nang" value="<?= $maKyNang ?>">
                        <h3>Kết quả phần <?= $tenPhan ?></h3>
                        <label>Nhận xét chung<textarea name="nhan_xet_chung" rows="3"><?= hienThi($diem['comment']) ?></textarea></label>
                        <div class="grading-form-footer">
                            <?php if ($diem['status'] !== 'final') { ?><p class="grading-meta">Chấm đủ <?= count($cacCau) ?> câu để công bố điểm.</p><?php } ?>
                            <button class="grading-action grading-secondary" name="thao_tac" value="nhan-xet">Lưu nhận xét chung</button>
                            <?php if ($diem['status'] === 'final') { ?>
                                <button class="grading-action" name="thao_tac" value="cong-bo"
                                    onclick="return confirm('Sau khi công bố sẽ không thể chấm lại. Tiếp tục?')">Công bố điểm <?= $tenPhan ?></button>
                            <?php } ?>
                        </div>
                    </form>
                <?php } ?>
            <?php } ?>
        </section>
    <?php } ?>
</div>
