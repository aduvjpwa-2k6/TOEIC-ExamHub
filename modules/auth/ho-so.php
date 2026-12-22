<?php
if ($guiBieuMau) {
    $hoTen = batBuoc('ho_ten', 'Họ tên', 100);
    $matKhau = null;
    if (docChu($_POST, 'hien_tai') !== '' || docChu($_POST, 'moi') !== '') {
        kiemTra(docChu($_POST, 'moi') !== '' && docChu($_POST, 'hien_tai') !== '', 'Hãy nhập đủ hai mật khẩu.');
        kiemTra(password_verify($_POST['hien_tai'], $nguoiDung['password_hash']), 'Sai mật khẩu hiện tại.');
        $matKhau = password_hash($_POST['moi'], PASSWORD_DEFAULT);
    }
    thucHien('UPDATE users SET full_name = ?, password_hash = COALESCE(?, password_hash) WHERE id = ?',
        [$hoTen, $matKhau, $maNguoiDung]);
    if ($matKhau !== null) {
        mysqli_commit($ketNoi);
        dangXuat();
    }
    daLuu($trang, 'Đã lưu thông tin cá nhân.');
}
require $thuMucGiaoDien . '/header.php';
?>
<article class="profile-card">
    <form method="post">
        <?php maBaoVe(); ?>
        <label>Tên đăng nhập
            <input autocomplete="username" value="<?php echo hienThi($nguoiDung['username']); ?>" readonly>
        </label>
        <label>Họ tên
            <input name="ho_ten" autocomplete="name" maxlength="100" value="<?php echo hienThi($nguoiDung['full_name']); ?>" required>
        </label>
        <label>Mật khẩu hiện tại (khi cần đổi)
            <input type="password" name="hien_tai" autocomplete="current-password">
        </label>
        <label>Mật khẩu mới (bỏ trống nếu không đổi)
            <input type="password" name="moi" autocomplete="new-password">
        </label>
        <button>Lưu thay đổi</button>
    </form>
</article>
