<?php
if (docChu($_GET, 'tim_cau') === '1') {
    $tu = docChu($_GET, 'q');
    $mau = '%' . $tu . '%';
    $kn = (int) docChu($_GET, 'skill');
    $phan = (int) docChu($_GET, 'part');
    $trangSo = max(1, (int) docChu($_GET, 'page'));
    $ketQua = danhSach("SELECT q.id question_id, q.question_text, q.question_group_id,
        k.skill_name, k.skill_code, p.part_number, n.passage_text passage, n.audio_url, n.image_url
        FROM questions q JOIN question_groups n ON n.id=q.question_group_id
        JOIN parts p ON p.id=n.part_id JOIN skills k ON k.id=p.skill_id
        WHERE (?=0 OR p.skill_id=?) AND (?=0 OR p.part_number=?)
        AND (q.id=? OR q.question_text LIKE ? OR n.passage_text LIKE ? OR ?='')
        ORDER BY p.skill_id, p.part_number, n.id, q.id LIMIT 11 OFFSET ?",
        [$kn, $kn, $phan, $phan, (int)$tu, $mau, $mau, $tu, ($trangSo-1)*10]);
    header('Content-Type: application/json; charset=utf-8');
    exit(json_encode(['items' => array_slice($ketQua, 0, 10), 'more' => count($ketQua)>10]));
}
$nutThem = 'Thêm đề thi';
$danhSachDe = danhSach("SELECT t.id, t.title,
    (SELECT COUNT(*) FROM session_tests WHERE test_id=t.id) so_ca,
    (SELECT GROUP_CONCAT(k.skill_name ORDER BY ts.position SEPARATOR ', ')
        FROM test_skills ts JOIN skills k ON k.id=ts.skill_id WHERE ts.test_id=t.id) ky_nang,
    (SELECT COUNT(*) FROM test_skills ts JOIN test_sections p ON p.test_skill_id=ts.id
        JOIN test_groups n ON n.test_section_id=p.id JOIN test_questions q ON q.group_id=n.id
        WHERE ts.test_id=t.id) so_cau
    FROM tests t WHERE t.created_by=? ORDER BY t.id DESC", [$maNguoiDung]);
require $thuMucGiaoDien . '/header.php';
?>
<div class="sheet"><table>
    <tr><th>Tên đề thi</th><th>Kỹ năng</th><th>Số câu</th><th>Số ca</th><th></th></tr>
    <?php foreach ($danhSachDe as $dong) { ?>
    <tr>
        <td><b><?= hienThi($dong['title']) ?></b></td><td><?= hienThi($dong['ky_nang']) ?></td>
        <td><?= $dong['so_cau'] ?></td><td><?= $dong['so_ca'] ?></td>
        <td><a href="?trang=de-thi&id=<?= $dong['id'] ?>"><?= $dong['so_ca'] ? 'Xem / Sao chép' : 'Sửa' ?></a></td>
    </tr>
    <?php } ?>
</table></div>
<?php if (!$danhSachDe) { ?><p>Bạn chưa tạo đề thi nào.</p><?php } ?>
