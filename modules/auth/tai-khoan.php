<?php
if ($guiBieuMau) {
    if ($thaoTac === 'them') {
        $ten = batBuoc('ten', 'Tên đăng nhập', 50);
        $hoTen = batBuoc('ho_ten', 'Họ tên', 100);
        $quyen = docChu($_POST, 'vai_tro');
        kiemTra(isset($tenVaiTro[$quyen]), 'Vai trò không hợp lệ.');
        kiemTra(!motDong('SELECT id FROM users WHERE username = ?', [$ten]), 'Tên đăng nhập đã được sử dụng.');
        kiemTra(docChu($_POST, 'mat_khau') !== '', 'Thiếu mật khẩu.');
        $matKhau = password_hash($_POST['mat_khau'], PASSWORD_DEFAULT);
        thucHien('INSERT INTO users (username, full_name, role, password_hash, created_at)
                  VALUES (?, ?, ?, ?, UTC_TIMESTAMP(3))', [$ten, $hoTen, $quyen, $matKhau]);
    } else {
        $taiKhoan = motDong('SELECT id FROM users WHERE id = ? FOR UPDATE', [$ma]);
        kiemTra($taiKhoan, 'Tài khoản không tồn tại.');
        kiemTra($ma != $maNguoiDung, 'Hãy dùng hồ sơ cá nhân để thay đổi thông tin của bạn.');
        if ($thaoTac === 'xoa') {
            // Khóa ngoại sẽ chặn xóa nếu người này đã có dữ liệu.
            try {
                thucHien('DELETE FROM users WHERE id = ?', [$ma]);
            } catch (mysqli_sql_exception $loi) {
                throw new Exception('Tài khoản đã được sử dụng. Hãy khóa tài khoản này.');
            }
        } elseif ($thaoTac === 'dat-lai') {
            kiemTra(docChu($_POST, 'mat_khau') !== '', 'Hãy nhập mật khẩu mới.');
            $matKhau = password_hash($_POST['mat_khau'], PASSWORD_DEFAULT);
            thucHien('UPDATE users SET password_hash = ? WHERE id = ?', [$matKhau, $ma]);
        } elseif ($thaoTac === 'khoa' || $thaoTac === 'mo') {
            $hoatDong = 0;
            if ($thaoTac === 'mo') {
                $hoatDong = 1;
            }
            thucHien('UPDATE users SET is_active = ? WHERE id = ?', [$hoatDong, $ma]);
        }
    }
    daLuu($trang, 'Đã cập nhật danh sách tài khoản.');
}
$danhSachNguoiDung = danhSach('SELECT id, username, full_name, role, is_active FROM users ORDER BY id DESC');
require $thuMucGiaoDien . '/header.php';
?>
<article>
    <h2>Thêm tài khoản</h2>
    <form method="post">
        <?php maBaoVe(); ?>
        <div class="columns">
            <label>Tên đăng nhập<input name="ten" maxlength="50" required></label>
            <label>Họ và tên<input name="ho_ten" maxlength="100" required></label>
            <label>Mật khẩu ban đầu<input name="mat_khau" type="password" autocomplete="new-password" required></label>
            <label>Vai trò<select name="vai_tro">
                <option value="candidate">Thí sinh</option>
                <option value="lecturer">Giảng viên</option>
                <option value="admin">Quản trị viên</option>
            </select></label>
        </div>
        <button name="thao_tac" value="them">Tạo tài khoản</button>
    </form>
</article>
<h2><?php echo count($danhSachNguoiDung); ?> tài khoản</h2>
<div class="sheet"><table>
    <tr><th>Họ tên</th><th>Tên đăng nhập</th><th>Vai trò</th><th>Trạng thái</th><th>Quản lý</th></tr>
    <?php foreach ($danhSachNguoiDung as $dong) { ?>
    <tr>
        <td><?php echo hienThi($dong['full_name']); ?></td><td><?php echo hienThi($dong['username']); ?></td>
        <td><?php echo $tenVaiTro[$dong['role']]; ?></td>
        <td><?php if ($dong['is_active']) { echo 'Hoạt động'; } else { echo 'Đã khóa'; } ?></td>
        <td><?php if ($dong['id'] != $maNguoiDung) { ?>
            <form method="post" action="?trang=quan-ly-tai-khoan&id=<?php echo $dong['id']; ?>">
                <?php maBaoVe(); ?>
                <?php if ($dong['is_active']) { ?>
                    <button name="thao_tac" value="khoa">Khóa</button>
                <?php } else { ?>
                    <button name="thao_tac" value="mo">Mở khóa</button>
                <?php } ?>
                <?php nutXoa(); ?>
                <details><summary>Đặt lại mật khẩu</summary>
                    <input name="mat_khau" type="password" placeholder="Mật khẩu mới" autocomplete="new-password">
                    <button name="thao_tac" value="dat-lai">Lưu mật khẩu</button>
                </details>
            </form>
        <?php } else { ?><a href="?trang=ho-so">Hồ sơ của bạn</a><?php } ?></td>
    </tr>
    <?php } ?>
</table></div>
