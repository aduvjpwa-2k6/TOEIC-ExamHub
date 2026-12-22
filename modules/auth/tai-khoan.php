<?php
if ($guiBieuMau) {
    if ($thaoTac === 'them' || $thaoTac === 'sua') {
        $ten = batBuoc('ten', 'Tên đăng nhập', 50);
        $hoTen = batBuoc('ho_ten', 'Họ tên', 100);
    }
    if ($thaoTac === 'them') {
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

        if ($thaoTac === 'xoa') {
            kiemTra($ma != $maNguoiDung, 'Bạn không thể xóa tài khoản đang đăng nhập.');
            // Khóa ngoại sẽ chặn xóa nếu người này đã có dữ liệu.
            try {
                thucHien('DELETE FROM users WHERE id = ?', [$ma]);
            } catch (mysqli_sql_exception $loi) {
                throw new Exception('Tài khoản đã được sử dụng. Hãy khóa tài khoản này.');
            }
        } elseif ($thaoTac === 'sua') {
            $trangThai = docChu($_POST, 'trang_thai');
            kiemTra(in_array($trangThai, ['0', '1'], true), 'Trạng thái không hợp lệ.');
            kiemTra($ma != $maNguoiDung || $trangThai === '1', 'Bạn không thể khóa tài khoản đang đăng nhập.');
            kiemTra(!motDong('SELECT id FROM users WHERE username = ? AND id <> ?', [$ten, $ma]),
                'Tên đăng nhập đã được sử dụng.');

            $matKhauMoi = null;
            if (docChu($_POST, 'mat_khau') !== '') {
                if ($ma == $maNguoiDung) {
                    kiemTra(password_verify($_POST['hien_tai'] ?? '', $nguoiDung['password_hash']),
                        'Sai mật khẩu hiện tại.');
                }
                $matKhauMoi = password_hash($_POST['mat_khau'], PASSWORD_DEFAULT);
            }
            thucHien('UPDATE users SET username = ?, full_name = ?, is_active = ?,
                      password_hash = COALESCE(?, password_hash) WHERE id = ?',
                      [$ten, $hoTen, $trangThai, $matKhauMoi, $ma]);
        } else {
            throw new Exception('Thao tác không hợp lệ.');
        }
    }
    daLuu($trang, 'Đã cập nhật danh sách tài khoản.');
}

$cheDo = docChu($_GET, 'che_do');
if ($cheDo === 'them' || $cheDo === 'sua') {
    $dangSua = $cheDo === 'sua';
    if ($dangSua) {
        $taiKhoan = motDong('SELECT username, full_name, role, is_active FROM users WHERE id = ?', [$ma]);
        kiemTra($taiKhoan, 'Tài khoản không tồn tại.');
    }
    $tieuDeTrang = $dangSua ? 'Sửa tài khoản' : 'Thêm tài khoản';
    require $thuMucGiaoDien . '/header.php';
?>
<article>
    <form method="post">
        <?php maBaoVe(); ?>
        <label>Họ tên
            <input name="ho_ten" maxlength="100" placeholder="Ví dụ: Nguyễn Văn An" value="<?php echo hienThi($taiKhoan['full_name'] ?? ''); ?>" required>
        </label>
        <label>Tên đăng nhập
            <input name="ten" maxlength="50" placeholder="Ví dụ: ts1" value="<?php echo hienThi($taiKhoan['username'] ?? ''); ?>" required>
        </label>
        <?php if ($dangSua) { ?>
            <p>Vai trò: <?php echo $tenVaiTro[$taiKhoan['role']]; ?></p>
            <label>Trạng thái
                <select name="trang_thai">
                    <option value="1" <?php if ($taiKhoan['is_active']) { echo 'selected'; } ?>>Hoạt động</option>
                    <option value="0" <?php if (!$taiKhoan['is_active']) { echo 'selected'; } ?>
                        <?php if ($ma == $maNguoiDung) { echo 'disabled'; } ?>>Đã khóa</option>
                </select>
            </label>
            <?php if ($ma == $maNguoiDung) { ?>
                <label>Mật khẩu hiện tại (khi đổi mật khẩu)
                    <input name="hien_tai" type="password" autocomplete="current-password">
                </label>
            <?php } ?>
            <label>Mật khẩu (bỏ trống nếu không đổi)
                <input name="mat_khau" type="password" autocomplete="new-password">
            </label>
        <?php } else { ?>
            <label>Mật khẩu ban đầu<input name="mat_khau" type="password" autocomplete="new-password" required></label>
            <label>Vai trò<select name="vai_tro">
                <option value="candidate">Thí sinh</option>
                <option value="lecturer">Giảng viên</option>
                <option value="admin">Quản trị viên</option>
            </select></label>
        <?php } ?>
        <button name="thao_tac" value="<?php echo $cheDo; ?>"><?php echo $dangSua ? 'Lưu' : 'Tạo tài khoản'; ?></button>
        <a class="nut cancel" href="?trang=quan-ly-tai-khoan">Hủy</a>
    </form>
</article>
<?php
    return;
}
$tuKhoa = docChu($_GET, 'q');
$danhSachNguoiDung = danhSach(
    'SELECT id, username, full_name, role, is_active FROM users
     WHERE LOCATE(?, username) > 0 OR LOCATE(?, full_name) > 0 ORDER BY id DESC',
    [$tuKhoa, $tuKhoa]
);
$hienNutThem = true;
require $thuMucGiaoDien . '/header.php';
?>
<form class="account-search" method="get" role="search">
    <input type="hidden" name="trang" value="quan-ly-tai-khoan">
    <input type="search" name="q" placeholder="Tìm tên / tài khoản" aria-label="Tìm theo họ tên hoặc tên đăng nhập" value="<?php echo hienThi($tuKhoa); ?>">
    <button>Tìm</button>
    <?php if ($tuKhoa !== '') { ?><a href="?trang=quan-ly-tai-khoan">Xem tất cả</a><?php } ?>
    <span><?php echo count($danhSachNguoiDung); ?> tài khoản</span>
</form>
<div class="sheet"><table>
    <tr><th>Họ tên</th><th>Tên đăng nhập</th><th>Vai trò</th><th>Trạng thái</th><th>Quản lý</th></tr>
    <?php foreach ($danhSachNguoiDung as $dong) { ?>
    <tr>
        <td><?php echo hienThi($dong['full_name']); ?></td><td><?php echo hienThi($dong['username']); ?></td>
        <td><span class="role"><?php echo $tenVaiTro[$dong['role']]; ?></span></td>
        <td><?php if ($dong['is_active']) { echo 'Hoạt động'; } else { echo 'Đã khóa'; } ?></td>
        <td>
            <form class="row-actions" method="post" action="?trang=quan-ly-tai-khoan&amp;id=<?php echo $dong['id']; ?>">
                <a href="?trang=quan-ly-tai-khoan&amp;che_do=sua&amp;id=<?php echo $dong['id']; ?>">Sửa</a>
                <?php if ($dong['id'] != $maNguoiDung) {
                    maBaoVe();
                    nutXoa();
                } ?>
            </form>
        </td>
    </tr>
    <?php } ?>
    <?php if (!$danhSachNguoiDung) { ?>
        <tr><td colspan="5">Không tìm thấy tài khoản.</td></tr>
    <?php } ?>
</table></div>
