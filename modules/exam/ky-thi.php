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
$cacKy = danhSach('SELECT * FROM exams WHERE created_by = ? ORDER BY id DESC', [$maNguoiDung]);
$phanCong = danhSach('SELECT exam_sessions.*, exams.title FROM exam_session_grader
    JOIN exam_sessions ON exam_session_id = exam_sessions.id JOIN exams ON exams.id = exam_id
    WHERE grader_id = ? ORDER BY start_join_time DESC', [$maNguoiDung]);
require $thuMucGiaoDien . '/header.php';
?>
<p>Chuẩn bị <a href="?trang=cau-hoi">câu hỏi</a>, <a href="?trang=tieu-chi">tiêu chí</a> và <a href="?trang=de-thi">đề thi</a> trước khi thêm ca.</p>
<article>
    <form method="post">
        <?php maBaoVe(); ?>
        <label>Tên kỳ thi<input name="ten" value="<?php echo hienThi($ky['title']); ?>" maxlength="200" required></label>
        <label>Mô tả<textarea name="mo_ta"><?php echo hienThi($ky['description']); ?></textarea></label>
        <?php if ($ma) { ?>
            <button>Lưu thay đổi</button><?php nutXoa(); ?><a href="?trang=quan-ly-ky-thi">Hủy</a>
        <?php } else { ?><button>Tạo kỳ thi</button><?php } ?>
    </form>
</article>
<h2>Kỳ thi của tôi</h2>
<?php if (!$cacKy) { echo '<p>Bạn chưa tạo kỳ thi nào.</p>'; }
foreach ($cacKy as $ky) {
    $cacCa = danhSach('SELECT * FROM exam_sessions WHERE exam_id = ? ORDER BY start_join_time', [$ky['id']]); ?>
    <article>
        <h2><?php echo hienThi($ky['title']); ?></h2>
        <p><?php echo hienThi($ky['description']); ?></p>
        <a class="nut" href="?trang=ca-thi&ky=<?php echo $ky['id']; ?>">Thêm ca thi</a>
        <a href="?trang=quan-ly-ky-thi&id=<?php echo $ky['id']; ?>">Sửa kỳ thi</a>
        <?php foreach ($cacCa as $ca) { ?>
            <p><b><?php echo hienThi($ca['name']); ?></b> · <?php echo gioVietNam($ca['start_join_time']); ?> ·
                <?php if ($ca['published_at']) { echo 'Đã công bố'; } else { echo 'Bản nháp'; } ?>
                · <a href="?trang=ca-thi&id=<?php echo $ca['id']; ?>">Cấu hình</a>
                · <a href="?trang=theo-doi&id=<?php echo $ca['id']; ?>">Theo dõi</a>
            </p>
        <?php } ?>
    </article>
<?php } ?>
<h2>Ca được giao chấm</h2>
<?php if (!$phanCong) { echo '<p>Chưa có ca được giao chấm.</p>'; }
foreach ($phanCong as $ca) { ?>
    <p><a href="?trang=theo-doi&id=<?php echo $ca['id']; ?>"><?php echo hienThi($ca['title']); ?> · <?php echo hienThi($ca['name']); ?></a> · <?php echo gioVietNam($ca['start_join_time']); ?></p>
<?php } ?>
