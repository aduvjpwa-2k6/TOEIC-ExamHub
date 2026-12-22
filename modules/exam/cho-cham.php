<?php
require __DIR__ . '/pham-vi.php';
$cacBai = danhSach("SELECT s.id, u.full_name, sc.exam_code, c.name, c.title, cho.submission_id
    $luot JOIN (SELECT c.id, c.name, e.title $phamVi) c ON c.id = sc.session_id
    JOIN users u ON u.id = sc.candidate_id
    WHERE cho.submission_id IS NOT NULL OR EXISTS (
        SELECT 1 FROM grades WHERE submission_id = s.id AND published_at IS NULL
    ) ORDER BY s.id DESC", $thamSo);
require $thuMucGiaoDien . '/header.php';
?>
<div class="sheet"><table>
<tr><th>Thí sinh</th><th>Kỳ thi / Ca thi</th><th>Trạng thái</th><th></th></tr>
<?php foreach ($cacBai as $bai) { ?>
<tr>
    <td><?= hienThi($bai['full_name']) ?><small><?= hienThi($bai['exam_code']) ?></small></td>
    <td><?= hienThi($bai['title']) ?><small><?= hienThi($bai['name']) ?></small></td>
    <td><?= $bai['submission_id'] ? 'Chờ chấm' : 'Chờ công bố' ?></td>
    <td><a href="?trang=cham-bai&id=<?= $bai['id'] ?>"><?= $bai['submission_id'] ? 'Chấm bài' : 'Xem điểm' ?></a></td>
</tr>
<?php } ?>
</table></div>
<?php if (!$cacBai) { ?><p>Không có bài chờ chấm hoặc chờ công bố.</p><?php } ?>
