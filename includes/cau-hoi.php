<?php
require_once __DIR__ . '/tieu-chi.php';
function layPhuongAn($maCau)
{
    $nhom9 = cauTrucNhom9();
    $cacDong = $nhom9
        ? danhSach('SELECT option_code, option_text, is_correct FROM question_options WHERE question_id = ? ORDER BY option_code', [$maCau])
        : danhSach('SELECT option_text, is_correct FROM question_options WHERE question_id = ? ORDER BY option_text', [$maCau]);
    $luaChon = [];
    $dapAn = '';
    foreach ($cacDong as $dong) {
        $chu = (string) $dong['option_text'];
        $kyHieu = $nhom9 ? $dong['option_code'] : substr($chu, 0, 1);
        kiemTra(in_array($kyHieu, ['A', 'B', 'C', 'D'], true) && !isset($luaChon[$kyHieu])
            && ($nhom9 || substr($chu, 1, 2) === '. '), 'Sai ký hiệu phương án của câu ' . $maCau);
        $luaChon[$kyHieu] = $nhom9 ? $chu : substr($chu, 3);
        if ($dong['is_correct']) {
            kiemTra($dapAn === '', 'Mỗi câu chỉ có một đáp án đúng.');
            $dapAn = $kyHieu;
        }
    }
    kiemTra(count($luaChon) >= 2 && $dapAn !== '', 'Câu ' . $maCau . ' thiếu lựa chọn hoặc đáp án.');
    return ['lua_chon' => $luaChon, 'dap_an' => $dapAn];
}

function tepNguLieu($tenO, $dinhDang)
{
    $tenTep = docChu($_POST, $tenO);
    if (isset($_FILES[$tenO]) && $_FILES[$tenO]['error'] !== UPLOAD_ERR_NO_FILE) {
        $tep = $_FILES[$tenO];
        kiemTra($tep['error'] === UPLOAD_ERR_OK && $tep['size'] <= 2097152, 'Tệp tải lên phải nhỏ hơn hoặc bằng 2 MB.');
        $loaiTep = mime_content_type($tep['tmp_name']);
        $duoiChoPhep = [
            'image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp',
            'audio/mpeg' => 'mp3', 'audio/wav' => 'wav', 'audio/x-wav' => 'wav',
            'audio/ogg' => 'ogg', 'application/ogg' => 'ogg'
        ];
        kiemTra(isset($duoiChoPhep[$loaiTep]), 'Không nhận diện được loại tệp.');
        $duoiTep = $duoiChoPhep[$loaiTep];
        kiemTra(in_array($duoiTep, $dinhDang, true), 'Bạn đã chọn sai loại tệp.');
        $tenTep = bin2hex(random_bytes(12)) . '.' . $duoiTep;
        $duongDan = __DIR__ . '/../templates/uploads/' . $tenTep;
        kiemTra(move_uploaded_file($tep['tmp_name'], $duongDan), 'Không lưu được tệp ngữ liệu.');
    }
    if ($tenTep === '') {
        return '';
    }
    $duoiTep = strtolower(pathinfo($tenTep, PATHINFO_EXTENSION));
    kiemTra(basename($tenTep) === $tenTep && in_array($duoiTep, $dinhDang, true)
        && is_file(__DIR__ . '/../templates/uploads/' . $tenTep), 'Kiểm tra tên và định dạng tệp trong templates/uploads.');
    return 'templates/uploads/' . rawurlencode($tenTep);
}

function hienNguLieu($nhom)
{
    echo '<p class="van-ban">' . hienThi($nhom['instruction']) . '</p>';
    if ($nhom['image_url']) {
        $url = hienThi($nhom['image_url']);
        if (($nhom['skill_code'] ?? '') === 'reading' && (int) $nhom['part_number'] === 7) {
            echo '<p><a href="' . $url . '" target="_blank" rel="noopener">Mở tài liệu đọc ở tab mới</a></p>';
            echo '<img loading="lazy" src="' . $url . '" alt="Tài liệu đọc dùng chung cho nhóm câu hỏi">';
        } else {
            echo '<img loading="lazy" src="' . $url . '" alt="Hình minh họa cho câu hỏi">';
        }
    }
    if ($nhom['audio_url']) {
        echo '<audio controls preload="none" src="' . hienThi($nhom['audio_url']) . '"></audio>';
    }
    echo '<p class="van-ban">' . hienThi($nhom['passage_text']) . '</p>';
}

