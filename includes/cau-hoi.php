<?php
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
