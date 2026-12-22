<?php
require __DIR__ . '/pham-vi.php';
$thongKe = "SELECT sc.session_id, COUNT(*) tong, COUNT(s.id) nop, COUNT(cho.submission_id) cho_cham
    $luot GROUP BY sc.session_id";
$cacCa = danhSach("SELECT ca.*, tk.tong, tk.nop, tk.cho_cham
    FROM (SELECT c.*, e.title, g.grader_id $phamVi) ca
    LEFT JOIN ($thongKe) tk ON tk.session_id = ca.id ORDER BY ca.start_join_time DESC", $thamSo);
require $thuMucGiaoDien . '/header.php';
?>
<div class="gv-stats">
    <article><strong><?= array_sum(array_column($cacCa, 'tong')) ?></strong>Thí sinh được gán</article>
    <article><strong><?= array_sum(array_column($cacCa, 'nop')) ?></strong>Đã nộp bài</article>
    <article><strong><?= array_sum(array_column($cacCa, 'cho_cham')) ?></strong>Chờ chấm · <a href="?trang=cham-bai">Chấm ngay</a></article>
</div>
<h2>Các ca thi</h2>
<div class="sheet"><table>
<tr><th>Ca thi</th><th>Kỳ thi</th><th>Thời gian</th><th>Tổng</th><th>Đã nộp</th><th>Chờ chấm</th><th>Đã chấm</th></tr>
<?php foreach ($cacCa as $ca) { ?>
<tr>
    <td><a href="?trang=theo-doi&id=<?= $ca['id'] ?>"><?= hienThi($ca['name']) ?></a><small><?= hienThi($ca['room']) ?></small></td>
    <td><?= hienThi($ca['title']) ?><?= $ca['grader_id'] ? '<small>Được giao chấm</small>' : '' ?></td>
    <td><?= gioVietNam($ca['start_join_time'], 'H:i d/m/Y') ?><br>→ <?= gioVietNam($ca['end_join_time'], 'H:i d/m/Y') ?></td>
    <td><?= (int)$ca['tong'] ?></td><td><?= (int)$ca['nop'] ?></td><td><?= (int)$ca['cho_cham'] ?></td><td><?= $ca['nop'] - $ca['cho_cham'] ?></td>
</tr>
<?php } ?>
</table></div>
<?php if (!$cacCa) { ?><p>Chưa có ca thi.</p><?php } ?>
