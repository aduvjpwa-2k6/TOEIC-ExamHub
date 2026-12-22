<?php
if ($guiBieuMau) {
    $hoTen = batBuoc('ho_ten', 'Họ tên', 100);
    if (docChu($_POST, 'hien_tai') !== '' || docChu($_POST, 'moi') !== '') {
        kiemTra(docChu($_POST, 'moi') !== '' && docChu($_POST, 'hien_tai') !== '', 'Hãy nhập đủ hai mật khẩu.');
        kiemTra(password_verify($_POST['hien_tai'], $nguoiDung['password_hash']), 'Sai mật khẩu hiện tại.');
        $matKhau = password_hash($_POST['moi'], PASSWORD_DEFAULT);
        thucHien('UPDATE users SET full_name = ?, password_hash = ? WHERE id = ?', [$hoTen, $matKhau, $maNguoiDung]);
        mysqli_commit($ketNoi);
        dangXuat();
    }
    thucHien('UPDATE users SET full_name = ? WHERE id = ?', [$hoTen, $maNguoiDung]);
    daLuu($trang, 'Đã lưu họ tên.');
}
require $thuMucGiaoDien . '/header.php';
?>
<article>
    <h2><?php echo hienThi($nguoiDung['username']); ?> · <?php echo $tenVaiTro[$vaiTro]; ?></h2>
    <p>Ngày tạo tài khoản <?php echo gioVietNam($nguoiDung['created_at']); ?></p>
    <form method="post">
        <?php maBaoVe(); ?>
        <label>Họ và tên<input name="ho_ten" maxlength="100" value="<?php echo hienThi($nguoiDung['full_name']); ?>" required></label>
        <p>Để trống hai ô dưới nếu bạn chỉ sửa họ tên. Sau khi đổi mật khẩu, bạn cần đăng nhập lại.</p>
        <div class="columns">
            <label>Mật khẩu hiện tại<input type="password" name="hien_tai" autocomplete="current-password"></label>
            <label>Mật khẩu mới<input type="password" name="moi" autocomplete="new-password"></label>
        </div>
        <button>Lưu hồ sơ</button>
    </form>
</article>
