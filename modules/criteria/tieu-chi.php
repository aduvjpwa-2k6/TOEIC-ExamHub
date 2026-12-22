<?php
require_once __DIR__ . '/../../includes/tieu-chi.php';
$cotBoMacDinh = cauTrucNhom9() ? 'criteria_set_id' : 'default_criteria_set_id';
$bo = ['set_code' => '', 'name' => '', 'max_raw' => 5, 'scoring_guide' => ''];
$thanhPhan = [];
$daDung = false;
$daGanMacDinh = false;
$taoBanSao = $ma > 0 && docChu($_GET, 'che_do') === 'sao-chep';
$tenBoGoc = '';
$maBoGoc = $ma;
if ($ma > 0) {
    $bo = motDong('SELECT * FROM criteria_sets WHERE id = ? FOR UPDATE', [$ma]);
    kiemTra($bo, 'Không tìm thấy bộ tiêu chí.');
    $thanhPhan = danhSach('SELECT * FROM criteria WHERE set_id = ? ORDER BY position', [$ma]);
    $daDung = motDong('SELECT id FROM test_questions WHERE criteria_set_id = ?', [$ma])
        || motDong('SELECT id FROM attempt_item_grades WHERE criteria_set_id = ?', [$ma]);
    $daGanMacDinh = (bool) motDong("SELECT id FROM questions WHERE $cotBoMacDinh = ? LIMIT 1", [$ma]);
}

$chiXem = $daDung && !$taoBanSao;
if ($taoBanSao) {
    $tenBoGoc = $bo['name'];
    $bo['set_code'] = '';
    $bo['name'] = mb_substr('Bản sao · ' . $tenBoGoc, 0, 150);
}

$cachCham = ['tong-the' => 'sum', 'chi-tiet' => 'sum', 'theo-muc' => 'levels', 'trung-binh' => 'average'];
$tenCachCham = ['tong-the' => 'Tổng thể', 'chi-tiet' => 'Cộng điểm tiêu chí',
    'theo-muc' => 'Chấm theo mức', 'trung-binh' => 'Trung bình tiêu chí'];
