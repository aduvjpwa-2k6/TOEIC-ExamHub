<?php
if (!$ky) {
    chuyenTrang('dashboard.php?trang=quan-ly-ky-thi');
}
$tieuDeTrang = $ky['title'];
$cacCa = danhSach("SELECT c.*, e.title,
    (SELECT COUNT(*) FROM session_candidates WHERE session_id=c.id) so_thi_sinh,
    (SELECT GROUP_CONCAT(t.title ORDER BY t.id SEPARATOR ', ') FROM session_tests st
        JOIN tests t ON t.id=st.test_id WHERE st.session_id=c.id) de
    FROM exam_sessions c JOIN exams e ON e.id=c.exam_id
    WHERE c.exam_id=? ORDER BY c.start_join_time DESC, c.id DESC", [$maKy]);
require $thuMucGiaoDien . '/header.php';
?>
<div class="actions session-list-actions">
    <a href="?trang=quan-ly-ky-thi">← Danh sách kỳ thi</a>
    <a class="nut" href="?trang=ca-thi&amp;ky=<?= $maKy ?>&amp;che_do=them">+ Thêm ca thi</a>
</div>
<?php if (trim($ky['description'] ?? '') !== '') { ?><p><?= hienThi($ky['description']) ?></p><?php } ?>
<div class="sheet"><table>
<tr><th>Ca thi</th><th>Đề</th><th>Thời gian</th><th>Thí sinh</th><th>Trạng thái</th><th></th></tr>
<?php foreach ($cacCa as $ca) { ?>
<tr>
    <td><b><?= hienThi($ca['name']) ?></b><small><?= hienThi($ca['room']) ?></small></td>
    <td><?= hienThi($ca['de'] ?: 'Chưa gắn đề') ?></td>
    <td><?= gioVietNam($ca['start_join_time'], 'H:i d/m/Y') ?><br>→ <?= gioVietNam($ca['end_join_time'], 'H:i d/m/Y') ?></td>
    <td><?= $ca['so_thi_sinh'] ?></td><td><?= $ca['published_at'] ? 'Đã công bố' : 'Nháp' ?></td>
    <td><form method="post" class="actions" action="?trang=ca-thi&id=<?= $ca['id'] ?>">
        <a href="?trang=ca-thi&id=<?= $ca['id'] ?>"><?= $ca['published_at'] ? 'Chi tiết' : 'Sửa' ?></a>
        <?php if (!$ca['published_at']) { maBaoVe(); ?>
            <button name="thao_tac" value="cong-bo" onclick="return confirm('Công bố ca thi này?')">Công bố</button>
        <?php } ?>
    </form></td>
</tr>
<?php } ?>
</table></div>
<?php if (!$cacCa) { ?><p>Chưa có ca thi.</p><?php } ?>
