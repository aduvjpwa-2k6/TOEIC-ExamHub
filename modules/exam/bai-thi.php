<?php
require __DIR__ . '/pham-vi.php';
$dk = $trang === 'cham-bai' ? ' AND cho.submission_id IS NOT NULL' : '';
$cacBai = danhSach("SELECT s.id, u.full_name, sc.exam_code, c.name, c.title, c.grader_id, cho.submission_id
    $luot JOIN (SELECT c.id, c.name, e.title, g.grader_id $phamVi) c ON c.id = sc.session_id
    JOIN users u ON u.id = sc.candidate_id
    WHERE s.id IS NOT NULL $dk ORDER BY s.id DESC", $thamSo);
require $thuMucGiaoDien . '/header.php';
?>
<div class="sheet"><table>
<tr><th>Thí sinh</th><th>Kỳ thi / Ca thi</th><th>Trạng thái</th><th></th></tr>
<?php foreach ($cacBai as $bai) { ?>
<tr>
    <td><?= hienThi($bai['full_name']) ?><small><?= hienThi($bai['exam_code']) ?></small></td>
    <td><?= hienThi($bai['title']) ?><small><?= hienThi($bai['name']) ?></small></td>
    <td><?= $bai['submission_id'] ? 'Chờ chấm' : 'Đã chấm' ?></td>
    <td><?php if ($bai['grader_id']) { ?><a href="?trang=cham-bai&id=<?= $bai['id'] ?>"><?= $bai['submission_id'] ? 'Chấm bài' : 'Xem bài' ?></a><?php } ?></td>
</tr>
<?php } ?>
</table></div>
<?php if (!$cacBai) { ?><p><?= $dk ? 'Không có bài đang chờ bạn chấm.' : 'Chưa có bài nộp.' ?></p><?php } ?>
