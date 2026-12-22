<?php
// Câu trong kho phải đủ dữ liệu trước khi được dùng để bốc hoặc thay.
function nhomNguonHopLe($kyNangLoc, $partLoc)
{
    $nhom9 = cauTrucNhom9();
    $cotBo = $nhom9 ? 'criteria_set_id' : 'default_criteria_set_id';
    $audio = $nhom9 ? 'audio' : 'audio_url';
    $anh = $nhom9 ? 'image' : 'image_url';
    $maBo = "COALESCE(q.$cotBo, (SELECT tq.criteria_set_id FROM test_questions tq
              WHERE tq.question_id=q.id AND tq.criteria_set_id IS NOT NULL ORDER BY tq.id DESC LIMIT 1))";
    $danhSach = danhSach("SELECT q.id AS question_id, q.question_text, q.question_group_id, p.part_number,
        k.skill_code, k.skill_name, g.instruction, g.passage_text AS passage, g.$audio AS audio_url,
        g.$anh AS image_url, $maBo AS criteria_set_id
        FROM questions q JOIN question_groups g ON g.id=q.question_group_id
        JOIN parts p ON p.id=g.part_id JOIN skills k ON k.id=p.skill_id
        WHERE (?='' OR k.skill_code=?) AND (?=0 OR p.part_number=?)
        ORDER BY q.id", [$kyNangLoc, $kyNangLoc, $partLoc, $partLoc]);
    $cacPart = gomCauTheoPart($danhSach);
    foreach ($cacPart as $kyNang => $cacNhomPart) {
        foreach ($cacNhomPart as $part => $cacNhom) {
            foreach ($cacNhom as $id => $nhom) {
                try {
                    foreach ($nhom as $cau) {
                        $truong = truongCauHoi($cau);
                        kiemTra(!$truong['am_thanh'] || $cau['audio_url'], 'Thiếu audio.');
                        kiemTra(!$truong['hinh_anh'] || $cau['image_url'], 'Thiếu ảnh.');
                        kiemTra(!$truong['doan_van'] || $cau['passage'] || $cau['image_url'], 'Thiếu ngữ liệu.');
                        foreach (['audio_url', 'image_url'] as $cot) {
                            kiemTra(!$cau[$cot] || is_file(__DIR__ . '/../../' . rawurldecode($cau[$cot])), 'Không tìm thấy ngữ liệu.');
                        }
                        if ($truong['lua_chon']) {
                            $phuongAn = layPhuongAn($cau['question_id']);
                            kiemTra(array_keys($phuongAn['lua_chon']) === $truong['lua_chon'], 'Chưa đủ phương án.');
                        } else {
                            kiemTra($cau['criteria_set_id'] && $cau['question_text'], 'Thiếu câu hỏi hoặc tiêu chí.');
                            $bo = motDong('SELECT b.max_raw, SUM(c.max_score) AS tong FROM criteria_sets b
                                LEFT JOIN criteria c ON c.set_id=b.id WHERE b.id=? GROUP BY b.id, b.max_raw', [$cau['criteria_set_id']]);
                            kiemTra($bo && $bo['max_raw'] > 0 && ($bo['tong'] === null || $bo['tong'] == $bo['max_raw']),
                                'Bộ tiêu chí không hợp lệ.');
                        }
                    }
                } catch (Exception $loi) {
                    unset($cacPart[$kyNang][$part][$id]);
                }
            }
        }
    }
    return $cacPart;
}

header('Content-Type: application/json; charset=utf-8');
$mau = docChu($_GET, 'mau');
$cacMau = kyNangTheoMau();
$quyTac = cauTrucMauDe();
if (!isset($cacMau[$mau])) {
    http_response_code(422);
    exit(json_encode(['loi' => 'Hãy chọn mẫu đề TOEIC.']));
}
$kyNangLoc = docChu($_GET, 'ma_ky_nang');
$partLoc = (int) docChu($_GET, 'so_part');
$nguon = nhomNguonHopLe($kyNangLoc, $partLoc);
$ketQua = [];
$cacLoi = [];
if (docChu($_GET, 'cong_viec') === 'thay') {
    $soCauCan = (int) docChu($_GET, 'so_cau');
    $soDoanCan = (int) docChu($_GET, 'so_doan');
    $tuKhoa = docChu($_GET, 'q');
    $trangSo = max(1, (int) docChu($_GET, 'page'));
    foreach ($nguon[$kyNangLoc][$partLoc] ?? [] as $nhom) {
        if (count($nhom) !== $soCauCan || ($soDoanCan && soDoanPart7($nhom[0]['passage']) !== $soDoanCan)) {
            continue;
        }
        foreach ($nhom as $cau) {
            if ($tuKhoa === '' || (string) $cau['question_id'] === $tuKhoa
                || mb_stripos((string) $cau['question_text'], $tuKhoa) !== false
                || mb_stripos((string) $cau['passage'], $tuKhoa) !== false) {
                $ketQua[] = $nhom;
                break;
            }
        }
    }
    $viTri = ($trangSo - 1) * 10;
    exit(json_encode(['nhom' => array_slice($ketQua, $viTri, 10), 'more' => count($ketQua) > $viTri + 10]));
}
foreach ($cacMau[$mau] as $kyNang) {
    foreach ($quyTac[$kyNang] as $part => $chiTieu) {
        if ($kyNangLoc && ($kyNang !== $kyNangLoc || $part !== $partLoc)) {
            continue;
        }
        try {
            $cacNhom = bocPartTheoMau($nguon[$kyNang][$part] ?? [], $kyNang, $part, $chiTieu);
            foreach ($cacNhom as $nhom) {
                foreach ($nhom as $cau) {
                    $cau['la_nhom'] = soCauTrongNhom($cau) !== null;
                    $ketQua[] = $cau;
                }
            }
        } catch (Exception $loi) {
            $cacLoi[] = $loi->getMessage();
        }
    }
}
if ($cacLoi) {
    http_response_code(422);
    exit(json_encode(['loi' => implode("\n", $cacLoi)]));
}
exit(json_encode(['items' => $ketQua]));
