# TOEIC ExamHub

**Bắt đầu tại [HUONG-DAN-PHONG-THI.md](HUONG-DAN-PHONG-THI.md)** để chạy phòng thi và thử dữ liệu mẫu. Tệp [database/nhom9.sql](database/nhom9.sql) chứa cấu trúc CSDL, tài khoản mẫu, bộ TOEIC Test 01 và một bài Nói–Viết đã nộp để thực hành chấm. Với `nhom9` đã cài từ trước và chưa có bộ đề, dùng [tệp nhập thêm Test 01](database/nhom9-toeic-test-01.sql) để bổ sung tư liệu.

Với CSDL `nhom9` đang sử dụng, chọn đúng CSDL trong phpMyAdmin rồi nhập [database/cap-nhat-diem-toeic.sql](database/cap-nhat-diem-toeic.sql) để bổ sung 8 bộ chấm mẫu và cách tính trung bình. Tệp cập nhật giữ nguyên các phiếu chấm và kết quả đã lưu.

Điểm TOEIC mô phỏng áp dụng cho từng kỹ năng đủ cấu trúc. Listening và Reading dùng số câu đúng để ước tính điểm trên 495. Speaking và Writing chuẩn hóa từng câu về trọng số của mẫu rồi ước tính điểm trên 200. Trang kết quả vẫn hiện điểm thô để thí sinh đối chiếu.

Ứng dụng thi thử tiếng Anh bốn kỹ năng, viết bằng PHP thuần và MySQL. Mã nguồn dùng tên biến tiếng Việt. JavaScript hỗ trợ đồng hồ đếm ngược, tự lưu, ghi âm, thu gọn trình đơn và hiện mật khẩu.

## 1. Chạy lần đầu trên Laragon

