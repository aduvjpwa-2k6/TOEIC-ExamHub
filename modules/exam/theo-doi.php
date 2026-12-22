<?php
require_once __DIR__ . '/../../includes/luot-thi.php';
$ca = motDong('SELECT name, title, created_by FROM exam_sessions JOIN exams ON exam_id = exams.id WHERE exam_sessions.id = ?', [$ma]);
$nguoiCham = danhSach('SELECT grader_id, full_name FROM exam_session_grader JOIN users ON grader_id = users.id
                       WHERE exam_session_id = ?', [$ma]);
$duocCham = in_array($maNguoiDung, array_column($nguoiCham, 'grader_id'));
kiemTra($ca && ($ca['created_by'] == $maNguoiDung || $duocCham), 'Bạn không được theo dõi ca thi này.');
capNhatCa($ma);

$danhSachThi = danhSach('SELECT full_name, exam_code, submissions.id, submissions.status, tests.title
    FROM session_candidates JOIN users ON users.id = candidate_id
    LEFT JOIN submissions ON session_candidate_id = session_candidates.id
    LEFT JOIN session_tests ON session_tests.id = session_test_id LEFT JOIN tests ON test_id = tests.id
    WHERE session_candidates.session_id = ? ORDER BY full_name', [$ma]);
$tong = ['Chưa bắt đầu' => 0, 'Đang thi' => 0, 'Đã chốt' => 0, 'Chờ chấm' => 0, 'Đã chấm' => 0, 'Đã công bố đủ' => 0];
$ketQua = [];
foreach ($danhSachThi as $nguoi) {
    $nguoi['xu_ly'] = '';
    $nguoi['diem'] = [];
    if (!$nguoi['id']) {
        $nguoi['tinh_trang'] = 'Chưa bắt đầu';
        $tong['Chưa bắt đầu']++;
    } elseif ($nguoi['status'] === 'in_progress') {
        $tong['Đang thi']++;
        foreach (cacPhanCuaLuot($nguoi['id']) as $phan) {
            if ($phan['status'] === 'active') {
                $nguoi['tinh_trang'] = 'Đang thi phần ' . $phan['skill_name'];
            }
        }
    } else {
        $tong['Đã chốt']++;
        $nguoi['tinh_trang'] = 'Đã nộp';
        if ($nguoi['status'] === 'expired') {
            $nguoi['tinh_trang'] = 'Hết giờ';
        }
        $diem = danhSach('SELECT grades.*, skill_name FROM grades JOIN skills ON skill = skills.id WHERE submission_id = ?', [$nguoi['id']]);
        $duDiem = count($diem) === count(cacPhanCuaLuot($nguoi['id']));
        $congBo = true;
        foreach ($diem as $dong) {
            if ($dong['status'] !== 'final') {
                $duDiem = false;
            } else {
                $nguoi['diem'][] = $dong['skill_name'] . ' ' . $dong['raw_score'] . '/' . $dong['max_score'];
            }
            if (!$dong['published_at']) {
                $congBo = false;
            }
        }
        if (!$duDiem) {
            $nguoi['xu_ly'] = 'Chờ chấm';
            $tong['Chờ chấm']++;
        } else {
            $tong['Đã chấm']++;
            $nguoi['xu_ly'] = 'Đã chấm, chờ công bố';
            if ($congBo) {
                $tong['Đã công bố đủ']++;
                $nguoi['xu_ly'] = 'Đã công bố đủ';
            }
        }
    }
    $ketQua[] = $nguoi;
}
require $thuMucGiaoDien . '/header.php';
?>
<h2><?php echo hienThi($ca['title']); ?> · <?php echo hienThi($ca['name']); ?></h2>
<p><?php echo count($ketQua); ?> thí sinh · Giảng viên chấm <?php echo hienThi(implode(', ', array_column($nguoiCham, 'full_name'))); ?></p>
<div class="columns metrics">
<?php foreach ($tong as $ten => $so) { ?>
    <article><strong><?php echo $so; ?></strong><?php echo $ten; ?></article>
<?php } ?>
</div>
<?php if (!$ketQua) { echo '<p>Chưa có thí sinh.</p>'; } ?>
<div class="sheet"><table>
    <tr><th>Thí sinh</th><th>Đề thi</th><th>Lượt thi</th><th>Điểm</th><th>Chấm bài</th></tr>
    <?php foreach ($ketQua as $nguoi) { ?>
    <tr>
        <td><?php echo hienThi($nguoi['full_name']); ?><br><?php echo hienThi($nguoi['exam_code']); ?></td>
        <td><?php echo hienThi($nguoi['title']); ?></td><td><?php echo hienThi($nguoi['tinh_trang']); ?></td>
        <td><?php echo hienThi(implode(' · ', $nguoi['diem'])); ?></td>
        <td><?php echo $nguoi['xu_ly']; ?>
            <?php if ($duocCham && $nguoi['xu_ly']) { ?>
                <br><a href="?trang=cham-bai&id=<?php echo $nguoi['id']; ?>">Xem bài và chấm</a>
            <?php } ?>
        </td>
    </tr>
    <?php } ?>
</table></div>
