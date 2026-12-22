<?php
if (docChu($_GET, 'bo_tieu_chi') === '1') {
    header('Content-Type: application/json; charset=utf-8');
    exit(json_encode(danhSachBoTieuChi()));
}
if (docChu($_GET, 'tim_cau') === '1') {
    $tu = docChu($_GET, 'q');
    $mau = '%' . $tu . '%';
    $kn = (int) docChu($_GET, 'skill');
    $phan = (int) docChu($_GET, 'part');
    $trangSo = max(1, (int) docChu($_GET, 'page'));
    $nhom = (int) docChu($_GET, 'nhom');
    $nhom9 = cauTrucNhom9();
    $cotBoMacDinh = $nhom9 ? 'criteria_set_id' : 'default_criteria_set_id';
    $cotAudio = $nhom9 ? 'audio' : 'audio_url';
    $cotAnh = $nhom9 ? 'image' : 'image_url';
    $gioiHan = '';
    $thamSo = [$kn, $kn, $phan, $phan, $nhom, $nhom, (int) $tu, $mau, $mau, $tu];
    if (!$nhom) {
        $gioiHan = ' LIMIT 11 OFFSET ?';
        $thamSo[] = ($trangSo - 1) * 10;
    }
    $ketQua = danhSach("SELECT q.id question_id, q.question_text, q.question_group_id,
        q.$cotBoMacDinh AS criteria_set_id,
        k.skill_name, k.skill_code, p.part_number, n.passage_text passage, n.$cotAudio AS audio_url, n.$cotAnh AS image_url
        FROM questions q JOIN question_groups n ON n.id=q.question_group_id
        JOIN parts p ON p.id=n.part_id JOIN skills k ON k.id=p.skill_id
        WHERE (?=0 OR p.skill_id=?) AND (?=0 OR p.part_number=?)
        AND (?=0 OR n.id=?) AND (q.id=? OR q.question_text LIKE ? OR n.passage_text LIKE ? OR ?='')
        ORDER BY p.skill_id, p.part_number, n.id, q.id" . $gioiHan, $thamSo);
    foreach ($ketQua as &$dong) {
        $dong['la_nhom'] = soCauTrongNhom($dong) !== null;
    }
    unset($dong);
    header('Content-Type: application/json; charset=utf-8');
    exit(json_encode(['items' => $nhom > 0 ? $ketQua : array_slice($ketQua, 0, 10), 'more' => $nhom <= 0 && count($ketQua) > 10]));
}
$nutThem = 'Thêm đề thi';
$tuKhoaDe = docChu($_GET, 'tu_khoa');
$locKyNang = (int) docChu($_GET, 'ky_nang');
$cacKyNang = danhSach('SELECT id, skill_code FROM skills ORDER BY id');
$danhSachDe = danhSach("SELECT t.id, t.title,
    (SELECT COUNT(*) FROM session_tests WHERE test_id=t.id) so_ca,
    (SELECT GROUP_CONCAT(CONCAT(UPPER(LEFT(k.skill_code, 1)), SUBSTRING(k.skill_code, 2)) ORDER BY ts.position SEPARATOR ', ')
        FROM test_skills ts JOIN skills k ON k.id=ts.skill_id WHERE ts.test_id=t.id) ky_nang,
    (SELECT COUNT(*) FROM test_skills ts JOIN test_sections p ON p.test_skill_id=ts.id
        JOIN test_groups n ON n.test_section_id=p.id JOIN test_questions q ON q.group_id=n.id
        WHERE ts.test_id=t.id) so_cau
    FROM tests t WHERE t.created_by=? AND t.title LIKE ? AND (? = 0 OR EXISTS (
        SELECT 1 FROM test_skills ts WHERE ts.test_id=t.id AND ts.skill_id=?
    )) ORDER BY t.id DESC", [$maNguoiDung, '%' . $tuKhoaDe . '%', $locKyNang, $locKyNang]);
require $thuMucGiaoDien . '/header.php';
?>
<form class="filters" method="get">
    <input type="hidden" name="trang" value="de-thi">
    <label>Tên đề<input type="search" name="tu_khoa" value="<?= hienThi($tuKhoaDe) ?>"></label>
    <label>Có kỹ năng<select name="ky_nang">
        <option value="0">Tất cả</option>
        <?php foreach ($cacKyNang as $kyNang) { ?>
        <option value="<?= $kyNang['id'] ?>" <?= $kyNang['id'] == $locKyNang ? 'selected' : '' ?>><?= hienThi(tenKyNang($kyNang['skill_code'])) ?></option>
        <?php } ?>
    </select></label>
    <button>Lọc đề thi</button>
</form>
<div class="sheet"><table>
    <tr><th>Tên đề thi</th><th>Kỹ năng</th><th>Số câu</th><th>Số ca</th><th>Thao tác</th></tr>
    <?php foreach ($danhSachDe as $dong) { ?>
    <tr>
        <td><b><?= hienThi($dong['title']) ?></b></td><td><?= hienThi($dong['ky_nang']) ?></td>
        <td><?= $dong['so_cau'] ?></td><td><?= $dong['so_ca'] ?></td>
        <td><a href="?trang=de-thi&amp;id=<?= $dong['id'] ?>&amp;<?= hienThi(http_build_query(['ky_nang' => $locKyNang, 'tu_khoa' => $tuKhoaDe])) ?>"><?= $dong['so_ca'] ? 'Xem chi tiết' : 'Sửa' ?></a></td>
    </tr>
    <?php } ?>
</table></div>
<?php if (!$danhSachDe) { ?><p>Không có đề thi phù hợp.</p><?php } ?>