1. Đặt dự án tại `C:\laragon\www\TOEIC-ExamHub`. Bật Apache và MySQL trong Laragon. Bản đã thử dùng PHP 8.1.10 và MySQL 8.0.30. PHP cần có mysqli, mysqlnd, mbstring và fileinfo.
2. Mở HeidiSQL hoặc phpMyAdmin và nhập [database/nhom9.sql](database/nhom9.sql) một lần. Tệp tự tạo CSDL `nhom9` nếu CSDL chưa tồn tại. CSDL đích cần trống trước khi nhập.
3. Mở **config.local.php** bên cạnh config.php. Điền tài khoản MySQL của máy và chọn `nhom9`. Mật khẩu MySQL khác với mật khẩu đăng nhập trang web.
4. Mở [trang chủ](http://localhost/TOEIC-ExamHub/) hoặc [đăng nhập](http://localhost/TOEIC-ExamHub/login.php). Nếu dùng tên thư mục khác, đổi phần tương ứng trong địa chỉ.

```php
<?php
$mayChu = '127.0.0.1';
$cong = 3306;
$tenDangNhap = 'root';
$matKhauCuaMySQL = '';
$tenCoSoDuLieu = 'nhom9';
```

Tệp config.local.php ghi đè thiết lập mặc định trong config.php và được loại khỏi Git. Muốn dùng lại dữ liệu cũ, đổi `$tenCoSoDuLieu` về `toeic_examhub` và đăng nhập lại bằng tài khoản của CSDL đó.

## 2. Thử TOEIC Test 01

Để xem một bài đã hoàn thành, nhập [database/du-lieu-test-219.sql](database/du-lieu-test-219.sql) sau khi CSDL `nhom9` có Test 01 và 8 bộ chấm mẫu. Đăng nhập `thisinh`, mở **Kết quả bài thi của tôi** và tìm mã **EH-DEMO-219**. Bài có 219 câu trả lời, 11 bản ghi giọng tổng hợp và điểm mô phỏng đã công bố. Nhập lại tệp sẽ trả về mã và ID bài mẫu hiện có.

Để dùng tư liệu mới, đăng nhập bằng `thisinh`, vào **Danh sách các kỳ thi → TOEIC Test 01 · Tư liệu mới** rồi chọn **Ca Nghe và Đọc · 200 câu** hoặc **Ca bốn kỹ năng · 219 câu**. Thời lượng luyện tập Nghe là 50 phút để có thời gian chuyển giữa các đoạn. Ảnh và MP3 phát trong phòng thi nằm ở `templates/uploads/mau/test-01-lr/`. Tài liệu nguồn và đáp án trong `docs/` chỉ dành cho việc soạn đề.

Trong `nhom9`, ba tài khoản mẫu dùng chung mật khẩu `123456`. Chỉ dùng các tài khoản này để học trên máy cá nhân. Đổi mật khẩu hoặc bỏ dữ liệu mẫu trước khi cho người khác truy cập.

| Tên đăng nhập | Vai trò | Thao tác đầu tiên |
| --- | --- | --- |
| thisinh | Thí sinh | Chọn ca từ Danh sách các kỳ thi, xem điểm trong Kết quả bài thi của tôi |
| giangvien | Giảng viên | Mở Chấm bài → Ca mẫu Nói–Viết đã nộp để nghe bản ghi, đọc câu trả lời và chấm thử |
| admin | Quản trị viên | Tạo tài khoản, đặt lại mật khẩu, khóa hoặc mở khóa |

1. Đăng nhập bằng `thisinh`. Ca mẫu nhận lượt mới trong 30 ngày kể từ khi nhập dữ liệu. Mỗi thí sinh được bắt đầu một lần trong mỗi ca.
2. Làm Nghe, Đọc, Nói, Viết. Chọn **Finish** kèm tên kỹ năng để chuyển phần. **Submit test** nộp bài ở phần cuối. **End the entire test early** cho phép nộp toàn bài sớm. Bấm tải lại khi đang làm để kiểm tra đáp án đã lưu và thời gian còn lại.
3. Ở phần Nói, mở Chrome hoặc Edge tại `http://localhost/TOEIC-ExamHub/` trên máy Laragon hoặc dùng HTTPS. Trình duyệt chặn micro nếu mở địa chỉ `.test` qua HTTP. Cho phép micro, bấm Start task, chờ đếm ngược, nói rồi bấm Stop and save hoặc chờ tự dừng. Đợi thông báo Recording saved. Bản ghi WebM tối đa 2 MB. Nếu bỏ trống câu, giảng viên vẫn cần lưu phiếu 0 điểm.
4. Đăng xuất rồi vào `giangvien`. Mở **Chấm bài** và chọn bài cần chấm. Chấm từng câu Nói và Viết theo thang điểm của câu. Lưu phiếu từng câu, ghi nhận xét rồi công bố từng kỹ năng.
5. Quay lại `thisinh` để mở kết quả và nghe lại bài Nói. Trước khi công bố, điểm và nhận xét Viết, Nói được ẩn. Muốn thử lại, tạo một ca mới và phân công lại thí sinh.

## 3. Tạo một ca từ đầu

1. Quản trị viên tạo tài khoản giảng viên và thí sinh.
2. Giảng viên mở **Ngân hàng câu hỏi**, chọn kỹ năng, chọn Part rồi bấm **Soạn câu hỏi**. Chọn câu đơn, tạo nhóm mới hoặc dùng lại nhóm cùng Part để chia sẻ đoạn văn, ảnh hoặc âm thanh.
3. Với Nghe hoặc Đọc, nhập ít nhất hai phương án và chọn một đáp án đúng. Chọn ảnh hoặc âm thanh từ máy để tải lên, tối đa 2 MB mỗi tệp. Có thể chọn nhóm có sẵn để dùng lại ngữ liệu đã lưu.
4. Với Viết hoặc Nói, chọn **Bộ tiêu chí mặc định** khi soạn câu hỏi. Nếu cần bộ mới, mở **Tạo bộ tiêu chí**, tạo bộ rồi quay lại và tải lại danh sách. Nếu chấm theo từng tiêu chí thì tổng điểm thành phần phải bằng điểm tối đa của bộ. Nếu chấm một điểm chung thì bỏ trống các dòng thành phần.
5. Vào **Ngân hàng đề thi → Thêm đề thi**. Đặt tên, nhập thời lượng và dùng nút thêm câu của từng kỹ năng. Mở **Gán bộ tiêu chí** để chọn bộ chấm cho từng câu Viết và Nói, rồi lưu đề.
6. Vào **Kỳ thi**, mở một kỳ thi rồi bấm **Thêm ca thi**. Đặt giờ mở trong tương lai, chọn đề và giảng viên chấm nếu đề có phần Viết hoặc Nói. Có thể gán sẵn thí sinh khi tạo ca.
7. **Lưu bản nháp** rồi **Công bố bản đã lưu** trước giờ mở. Nếu cần chỉnh, thu hồi trước giờ mở. Thí sinh vào **Danh sách các kỳ thi**, chọn kỳ và ca để tự đăng ký trước giờ ngừng nhận lượt mới. Thí sinh đã vào phòng vẫn làm theo thời lượng từng kỹ năng.

## 4. Đọc mã theo thứ tự

| Tệp hoặc thư mục | Nội dung |
| --- | --- |
| index.php, templates/layouts/menu.php | Trang giới thiệu và liên kết điều hướng |
| config.php, includes/connect.php | Cấu hình và kết nối MySQL |
| includes/database.php | Chạy truy vấn, lấy một dòng, lấy danh sách, trả về mã vừa thêm |
| login.php, modules/auth/login.php, includes/session.php | Kiểm tra mật khẩu và nhận biết người đã đăng nhập |
| includes/vai-tro.php, dashboard.php | Danh sách trang theo quyền và tệp xử lý từng trang |
| modules/auth/ho-so.php | Ví dụ ngắn để học cách đọc biểu mẫu, kiểm tra và lưu dữ liệu |
| modules/question, modules/criteria, modules/test | Câu hỏi, tiêu chí và cấu trúc đề |
| modules/exam | Kỳ thi, ca thi, phân công và theo dõi |
| includes/luot-thi.php, modules/submissions | Bốc đề, chuyển kỹ năng, nộp bài và xem kết quả |
| includes/cham-diem.php, ghi-am.php | Lưu phiếu chấm và kiểm tra quyền nghe bản ghi |
| templates/layouts, templates/assets | Bố cục, hình ảnh, CSS và JavaScript |

Ví dụ, khi mở trang hồ sơ, trình duyệt gửi `dashboard.php?trang=ho-so`. PHP kiểm tra phiên và vai trò rồi mở modules/auth/ho-so.php. Khi bạn lưu, PHP lấy họ tên từ biểu mẫu. Mã tài khoản lấy từ phiên đăng nhập.

```php
$hoTen = batBuoc('ho_ten', 'Họ tên', 100);
thucHien('UPDATE users SET full_name = ? WHERE id = ?', [$hoTen, $maNguoiDung]);
```

Hai dấu hỏi nhận lần lượt họ tên và mã tài khoản. Cách truyền riêng giá trị giúp câu lệnh vẫn đúng khi tên có dấu nháy. Hàm thucHien nằm trong includes/database.php.

Khi gửi biểu mẫu, dashboard.php bắt đầu một giao dịch. Ví dụ, tạo đề cần lưu tên đề và các câu cùng lúc. Nếu một câu thiếu bộ chấm, hàm kiemTra báo lỗi và dashboard.php hoàn tác thay đổi. Khi đủ dữ liệu, hàm daLuu xác nhận giao dịch rồi chuyển trang.

## 5. Quy ước dữ liệu

- Các tên vai trò trong MySQL là admin, lecturer và candidate. Tài khoản chỉ lưu mật khẩu đã băm.
- Giờ trong MySQL dùng UTC. Màn hình dùng giờ Việt Nam. Thời lượng trong test_skills tính bằng giây. Máy chủ kiểm tra hạn khi có yêu cầu. Nếu đóng trình duyệt lâu, lần truy cập tiếp theo đi qua mọi phần đã hết giờ.
- Mã A, B, C, D được ghi ở đầu question_options.option_text, ví dụ `B. Four`. answers.chosen_option chỉ lưu chữ B. Hãy giữ quy ước này khi thêm câu bằng SQL.
- Trong `nhom9`, `answers.audio` lưu nội dung WebM. Có thể nghe bản ghi tổng hợp trong **Chấm bài → Ca mẫu Nói–Viết đã nộp → Nói** hoặc xem lại từ **Kết quả bài thi của tôi**.
- Với CSDL cũ, `answers.audio_asset_id` vẫn trỏ đến tệp `<mã>.webm` trong thư mục riêng `C:\laragon\toeic-ghi-am`. Sao lưu thư mục này cùng CSDL cũ.
- Mỗi lượt có một kết quả hiện hành cho mỗi kỹ năng. Trước công bố, hệ thống lấy phiếu mới nhất cho từng câu và giữ các phiếu cũ. Sau công bố, điểm bị khóa.
- Nghe và Đọc hiện số câu đúng ngay khi chốt bài. Đáp án và lời giải chỉ mở khi ca ngừng nhận lượt mới và mọi lượt đã chốt. Trong ca mẫu, thời điểm này sớm nhất là 30 ngày sau khi nhập. Để thử nhanh, tạo ca mới có khoảng nhận lượt ngắn.
- Chưa có bảng quy đổi chính thức. Hệ thống hiển thị điểm thô từng kỹ năng. Đây là ứng dụng thi theo ca, chưa có luyện tập độc lập theo phần.
- Nếu ngân hàng câu hỏi lớn và biểu mẫu vượt giới hạn, tăng max_input_vars trong php.ini rồi khởi động lại Apache. Ví dụ một đề 200 câu có thể dùng thiết lập mặc định khi ngân hàng chỉ chứa các câu của đề đó.
