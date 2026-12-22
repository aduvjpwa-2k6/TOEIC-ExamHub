<?php
$locKyNang = max(0, (int) docChu($_GET, 'ky_nang'));
$locTrangThai = locTrangThaiCham();
$cacTrangThai = cacTrangThaiCham();
$duongDanCa = '?trang=cham-bai&ky=' . $maKyLoc . '&ca=' . $maCaLoc;
$boLoc = http_build_query(['q' => $tuKhoa, 'ky_nang' => $locKyNang, 'trang_thai' => $locTrangThai]);

$cacBai = danhSach("SELECT s.id, u.full_name, sc.exam_code, s.submitted_at, s.status,
    ($trangThaiBai) AS trang_thai_cham
    FROM submissions s JOIN session_candidates sc ON sc.id = s.session_candidate_id
    JOIN users u ON u.id = sc.candidate_id
    WHERE sc.session_id = ? AND s.status IN ('submitted','expired')
    ORDER BY FIELD(trang_thai_cham, 'cho-cham', 'cho-cong-bo', 'da-cong-bo'), s.submitted_at DESC, s.id DESC",
    [$maCaLoc]);

$cacKyNang = [];
$diemTheoBai = [];
$cacDiem = danhSach("SELECT d.*, k.skill_name, k.skill_code, EXISTS (
        SELECT 1 FROM attempt_item_grades p JOIN submission_items i ON i.id = p.submission_item_id
        JOIN test_questions q ON q.id = i.test_question_id
        JOIN test_groups tg ON tg.id = q.group_id JOIN test_sections ts ON ts.id = tg.test_section_id
        JOIN test_skills tk ON tk.id = ts.test_skill_id
        WHERE i.submission_id = s.id AND tk.skill_id = d.skill
    ) da_luu_phieu
    FROM grades d JOIN skills k ON k.id = d.skill JOIN submissions s ON s.id = d.submission_id
    JOIN session_candidates sc ON sc.id = s.session_candidate_id
    WHERE sc.session_id = ? AND s.status IN ('submitted','expired')
    ORDER BY d.skill", [$maCaLoc]);
foreach ($cacDiem as $diem) {
    $cacKyNang[$diem['skill']] = $diem['skill_name'];
    $diemTheoBai[$diem['submission_id']][$diem['skill']] = $diem;
}
?>
<h2>Bài thi trong ca</h2>
<div class="grading-counts">
    <span><strong><?= $caLoc['nop'] ?></strong> đã chốt</span>
    <span><strong><?= $caLoc['cho_cham'] ?></strong> cần chấm</span>
    <span><strong><?= $caLoc['cho_cong_bo'] ?></strong> chờ công bố</span>
    <span><strong><?= $caLoc['nop'] - $caLoc['cho_cham'] - $caLoc['cho_cong_bo'] ?></strong> đã công bố</span>
</div>
<form method="get" class="grading-filters">
    <input type="hidden" name="trang" value="cham-bai">
    <input type="hidden" name="ky" value="<?= $maKyLoc ?>">
    <input type="hidden" name="ca" value="<?= $maCaLoc ?>">
    <label>Thí sinh hoặc số báo danh
        <input type="search" name="q" value="<?= hienThi($tuKhoa) ?>" maxlength="150">
    </label>
    <label>Kỹ năng
        <select name="ky_nang">
            <option value="0">Tất cả kỹ năng</option>
            <?php foreach ($cacKyNang as $maKyNang => $ten) { ?>
                <option value="<?= $maKyNang ?>" <?= $locKyNang === (int) $maKyNang ? 'selected' : '' ?>><?= hienThi($ten) ?></option>
            <?php } ?>
        </select>
    </label>
    <label>Trạng thái
        <select name="trang_thai">
            <option value="">Tất cả trạng thái</option>
            <?php foreach ($cacTrangThai as $giaTri => $ten) { ?>
                <option value="<?= $giaTri ?>" <?= $locTrangThai === $giaTri ? 'selected' : '' ?>><?= $ten ?></option>
            <?php } ?>
        </select>
    </label>
    <button>Lọc bài thi</button>
    <?php if ($tuKhoa !== '' || $locKyNang || $locTrangThai !== '') { ?>
        <a href="<?= hienThi($duongDanCa) ?>">Đặt lại</a>
    <?php } ?>
</form>
<?php
$cacBaiHienThi = [];
foreach ($cacBai as $bai) {
    if ($tuKhoa !== '' && mb_stripos($bai['full_name'], $tuKhoa) === false && mb_stripos($bai['exam_code'], $tuKhoa) === false) {
        continue;
    }
    $cacDiemBai = $diemTheoBai[$bai['id']] ?? [];
    $trangThaiLoc = $bai['trang_thai_cham'];
    if ($locKyNang) {
        if (!isset($cacDiemBai[$locKyNang])) {
            continue;
        }
        $trangThaiLoc = trangThaiDiem($cacDiemBai[$locKyNang]);
    }
    if ($locTrangThai === '' || $trangThaiLoc === $locTrangThai) {
        $cacBaiHienThi[] = $bai;
    }
}
if (!$cacBaiHienThi) { ?>
    <p><?= $cacBai ? 'Không tìm thấy bài phù hợp với bộ lọc.' : 'Ca này chưa có bài đã chốt.' ?></p>
    <?php return;
} ?>
<div class="sheet"><table>
    <thead><tr><th>Thí sinh</th><th>Thời điểm chốt bài</th><th>Kỹ năng</th><th>Thao tác</th></tr></thead>
    <tbody>
    <?php foreach ($cacBaiHienThi as $bai) {
        $cacDiemBai = $diemTheoBai[$bai['id']] ?? [];
        $trangThai = $bai['trang_thai_cham'];
        $nhanNut = 'Xem kết quả';
        if ($trangThai === 'cho-cham') {
            $nhanNut = 'Chấm bài';
            foreach ($cacDiemBai as $diem) {
                if ($diem['da_luu_phieu']) {
                    $nhanNut = 'Tiếp tục chấm';
                    break;
                }
            }
        } elseif ($trangThai === 'cho-cong-bo') {
            $nhanNut = 'Xem và công bố';
        }
        $duongDanBai = $duongDanCa . '&id=' . $bai['id'] . '&' . $boLoc;
        if ($locKyNang) {
            $duongDanBai .= '&phan_cham=' . $locKyNang;
        }
        ?>
        <tr>
            <td><strong><?= hienThi($bai['full_name']) ?></strong><small><?= hienThi($bai['exam_code']) ?></small></td>
            <td><?= $bai['submitted_at'] ? gioVietNam($bai['submitted_at'], 'H:i d/m/Y') : '—' ?>
                <small><?= $bai['status'] === 'expired' ? 'Hết giờ' : 'Đã nộp' ?></small></td>
            <td><ul class="grading-skill-statuses">
                <?php foreach ($cacDiemBai as $diem) {
                    $trangThaiKyNang = trangThaiDiem($diem); ?>
                    <li><strong><?= hienThi($diem['skill_name']) ?></strong> ·
                        <?= $trangThaiKyNang === 'cho-cham' && $diem['da_luu_phieu'] ? 'Đang chấm' : $cacTrangThai[$trangThaiKyNang] ?>
                        <?php if ($trangThaiKyNang === 'da-cong-bo' && tracNghiem($diem['skill_code'])) { ?><small>Chấm tự động</small><?php } ?>
                    </li>
                <?php } ?>
            </ul></td>
            <td><a href="<?= hienThi($duongDanBai) ?>"><?= $nhanNut ?></a></td>
        </tr>
    <?php } ?>
    </tbody>
</table></div>
