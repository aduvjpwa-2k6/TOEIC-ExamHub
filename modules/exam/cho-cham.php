<?php
require_once __DIR__ . '/../../includes/cham-diem.php';
$tabChoCham = docChu($_GET, 'tab') === 'cho-cham';
$maKyLoc = $tabChoCham ? 0 : (int) docChu($_GET, 'ky');
$maCaLoc = $tabChoCham ? 0 : (int) docChu($_GET, 'ca');
require __DIR__ . '/pham-vi.php';

$cacCa = danhSach("SELECT c.id, c.exam_id, c.name, c.room, c.start_join_time, e.title,
    COALESCE(tk.nop, 0) nop, COALESCE(tk.cho_cham, 0) cho_cham, COALESCE(tk.cho_cong_bo, 0) cho_cong_bo
    $noiCa
    LEFT JOIN ($thongKeCa) tk ON tk.session_id = c.id
    $dieuKienCa
    ORDER BY (COALESCE(tk.cho_cham, 0) + COALESCE(tk.cho_cong_bo, 0) > 0) DESC, c.start_join_time DESC, c.id DESC",
    $thamSo);

$caLoc = null;
$kyLoc = null;
$tuKhoa = tuKhoaCham();
if ($maCaLoc > 0 || $maKyLoc > 0) {
    kiemTra($cacCa, 'Bạn không được phân công chấm kỳ thi hoặc ca thi này.');
    $kyLoc = $cacCa[0];
    $maKyLoc = (int) $kyLoc['exam_id'];
}
if ($maCaLoc > 0) {
    $caLoc = $cacCa[0];
}
$tieuDeTrang = 'Chấm bài';
require $thuMucGiaoDien . '/header.php';
?>
<nav class="ui-tabs" aria-label="Danh sách chấm bài">
    <a href="?trang=cham-bai" <?= !$tabChoCham ? 'aria-current="page"' : '' ?>>Theo kỳ thi</a>
    <a href="?trang=cham-bai&amp;tab=cho-cham" <?= $tabChoCham ? 'aria-current="page"' : '' ?>>
        Chờ chấm<?php if (!$maKyLoc && !$maCaLoc) { ?> <span class="ui-badge"><?= array_sum(array_column($cacCa, 'cho_cham')) ?></span><?php } ?>
    </a>
</nav>
<?php if ($tabChoCham) {
    require __DIR__ . '/bai-trong-ca.php';
    return;
} ?>
<?php if ($kyLoc) { ?>
    <nav class="grading-path" aria-label="Đường dẫn chấm bài">
        <a href="?trang=cham-bai">Kỳ thi</a>
        <span aria-hidden="true">›</span>
        <a href="?trang=cham-bai&amp;ky=<?= $maKyLoc ?>"><?= hienThi($kyLoc['title']) ?></a>
        <?php if ($caLoc) { ?>
            <span aria-hidden="true">›</span><span aria-current="page"><?= hienThi($caLoc['name']) ?></span>
        <?php } ?>
    </nav>
<?php } ?>
<?php
if ($caLoc) {
    require __DIR__ . '/bai-trong-ca.php';
    return;
}

$cacKy = [];
foreach ($cacCa as $ca) {
    $maKy = $ca['exam_id'];
    if (!isset($cacKy[$maKy])) {
        $cacKy[$maKy] = ['title' => $ca['title'], 'so_ca' => 0, 'nop' => 0, 'cho_cham' => 0, 'cho_cong_bo' => 0];
    }
    $cacKy[$maKy]['so_ca']++;
    $cacKy[$maKy]['nop'] += $ca['nop'];
    $cacKy[$maKy]['cho_cham'] += $ca['cho_cham'];
    $cacKy[$maKy]['cho_cong_bo'] += $ca['cho_cong_bo'];
}
?>
<h2><?= $kyLoc ? 'Chọn ca thi' : 'Chọn kỳ thi' ?></h2>
<form method="get" class="grading-filters">
    <input type="hidden" name="trang" value="cham-bai">
    <?php if ($kyLoc) { ?><input type="hidden" name="ky" value="<?= $maKyLoc ?>"><?php } ?>
    <label><?= $kyLoc ? 'Tên ca thi hoặc phòng' : 'Tên kỳ thi' ?>
        <input type="search" name="q" value="<?= hienThi($tuKhoa) ?>" maxlength="150">
    </label>
    <button>Tìm kiếm</button>
</form>
<?php
$cacDong = [];
if ($kyLoc) {
    foreach ($cacCa as $ca) {
        if ($tuKhoa === '' || mb_stripos($ca['name'] . ' ' . $ca['room'], $tuKhoa) !== false) {
            $cacDong[] = $ca;
        }
    }
} else {
    foreach ($cacKy as $maKy => $ky) {
        if ($tuKhoa === '' || mb_stripos($ky['title'], $tuKhoa) !== false) {
            $ky['exam_id'] = $maKy;
            $cacDong[] = $ky;
        }
    }
}
if (!$cacDong) { ?>
    <p><?= $tuKhoa === '' ? 'Chưa có ca thi được phân công chấm.' : 'Không tìm thấy kết quả phù hợp.' ?></p>
    <?php return;
} ?>
<div class="sheet"><table>
    <thead><tr><th><?= $kyLoc ? 'Ca thi' : 'Kỳ thi' ?></th><th><?= $kyLoc ? 'Bắt đầu' : 'Số ca' ?></th>
        <th>Đã chốt</th><th>Cần chấm</th><th>Chờ công bố</th><th>Đã công bố</th><th>Thao tác</th></tr></thead>
    <tbody>
    <?php foreach ($cacDong as $dong) { ?>
        <tr>
            <td><strong><?= hienThi($kyLoc ? $dong['name'] : $dong['title']) ?></strong>
                <?php if ($kyLoc && $dong['room']) { ?><small><?= hienThi($dong['room']) ?></small><?php } ?></td>
            <td><?= $kyLoc ? gioVietNam($dong['start_join_time'], 'H:i d/m/Y') : $dong['so_ca'] ?></td>
            <td><?= $dong['nop'] ?></td><td><?= $dong['cho_cham'] ?></td><td><?= $dong['cho_cong_bo'] ?></td>
            <td><?= $dong['nop'] - $dong['cho_cham'] - $dong['cho_cong_bo'] ?></td>
            <td>
                <?php if ($kyLoc) { ?>
                    <a class="ui-button ui-button-outline" href="?trang=cham-bai&amp;ky=<?= $maKyLoc ?>&amp;ca=<?= $dong['id'] ?>">Xem bài thi</a>
                <?php } else { ?>
                    <a class="ui-button ui-button-outline" href="?trang=cham-bai&amp;ky=<?= $dong['exam_id'] ?>">Chọn ca thi</a>
                <?php } ?>
            </td>
        </tr>
    <?php } ?>
    </tbody>
</table></div>