$kieuCham = $thanhPhan ? 'chi-tiet' : 'tong-the';
if (($bo['aggregation'] ?? '') === 'average') {
    $kieuCham = 'trung-binh';
} elseif (($bo['aggregation'] ?? '') === 'levels') {
    $kieuCham = 'theo-muc';
}
$loiBieuMau = '';
$viTriLoi = '';
if ($guiBieuMau) {
    $xoaBo = $thaoTac === 'xoa';
    if (!$xoaBo) {
        $kieuCham = docChu($_POST, 'kieu_cham');
        $bo['set_code'] = docChu($_POST, 'ky_hieu');
        $bo['name'] = docChu($_POST, 'ten');
        $bo['max_raw'] = docChu($_POST, 'toi_da');
        $bo['scoring_guide'] = docChu($_POST, 'huong_dan_cham');
        $thanhPhan = [];
        foreach (docMang($_POST, 'muc') as $muc) {
            if (!is_array($muc)) {
                continue;
            }
            $thanhPhan[] = [
                'position' => docChu($muc, 'thu_tu'),
                'name' => docChu($muc, 'ten'),
                'description' => docChu($muc, 'mo_ta'),
                'max_score' => docChu($muc, 'diem'),
            ];
        }
    }

    try {
        kiemTra($taoBanSao ? $thaoTac === 'sao-chep' : in_array($thaoTac, ['luu', 'xoa'], true),
            'Thao tác không hợp lệ. Hãy mở lại bộ tiêu chí.');
        kiemTra(!$chiXem, 'Bộ đã dùng. Hãy tạo bản sao để chỉnh nội dung.');
        if ($xoaBo) {
            kiemTra($ma > 0, 'Không tìm thấy bộ tiêu chí cần xóa.');
            kiemTra(!$daGanMacDinh, 'Hãy đổi bộ tiêu chí mặc định của các câu liên quan trước khi xóa.');
            thucHien('DELETE FROM criteria WHERE set_id = ?', [$ma]);
            thucHien('DELETE FROM criteria_sets WHERE id = ?', [$ma]);
            daLuu($trang, 'Đã xóa bộ tiêu chí.');
        }

        $maLuu = $taoBanSao ? 0 : $ma;
        $viTriLoi = 'kieu-cham';
        kiemTra(isset($cachCham[$kieuCham]), 'Hãy chọn cách chấm.');
        $cheDo = $cachCham[$kieuCham];
        $viTriLoi = 'ky-hieu';
        $kyHieu = batBuoc('ky_hieu', 'Mã bộ', 64);
        kiemTra(!motDong('SELECT id FROM criteria_sets WHERE set_code = ? AND id <> ?', [$kyHieu, $maLuu]),
            'Mã bộ đã tồn tại. Hãy nhập mã khác.');
        $viTriLoi = 'ten-bo';
        $ten = batBuoc('ten', 'Tên bộ', 150);
        $viTriLoi = 'diem-toi-da';
        $toiDa = phanTramDiem($bo['max_raw']);
        kiemTra($toiDa > 0, 'Điểm tối đa của bộ phải lớn hơn 0.');
        if ($cheDo === 'average' || $cheDo === 'levels') {
            kiemTra($toiDa % 100 === 0, 'Cách chấm này cần điểm tối đa là số nguyên.');
        }
        $viTriLoi = 'huong-dan-cham';
        kiemTra(mb_strlen($bo['scoring_guide']) <= 6000, 'Hướng dẫn chấm dài tối đa 6000 ký tự.');

        $tong = 0;
        $viTriDaDung = [];
        $cacMucLuu = [];
        if ($kieuCham === 'chi-tiet' || $kieuCham === 'trung-binh') {
            foreach ($thanhPhan as $i => $muc) {
                if ($muc['name'] === '' && $muc['max_score'] === '' && $muc['description'] === '') {
                    continue;
                }
                $nhan = 'Tiêu chí dòng ' . ($i + 1);
                $viTriLoi = 'thu-tu-' . $i;
                $thuTu = $muc['position'];
                kiemTra(ctype_digit($thuTu) && $thuTu > 0 && $thuTu <= 65535,
                    $nhan . ': nhập thứ tự nguyên từ 1 đến 65535.');
                $thuTu = (int) $thuTu;
                kiemTra(!isset($viTriDaDung[$thuTu]), $nhan . ': thứ tự ' . $thuTu . ' đã có. Hãy chọn số khác.');
                $viTriDaDung[$thuTu] = true;

                $viTriLoi = 'ten-tieu-chi-' . $i;
                kiemTra($muc['name'] !== '' && mb_strlen($muc['name']) <= 150,
                    $nhan . ': nhập tên từ 1 đến 150 ký tự.');
                $viTriLoi = 'diem-tieu-chi-' . $i;
                try {
                    $diem = phanTramDiem($muc['max_score']);
                } catch (Exception $loi) {
                    throw new Exception($nhan . ': ' . $loi->getMessage());
                }
                kiemTra($diem > 0, $nhan . ': điểm tối đa phải lớn hơn 0.');
                $tong += $diem;
                $cacMucLuu[] = [$thuTu, $muc['name'], $muc['description'], $diem / 100];
            }
            $viTriLoi = 'tong-diem';
            kiemTra($cacMucLuu, 'Hãy thêm ít nhất một tiêu chí hoặc chọn Chấm tổng thể.');
            if ($cheDo === 'average') {
                $cacMucKiemTra = [];
                foreach ($cacMucLuu as $muc) {
                    $cacMucKiemTra[] = ['max_score' => $muc[3]];
                }
                kiemTraBoCham(['aggregation' => $cheDo, 'max_raw' => $bo['max_raw']], $cacMucKiemTra);
            } elseif ($tong !== $toiDa) {
                $chenhLech = abs($toiDa - $tong) / 100;
                $huong = $tong < $toiDa ? 'Còn thiếu ' : 'Vượt ';
                throw new Exception('Đã phân bổ ' . ($tong / 100) . '/' . ($toiDa / 100) . ' điểm. '
                    . $huong . $chenhLech . ' điểm. Hãy chỉnh điểm từng tiêu chí hoặc điểm tối đa của bộ.');
            }
        }

        // Chỉ ghi sau khi cả bộ và các tiêu chí đều hợp lệ.
        $viTriLoi = '';
        if ($maLuu > 0) {
            thucHien('UPDATE criteria_sets SET set_code=?, name=?, max_raw=?, aggregation=?, scoring_guide=? WHERE id=?',
                [$kyHieu, $ten, $toiDa / 100, $cheDo, $bo['scoring_guide'], $maLuu]);
            thucHien('DELETE FROM criteria WHERE set_id=?', [$maLuu]);
        } else {
            $maLuu = themMoi('INSERT INTO criteria_sets (set_code, name, max_raw, aggregation, scoring_guide) VALUES (?, ?, ?, ?, ?)',
                [$kyHieu, $ten, $toiDa / 100, $cheDo, $bo['scoring_guide']]);
        }
        foreach ($cacMucLuu as $muc) {
            thucHien('INSERT INTO criteria (set_id, position, name, description, max_score) VALUES (?, ?, ?, ?, ?)',
                [$maLuu, $muc[0], $muc[1], $muc[2], $muc[3]]);
        }
        daLuu($trang, 'Đã lưu bộ tiêu chí.');
    } catch (Exception $loi) {
        mysqli_rollback($ketNoi);
        http_response_code(422);
        $loiBieuMau = $loi->getMessage();
        if ($loi instanceof mysqli_sql_exception) {
            error_log($loiBieuMau);
            $loiBieuMau = $xoaBo ? 'Không thể xóa bộ tiêu chí. Hãy kiểm tra bộ còn đang được sử dụng không.'
                : 'Không lưu được bộ tiêu chí. Dữ liệu vẫn ở dưới để bạn kiểm tra và thử lại.';
        }
        if ($xoaBo) {
            $ma = 0;
            $themMoi = false;
        }
    }
}