// null là câu đơn, 0 là nhóm có số câu linh hoạt.
function soCauTrongNhom(array $phan): ?int
{
    $kyNang = $phan['skill_code'];
    $soPhan = (int) $phan['part_number'];
    if (($kyNang === 'listening' && $soPhan >= 3)
        || ($kyNang === 'speaking' && ($soPhan === 3 || $soPhan === 4))) {
        return 3;
    }
    if ($kyNang === 'reading' && $soPhan === 6) {
        return 4;
    }
    if ($kyNang === 'reading' && $soPhan === 7) {
        return 0;
    }
    return null;
}

function truongCauHoi(array $phan): array
{
    $kyNang = $phan['skill_code'];
    $part = (int) $phan['part_number'];
    return [
        'am_thanh' => $kyNang === 'listening',
        'hinh_anh' => ($kyNang === 'listening' && $part === 1)
            || (in_array($kyNang, ['writing', 'speaking'], true) && $part === ($kyNang === 'writing' ? 1 : 2)),
        'doan_van' => ($kyNang === 'reading' && $part >= 6)
            || ($kyNang === 'speaking' && in_array($part, [1, 4], true)),
        'lua_chon' => tracNghiem($kyNang) ? ($kyNang === 'listening' && $part === 2 ? ['A', 'B', 'C'] : ['A', 'B', 'C', 'D']) : [],
    ];
}

function luuCauTrongKho(array $duLieu, array $phan, int $maNhom, int $nguoiTao, string $cotBo, int $maCau = 0): void
{
    $truong = truongCauHoi($phan);
    $noiDung = docChu($duLieu, 'noi_dung');
    $loiGiai = docChu($duLieu, 'loi_giai');
    kiemTra($noiDung !== '' || $truong['am_thanh'], 'Hãy nhập nội dung câu hỏi.');
    $maBo = null;
    $dapAn = docChu($duLieu, 'dap_an');
    if ($truong['lua_chon']) {
        kiemTra(in_array($dapAn, $truong['lua_chon'], true), 'Hãy chọn một đáp án đúng cho mỗi câu.');
        foreach ($truong['lua_chon'] as $chu) {
            kiemTra($truong['am_thanh'] || docChu($duLieu, $chu) !== '', 'Hãy nhập đủ các phương án cho câu Đọc.');
        }
    } else {
        $maBo = (int) docChu($duLieu, 'bo_tieu_chi');
        kiemTra($maBo > 0 && timBoTieuChiDeGan($maBo),
            'Hãy chọn bộ tiêu chí cho mỗi câu Viết hoặc Nói.');
    }
    if ($maCau) {
        thucHien("UPDATE questions SET question_text=?, explanation=?, $cotBo=?, edited_at=UTC_TIMESTAMP(3) WHERE id=?",
            [$noiDung, $loiGiai, $maBo, $maCau]);
        thucHien('DELETE FROM question_options WHERE question_id=?', [$maCau]);
    } else {
        $maCau = themMoi("INSERT INTO questions (question_group_id, created_by, question_text, explanation, $cotBo, created_at)
            VALUES (?, ?, ?, ?, ?, UTC_TIMESTAMP(3))", [$maNhom, $nguoiTao, $noiDung, $loiGiai, $maBo]);
    }
    foreach ($truong['lua_chon'] as $chu) {
        $noiDungChon = docChu($duLieu, $chu);
        $dung = (int) ($chu === $dapAn);
        if (cauTrucNhom9()) {
            thucHien('INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (?, ?, ?, ?)',
                [$maCau, $chu, $noiDungChon, $dung]);
        } else {
            thucHien('INSERT INTO question_options (question_id, option_text, is_correct) VALUES (?, ?, ?)',
                [$maCau, $chu . '. ' . $noiDungChon, $dung]);
        }
    }
}
