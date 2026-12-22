# TOEIC ExamHub

**Bắt đầu tại [HUONG-DAN-PHONG-THI.md](HUONG-DAN-PHONG-THI.md)** để chạy phòng thi mới, xem cách tích hợp vào nhánh hiện tại và đọc ví dụ PHP. Để có đề 219 câu, nhập thêm de-219-cau.sql sau database.sql và du-lieu-mau.sql trong CSDL thử mới.

Ứng dụng thi thử tiếng Anh bốn kỹ năng, viết bằng PHP thuần và MySQL. Mã nguồn dùng tên biến tiếng Việt. JavaScript hỗ trợ đồng hồ đếm ngược, tự lưu, ghi âm, thu gọn trình đơn và hiện mật khẩu.

## 1. Chạy lần đầu trên Laragon

1. Đặt dự án tại `C:\laragon\www\TOEIC-ExamHub`. Bật Apache và MySQL trong Laragon. Bản đã thử dùng PHP 8.1.10 và MySQL 8.0.30. PHP cần có mysqli, mysqlnd, mbstring và fileinfo.
2. Mở HeidiSQL hoặc phpMyAdmin. Tạo cơ sở dữ liệu trống tên `toeic_examhub` với bộ ký tự utf8mb4. Chọn đúng cơ sở dữ liệu này trước khi nhập.
3. Nhập **database.sql** trước để tạo 25 bảng và danh mục phần thi. Tiếp theo, nhập **du-lieu-mau.sql** để tạo tài khoản và **de-219-cau.sql** để tạo đề và ca thi mẫu. Mỗi tệp chỉ nhập một lần. Dùng cơ sở dữ liệu mới vì tệp mẫu đặt sẵn các mã số.
4. Mở **config.local.php** bên cạnh config.php và điền đúng tài khoản MySQL của máy. Nếu chưa có tệp này, tạo tệp với nội dung bên dưới. Mật khẩu MySQL khác với mật khẩu đăng nhập trang web.
5. Mở [trang chủ](http://localhost/TOEIC-ExamHub/) hoặc [đăng nhập](http://localhost/TOEIC-ExamHub/login.php). Nếu dùng tên thư mục khác, đổi phần tương ứng trong địa chỉ.

```php
<?php
$mayChu = '127.0.0.1';
$cong = 3306;
$tenDangNhap = 'root';
$matKhauCuaMySQL = '';
$tenCoSoDuLieu = 'toeic_examhub';
```

Tệp config.local.php ghi đè thiết lập mặc định trong config.php và được loại khỏi Git. Nếu báo chưa kết nối, kiểm tra tên cơ sở dữ liệu, cổng và mật khẩu. Nếu báo thiếu bảng users, kiểm tra bạn đã nhập database.sql vào đúng cơ sở dữ liệu chưa.

## 2. Thử TOEIC · Practice Test 01 (219 câu)

Ba tài khoản mẫu dùng chung mật khẩu `Toeic123!`. Chỉ dùng các tài khoản này để học trên máy cá nhân. Đổi mật khẩu hoặc bỏ dữ liệu mẫu trước khi cho người khác truy cập.

| Tên đăng nhập | Vai trò | Thao tác đầu tiên |
| --- | --- | --- |
| thisinh | Thí sinh | Vào phòng thi từ Kỳ thi của tôi |
| giangvien | Giảng viên | Vào Quản lý kỳ thi, chọn Theo dõi để chấm |
| admin | Quản trị viên | Tạo tài khoản, đặt lại mật khẩu, khóa hoặc mở khóa |

1. Đăng nhập bằng `thisinh`. Ca mẫu nhận lượt mới trong 30 ngày kể từ khi nhập dữ liệu. Mỗi thí sinh được bắt đầu một lần trong mỗi ca.
2. Làm Nghe, Đọc, Nói, Viết. Chọn **Finish** kèm tên kỹ năng để chuyển phần. **Submit test** nộp bài ở phần cuối. **End the entire test early** cho phép nộp toàn bài sớm. Bấm tải lại khi đang làm để kiểm tra đáp án đã lưu và thời gian còn lại.
3. Ở phần Nói, dùng Chrome hoặc Edge trên localhost hoặc HTTPS. Cho phép micro, bấm Start task, chờ đếm ngược, nói rồi bấm Stop and save hoặc chờ tự dừng. Đợi thông báo đã lưu. Bản ghi WebM tối đa 2 MB. Nếu bỏ trống câu, giảng viên vẫn cần lưu phiếu 0 điểm.
4. Đăng xuất rồi vào `giangvien`. Chọn **Theo dõi → Xem bài và chấm**. Chấm từng câu Nói và Viết theo thang điểm của câu. Lưu phiếu từng câu, ghi nhận xét rồi công bố từng kỹ năng.
5. Quay lại `thisinh` để mở kết quả và nghe lại bài Nói. Trước khi công bố, điểm và nhận xét Viết, Nói được ẩn. Muốn thử lại, tạo một ca mới và phân công lại thí sinh.

## 3. Tạo một ca từ đầu

1. Quản trị viên tạo tài khoản giảng viên và thí sinh.
2. Giảng viên mở **Ngân hàng câu hỏi → Soạn câu hỏi**. Chọn kỹ năng và phần thi. Các câu cùng đoạn văn, ảnh hoặc âm thanh dùng chung một nhóm. Khi cần thay ngữ liệu, tạo nhóm mới.
3. Với Nghe hoặc Đọc, nhập ít nhất hai phương án và chọn một đáp án đúng. Có thể dùng tệp nghe mẫu `huong-dan.wav`. Tải lên ảnh hoặc âm thanh tối đa 2 MB mỗi tệp. Với tệp lớn hơn, chép vào templates/uploads rồi nhập tên tệp.
4. Với Viết hoặc Nói, tạo **Bộ tiêu chí chấm**. Nếu chấm theo từng tiêu chí thì tổng điểm thành phần phải bằng điểm tối đa của bộ. Nếu chấm một điểm chung thì bỏ trống các dòng thành phần.
5. Vào **Soạn đề thi**. Đặt tên đề, nhập số giây cho mỗi kỹ năng cần dùng. Đánh số câu từ 1 theo thứ tự mong muốn. Để trống các câu không chọn. Chọn bộ chấm cho từng câu Viết và Nói. Lưu đề.
6. Vào **Quản lý kỳ thi**, tạo kỳ thi rồi thêm ca. Đặt giờ mở trong tương lai, ví dụ sau 5 phút. Chọn đề, thí sinh và giảng viên chấm. Người tạo kỳ phải chọn cả tên mình nếu muốn trực tiếp chấm.
7. **Lưu bản nháp** rồi **Công bố bản đã lưu** trước giờ mở. Nếu cần chỉnh, thu hồi trước giờ mở. Giờ ngừng nhận lượt mới chỉ giới hạn lúc bắt đầu. Thí sinh đã vào vẫn làm theo thời lượng từng kỹ năng.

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
- answers.audio_asset_id là mã số trong tên tệp `<mã>.webm`. Ứng dụng tạo thư mục riêng `C:\laragon\toeic-ghi-am` theo cấu trúc Laragon mặc định. PHP cần quyền ghi thư mục này. Có thể đặt lại biến `$thuMucGhiAm` trong config.local.php. Luôn để thư mục bên ngoài thư mục web và sao lưu cùng cơ sở dữ liệu.
- Mỗi lượt có một kết quả hiện hành cho mỗi kỹ năng. Trước công bố, hệ thống lấy phiếu mới nhất cho từng câu và giữ các phiếu cũ. Sau công bố, điểm bị khóa.
- Nghe và Đọc hiện số câu đúng ngay khi chốt bài. Đáp án và lời giải chỉ mở khi ca ngừng nhận lượt mới và mọi lượt đã chốt. Trong ca mẫu, thời điểm này sớm nhất là 30 ngày sau khi nhập. Để thử nhanh, tạo ca mới có khoảng nhận lượt ngắn.
- Chưa có bảng quy đổi chính thức. Hệ thống hiển thị điểm thô từng kỹ năng. Đây là ứng dụng thi theo ca, chưa có luyện tập độc lập theo phần.
- Nếu ngân hàng câu hỏi lớn và biểu mẫu vượt giới hạn, tăng max_input_vars trong php.ini rồi khởi động lại Apache. Ví dụ một đề 200 câu có thể dùng thiết lập mặc định khi ngân hàng chỉ chứa các câu của đề đó.