if (!$ma && !$themMoi) {
    $nutThem = 'Thêm bộ tiêu chí';
    $tuKhoa = docChu($_GET, 'tu_khoa');
    $mauTim = '%' . $tuKhoa . '%';
    $cacBo = danhSach("SELECT b.*,
        (SELECT COUNT(*) FROM criteria WHERE set_id=b.id) so_muc,
        EXISTS(SELECT 1 FROM questions WHERE $cotBoMacDinh=b.id) da_gan_mac_dinh,
        EXISTS(SELECT 1 FROM test_questions WHERE criteria_set_id=b.id) da_gan_de,
        EXISTS(SELECT 1 FROM attempt_item_grades WHERE criteria_set_id=b.id) da_cham
        FROM criteria_sets b
        WHERE b.name LIKE ? OR b.set_code LIKE ?
        ORDER BY b.id DESC", [$mauTim, $mauTim]);
    require $thuMucGiaoDien . '/header.php';
    ?>
    <?php if ($loiBieuMau !== '') { ?><p class="error" role="alert"><?= hienThi($loiBieuMau) ?></p><?php } ?>
    <form class="filters" method="get">
        <input type="hidden" name="trang" value="tieu-chi">
        <label>Tên hoặc mã bộ<input type="search" name="tu_khoa" value="<?= hienThi($tuKhoa) ?>"></label>
        <button>Lọc bộ tiêu chí</button>
        <a href="?trang=tieu-chi">Đặt lại</a>
    </form>
    <div class="sheet"><table>
    <tr><th>Tên bộ</th><th>Cách chấm</th><th>Điểm tối đa</th><th>Trạng thái</th><th>Thao tác</th></tr>
    <?php foreach ($cacBo as $dong) { ?>
        <tr>
            <td><strong><?= hienThi($dong['name']) ?></strong><small><?= hienThi($dong['set_code']) ?></small></td>
            <td><?php
                if (($dong['aggregation'] ?? '') === 'average') { echo 'Trung bình tiêu chí'; }
                elseif (($dong['aggregation'] ?? '') === 'levels') { echo 'Chấm theo mức'; }
                else { echo $dong['so_muc'] ? 'Cộng điểm tiêu chí' : 'Tổng thể'; }
                if ($dong['so_muc']) { echo ' · ' . $dong['so_muc'] . ' mục'; }
            ?></td>
            <td><?= (float) $dong['max_raw'] ?></td>
            <td><?= $dong['da_cham'] ? 'Đã dùng để chấm' : ($dong['da_gan_de'] ? 'Đã gắn vào đề' : ($dong['da_gan_mac_dinh'] ? 'Bộ mặc định của câu' : 'Chưa sử dụng')) ?></td>
            <td><form class="actions" method="post" action="?trang=tieu-chi&id=<?= $dong['id'] ?>">
                <a href="?trang=tieu-chi&id=<?= $dong['id'] ?>"><?= $dong['da_gan_de'] || $dong['da_cham'] ? 'Xem chi tiết' : 'Sửa' ?></a>
                <?php if (!$dong['da_gan_mac_dinh'] && !$dong['da_gan_de'] && !$dong['da_cham']) { maBaoVe(); nutXoa(); } ?>
            </form></td>
        </tr>
    <?php } ?>
    </table></div>
    <?php if (!$cacBo) { ?><p>Chưa có bộ tiêu chí.</p><?php }
    return;
}
require __DIR__ . '/chi-tiet.php';
