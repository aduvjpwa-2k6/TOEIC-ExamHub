<?php
require __DIR__ . '/includes/session.php';
$trangChu = true;
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>TOEIC 4 kỹ năng | TOEIC ExamHub</title>
    <link rel="stylesheet" href="templates/assets/css/style.css">
    <?php if ($vaiTro === 'lecturer') { ?>
        <link rel="stylesheet" href="templates/assets/css/giang-vien.css">
    <?php } ?>
</head>
<body class="workspace">
<!-- Thanh điều hướng dùng chung -->
<?php require __DIR__ . '/templates/layouts/menu.php'; ?>

<main class="content home">
    <!-- Giới thiệu hệ thống -->
    <section class="intro">
        <div>
            <h1>Thi TOEIC 4 kỹ năng <span aria-hidden="true">✨</span></h1>
            <p>ExamHub giúp giảng viên quản lý kỳ thi và thí sinh theo dõi lịch thi cá nhân. Bạn có thể xem thời lượng, dạng câu hỏi và cách chấm điểm từng kỹ năng.</p>
            <?php if ($nguoiDung): ?>
                <a class="action" href="dashboard.php">Trang của tôi →</a>
            <?php else: ?>
                <a class="action" href="login.php">Đăng nhập →</a>
            <?php endif; ?>
            <a class="guide" href="#cau-truc">Xem cấu trúc đề ↓</a>
        </div>
        <dl class="overview">
            <dt>Nghe &amp; Đọc</dt>
            <dd>200 câu · 120 phút</dd>
            <dd>10–990 điểm</dd>
            <dt>Nói &amp; Viết</dt>
            <dd>19 câu · Khoảng 80 phút</dd>
            <dd>0–200 điểm mỗi kỹ năng</dd>
        </dl>
    </section>

    <!-- Cấu trúc bài thi theo bốn kỹ năng -->
    <section id="cau-truc">
        <h2>Cấu trúc bài thi <span aria-hidden="true">🏅</span></h2>
        <div class="skills">
            <article class="listening">
                <h3>
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 15v-3a9 9 0 0 1 18 0v3"/><rect x="3" y="13" width="5" height="8" rx="2"/><rect x="16" y="13" width="5" height="8" rx="2"/></svg>
                    Nghe
                </h3>
                <p>100 câu · 45 phút</p>
                <span class="instant">Có điểm ngay khi nộp</span>
                <details>
                    <summary>Chi tiết 4 phần</summary>
                    <ol>
                        <li><b>Mô tả tranh · 6 câu</b>Chọn câu mô tả đúng nhất trong 4 lựa chọn.</li>
                        <li><b>Hỏi đáp · 25 câu</b>Chọn 1 trong 3 lời đáp phù hợp với câu vừa nghe.</li>
                        <li><b>Hội thoại · 39 câu</b>Nghe 13 cuộc hội thoại và trả lời 3 câu mỗi đoạn.</li>
                        <li><b>Bài nói · 30 câu</b>Nghe 10 bài nói ngắn và trả lời 3 câu mỗi bài.</li>
                    </ol>
                </details>
            </article>
            <article class="reading">
                <h3>
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 6Q7 3 2 5v14q5-2 10 1 5-3 10-1V5Q17 3 12 6v14"/></svg>
                    Đọc
                </h3>
                <p>100 câu · 75 phút</p>
                <span class="instant">Có điểm ngay khi nộp</span>
                <details>
                    <summary>Chi tiết 3 phần</summary>
                    <ol start="5">
                        <li><b>Hoàn thành câu · 30 câu</b>Chọn từ hoặc cụm từ phù hợp với ngữ pháp và ngữ cảnh.</li>
                        <li><b>Hoàn thành đoạn · 16 câu</b>Điền từ hoặc câu vào 4 chỗ trống trong mỗi đoạn văn.</li>
                        <li><b>Đọc hiểu · 54 câu</b>Trả lời 29 câu về 10 đoạn đơn và 25 câu về 5 nhóm văn bản.</li>
                    </ol>
                </details>
            </article>
            <article class="speaking">
                <h3>
                    <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="9" y="2" width="6" height="13" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v4m-4 0h8"/></svg>
                    Nói
                </h3>
                <p>11 câu · Khoảng 20 phút</p>
                <span class="manual">Chờ giảng viên chấm</span>
                <details>
                    <summary>Chi tiết 5 dạng bài</summary>
                    <ul>
                        <li><b>Câu 1–2 · Đọc thành tiếng</b>Mỗi câu có 45 giây chuẩn bị và 45 giây đọc.</li>
                        <li><b>Câu 3–4 · Mô tả tranh</b>Mỗi tranh có 45 giây chuẩn bị và 30 giây nói.</li>
                        <li><b>Câu 5–7 · Trả lời câu hỏi</b>Trả lời trong 15 giây mỗi câu 5–6 và 30 giây cho câu 7.</li>
                        <li><b>Câu 8–10 · Dùng thông tin cho sẵn</b>Dựa vào bảng hoặc lịch trình, trả lời lần lượt trong 15, 15 và 30 giây.</li>
                        <li><b>Câu 11 · Nêu quan điểm</b>Chuẩn bị 45 giây và trình bày trong 60 giây.</li>
                    </ul>
                </details>
            </article>
            <article class="writing">
                <h3>
                    <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m3 21 5-1L21 7l-4-4L4 16zM14 6l4 4M13 21h8"/></svg>
                    Viết
                </h3>
                <p>8 câu · Khoảng 60 phút</p>
                <span class="manual">Chờ giảng viên chấm</span>
                <details>
                    <summary>Chi tiết 3 dạng bài</summary>
                    <ul>
                        <li><b>Câu 1–5 · Viết câu theo tranh</b>Dùng 2 từ khóa cho sẵn để mô tả mỗi tranh. Tổng thời gian là 8 phút.</li>
                        <li><b>Câu 6–7 · Phản hồi email</b>Đọc yêu cầu và viết thư trả lời trong 10 phút mỗi câu.</li>
                        <li><b>Câu 8 · Viết luận</b>Trình bày quan điểm trong bài viết tối thiểu 300 từ. Thời gian làm bài là 30 phút.</li>
                    </ul>
                </details>
            </article>
        </div>
    </section>

    <!-- Quyền truy cập theo vai trò -->
    <section id="vai-tro">
        <h2>Quyền truy cập theo vai trò</h2>
        <div class="sheet">
            <table>
                <thead><tr><th>Người dùng</th><th>Khu vực truy cập</th></tr></thead>
                <tbody>
                    <tr><td>Khách thăm</td><td>Giới thiệu hệ thống và cấu trúc bài thi</td></tr>
                    <tr><td>Thí sinh</td><td>Danh sách kỳ thi cá nhân</td></tr>
                    <tr><td>Giảng viên</td><td>Tạo đề, tổ chức kỳ thi và chấm bài được phân công</td></tr>
                    <tr><td>Quản trị viên</td><td>Danh sách và trạng thái tài khoản</td></tr>
                </tbody>
            </table>
        </div>
    </section>
</main>
<script src="templates/assets/js/menu.js" defer></script>
</body>
</html>
