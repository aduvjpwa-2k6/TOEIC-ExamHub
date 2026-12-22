<?php
require __DIR__ . '/pham-vi.php';
$cacCa = danhSach("SELECT ca.*, tk.tong, tk.nop, tk.cho_cham, tk.cho_cong_bo
    FROM (SELECT c.*, e.title, g.grader_id, e.created_by AS nguoi_quan_ly $phamVi) ca
    LEFT JOIN ($thongKeCa) tk ON tk.session_id = ca.id ORDER BY ca.start_join_time DESC", $thamSo);
require $thuMucGiaoDien . '/header.php';
?>
<div class="gv-stats">
    <article><strong><?= array_sum(array_column($cacCa, 'tong')) ?></strong>Thí sinh được gán</article>
    <article><strong><?= array_sum(array_column($cacCa, 'nop')) ?></strong>Đã nộp bài</article>
    <article><strong><?= array_sum(array_column($cacCa, 'cho_cham')) ?></strong>Chờ chấm · <a href="?trang=cham-bai">Chấm ngay</a></article>
</div>
<h2>Các ca thi</h2>
<div class="sheet"><table>
<tr><th>Ca thi</th><th>Kỳ thi</th><th>Thời gian</th><th>Tổng</th><th>Đã chốt</th><th>Cần chấm</th><th>Chờ công bố</th><th>Đã công bố</th><th>Thao tác</th></tr>
<?php foreach ($cacCa as $ca) { ?>
<tr>
    <td><?= hienThi($ca['name']) ?><small><?= hienThi($ca['room']) ?></small></td>
    <td><?= hienThi($ca['title']) ?><?= $ca['grader_id'] ? '<small>Được giao chấm</small>' : '' ?></td>
    <td><?= gioVietNam($ca['start_join_time'], 'H:i d/m/Y') ?><br>→ <?= gioVietNam($ca['end_join_time'], 'H:i d/m/Y') ?></td>
    <td><?= (int) $ca['tong'] ?></td><td><?= (int) $ca['nop'] ?></td><td><?= (int) $ca['cho_cham'] ?></td>
    <td><?= (int) $ca['cho_cong_bo'] ?></td><td><?= $ca['nop'] - $ca['cho_cham'] - $ca['cho_cong_bo'] ?></td>
    <td><div class="actions">
        <?php if ($ca['nguoi_quan_ly'] == $maNguoiDung) { ?>
            <a href="?trang=ca-thi&amp;id=<?= $ca['id'] ?>">Xem ca</a>
        <?php } ?>
        <?php if ($ca['grader_id']) { ?>
            <a href="?trang=cham-bai&amp;ky=<?= $ca['exam_id'] ?>&amp;ca=<?= $ca['id'] ?>">Xem bài thi</a>
        <?php } ?>
    </div></td>
</tr>
<?php } ?>
</table></div>
<?php if (!$cacCa) { ?><p>Chưa có ca thi.</p><?php } ?>
