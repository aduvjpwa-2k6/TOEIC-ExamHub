<?php
$ky = ['title' => '', 'description' => ''];
if ($ma > 0) {
    $ky = motDong('SELECT * FROM exams WHERE id = ? AND created_by = ? FOR UPDATE', [$ma, $maNguoiDung]);
    kiemTra($ky, 'Bạn không quản lý kỳ thi này.');
}
if ($guiBieuMau) {
    if ($thaoTac === 'xoa') {
        kiemTra(!motDong('SELECT id FROM exam_sessions WHERE exam_id = ?', [$ma]), 'Kỳ thi vẫn còn ca thi.');
        thucHien('DELETE FROM exams WHERE id = ?', [$ma]);
    } else {
        $ten = batBuoc('ten', 'Tên kỳ thi', 200);
        $moTa = docChu($_POST, 'mo_ta');
        if ($ma > 0) {
            thucHien('UPDATE exams SET title = ?, description = ? WHERE id = ?', [$ten, $moTa, $ma]);
        } else {
            thucHien('INSERT INTO exams (title, description, created_by, created_at) VALUES (?, ?, ?, UTC_TIMESTAMP(3))',
                     [$ten, $moTa, $maNguoiDung]);
        }
    }
    daLuu($trang, 'Đã cập nhật kỳ thi.');
}
if (!$ma && !$themMoi) {
    $nutThem = 'Thêm kỳ thi';
    $cacKy = danhSach("SELECT e.*, (SELECT COUNT(*) FROM exam_sessions WHERE exam_id=e.id) so_ca,
        EXISTS(SELECT 1 FROM exam_sessions WHERE exam_id=e.id AND published_at IS NOT NULL) cong_bo,
        (SELECT GROUP_CONCAT(DISTINCT CONCAT(k.skill_name, ' ', ROUND(ts.limit_time/60, 2)+0) ORDER BY k.id SEPARATOR ' · ')
         FROM exam_sessions c JOIN session_tests st ON st.session_id=c.id
         JOIN test_skills ts ON ts.test_id=st.test_id JOIN skills k ON k.id=ts.skill_id
         WHERE c.exam_id=e.id) thoi_luong
        FROM exams e WHERE created_by=? ORDER BY id DESC", [$maNguoiDung]);
    require $thuMucGiaoDien . '/header.php';
    ?>
    <div class="sheet"><table>
        <tr><th>Tên kỳ thi</th><th>Thời lượng theo đề (phút)</th><th>Số ca</th><th>Trạng thái</th><th></th></tr>
        <?php foreach ($cacKy as $dong) { ?>
        <tr>
            <td><b><?= hienThi($dong['title']) ?></b><small><?= hienThi($dong['description']) ?></small></td>
            <td><?= hienThi($dong['thoi_luong'] ?? 'Chưa gắn đề') ?></td>
            <td><?= $dong['so_ca'] ?></td>
            <td><?= $dong['cong_bo'] ? 'Đã có ca công bố' : ($dong['so_ca'] ? 'Nháp' : 'Chưa có ca') ?></td>
            <td><div class="actions"><a href="?trang=quan-ly-ky-thi&id=<?= $dong['id'] ?>">Sửa</a>
            <a href="?trang=ca-thi&ky=<?= $dong['id'] ?>">Thêm ca</a></div></td>
        </tr>
        <?php } ?>
    </table></div>
    <?php if (!$cacKy) { ?><p>Bạn chưa tạo kỳ thi nào.</p><?php }
    return;
}
$tieuDeTrang = $ma ? 'Sửa kỳ thi' : 'Thêm kỳ thi';
require $thuMucGiaoDien . '/header.php';
?>
<article class="editor">
    <form method="post">
        <?php maBaoVe(); ?>
        <label>Tên kỳ thi<input name="ten" value="<?= hienThi($ky['title']) ?>" maxlength="200" required></label>
        <label>Mô tả<textarea name="mo_ta"><?= hienThi($ky['description']) ?></textarea></label>
        <p>Thời lượng từng kỹ năng được thiết lập trong <a href="?trang=de-thi">ngân hàng đề thi</a>.</p>
        <button>Lưu</button> <a class="nut cancel" href="?trang=quan-ly-ky-thi">Hủy</a>
        <?php if ($ma) { nutXoa(); } ?>
    </form>
</article>
