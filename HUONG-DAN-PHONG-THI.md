# TOEIC ExamHub · Phòng thi bốn kỹ năng

## Chạy trên Laragon

1. Giải nén để có `C:\laragon\www\TOEIC-ExamHub\login.php`. Bật Apache và MySQL. Dùng PHP 8.1 trở lên, bật mysqli, mysqlnd, mbstring và fileinfo.
2. Nhập [database/nhom9.sql](database/nhom9.sql) một lần trong phpMyAdmin hoặc HeidiSQL. Tệp tạo CSDL `nhom9` và nạp dữ liệu thử.
3. Đặt `$tenCoSoDuLieu` trong `config.local.php` thành `nhom9` theo mẫu trong README.md. Bản giao không chứa mật khẩu MySQL cá nhân.
4. Truy cập [đăng nhập](http://localhost/TOEIC-ExamHub/login.php). Dùng **thisinh** với mật khẩu **123456**, chọn **TOEIC Test 01 · Tư liệu mới → Ca bốn kỹ năng · 219 câu → Vào phòng thi**. Đồng hồ bắt đầu chạy khi vào phòng. Ca mẫu nhận lượt mới trong 30 ngày kể từ khi nhập SQL.
5. Thử micro trên Chrome hoặc Edge ở localhost hoặc HTTPS. CSDL `nhom9` lưu WebM trong `answers.audio`. Đăng nhập **giangvien** và mở **Chấm bài → Ca mẫu Nói–Viết đã nộp** để nghe bản ghi tổng hợp, đọc câu trả lời mẫu và thực hành chấm từng kỹ năng.

### Nếu đang làm trên nhánh Git hiện tại

Giữ thư mục `.git`, cấu hình MySQL cục bộ, các tệp tải lên và CSDL cũ. Mã PHP hỗ trợ cả hai cấu trúc CSDL. Đề mẫu trong `nhom9` dùng ảnh và âm thanh từ `templates/uploads/mau/`.

| Tệp cần lấy từ bản mới | Mục đích |
|---|---|
| modules/submissions/lam-bai.php và cả thư mục modules/submissions/phong-thi/ | Điều phối và hiển thị phòng thi |
| includes/toeic.php, includes/luu-ghi-am.php, includes/luot-thi.php | Ghép nhóm, mốc giờ, tệp ghi âm và số câu |
| modules/submissions/cham-bai.php, modules/submissions/ket-qua.php | Đồng bộ số câu khi chấm và xem lại |
| templates/layouts/header.php, templates/assets/css/style.css | Phông chữ riêng cho trang kết quả |
| templates/assets/css/lam-bai.css, templates/assets/js/lam-bai.js, templates/assets/js/noi.js | Trình bày, tự lưu, đồng hồ, ghi âm |
| templates/uploads/mau/, database/nhom9.sql, ANH-MAU.md | Dữ liệu thực hành và nguồn ảnh |

## Cấu trúc đề thực hành

| Kỹ năng | Câu | Dạng bài |
|---|---|---|
| Listening · 50 phút | 1–6, 7–31 | 6 ảnh với A–D, 25 câu hỏi đáp với A–C. Chỉ phát nội dung đáp án qua audio. |
| Listening | 32–70, 71–100 | 13 hội thoại và 10 bài nói, mỗi nhóm ba câu. |
| Reading · 75 phút | 101–130, 131–146 | 30 câu hoàn thành câu, 4 văn bản có 4 chỗ trống mỗi bài. |
| Reading | 147–175, 176–200 | 10 bài đơn tổng 29 câu, 2 bộ kép và 3 bộ ba tổng 25 câu. |
| Speaking · 20 phút | 1–2, 3–4 | Đọc thành tiếng, tả ảnh. Chuẩn bị 3 giây, trả lời lần lượt 45 hoặc 30 giây. |
| Speaking | 5–7, 8–10 | Trả lời theo chủ đề hoặc lịch trình. Chuẩn bị 3 giây mỗi câu, trả lời 15, 15, 30 giây. Trước câu 8 có 45 giây đọc lịch. |
| Speaking | 11 | Nêu ý kiến. Chuẩn bị 3 giây, trả lời 60 giây. |
| Writing · 60 phút | 1–5 | 8 phút chung cho 5 câu. Mỗi ảnh có hai từ khóa. |
| Writing | 6, 7 | Từ phút 8 đến 18 cho email thứ nhất, phút 18 đến 28 cho email thứ hai. |
| Writing | 8 | Từ phút 28 đến 58 cho bài luận. Mục tiêu từ 300 từ. Hai phút cuối chỉ để xem và xác nhận nộp, không sửa. |

Thời gian Viết chi tiết cộng thành 58 phút. Hai phút xác nhận là lựa chọn mô phỏng của dự án. Nếu bài Viết ngắn hoặc cấu trúc khác, hệ thống dùng đồng hồ kỹ năng do giảng viên đặt. Với đề tùy chỉnh đủ 8 câu đúng thứ tự và thời lượng từ 58 phút, hệ thống áp dụng các mốc như bảng. Hết giờ kỹ năng, máy chủ chuyển tiếp khi nhận yêu cầu và chốt kết quả sau phần cuối.

Đề minh họa sử dụng văn bản tự soạn theo mẫu, ảnh từ Unsplash và giọng tổng hợp. Một số nhóm lặp dạng câu để thử giao diện. Thí sinh bấm phát mỗi đoạn nghe, có thể chuyển nhóm và nghe tiếp đoạn đang dở. Giới hạn phát lại trong cùng tab. Phần Nói dùng lời nhắc bằng chữ. Máy chủ khóa lượt ghi của từng câu khi bắt đầu đếm ngược 3 giây. Nếu tải lên thất bại, thí sinh có thể gửi lại cùng bản ghi. Máy chủ kiểm tra hạn kỹ năng và các mốc Viết. Điểm Nghe, Đọc là số câu đúng. Điểm Nói, Viết do giảng viên chấm theo điểm thô. Không có bảng quy đổi ETS.

## Đọc PHP theo một câu cụ thể

**Ví dụ chọn B ở câu 133.** Trong bảng câu hỏi, chọn 133 để mở nhóm 131–134. Bấm vào chỗ trống để cuộn đến câu tương ứng.

1. `dashboard.php` nhận yêu cầu vào phòng thi. Tệp này kiểm tra vai trò rồi mở `modules/submissions/lam-bai.php`.
2. `lam-bai.php` kiểm tra người sở hữu lượt và gọi `capNhatDongHo()`. Máy chủ lấy câu thuộc kỹ năng đang mở qua `cauCuaPhan()`.
3. `includes/toeic.php` đặt các câu có cùng nhóm lên một trang. Vòng lặp trong `khung.php` in từng trang. `ngu-lieu.php` in văn bản, `trac-nghiem.php` in lựa chọn.
4. Số 133 dùng để đọc trên màn hình. Ví dụ mã dòng lượt làm thực tế là 508 thì ô chọn gửi `tra_loi[508] = B`. PHP lấy mã 508 để tìm câu trong lượt này. Không dùng số 133 làm khóa lưu.
5. PHP kiểm tra B có thuộc các phương án của câu hay không. Nếu chưa có bản ghi, lệnh INSERT tạo dòng trong answers. Nếu đã có, UPDATE sửa dòng. Viết dùng `text_answer`. Với phần Nói, máy chủ tạo dòng mở lượt ghi rồi lưu bản WebM đầu tiên vào `audio` trong CSDL `nhom9`.
6. Khi máy chủ xác nhận, trình duyệt báo **All changes saved**. Có thể tải lại để kiểm tra. Cờ và vị trí xem nằm trong sessionStorage của tab, đáp án ở MySQL.
7. **Finish Reading** đóng kỹ năng đang thi. **Submit test** chốt phần cuối. Nếu chọn kết thúc toàn bài sớm, cả các phần chưa làm cũng bị đóng.

### Cú pháp thường gặp

| Cú pháp | Cách hiểu |
|---|---|
| $cau['id'] | Lấy giá trị cột id của một dòng |
| foreach ($cacCau as $cau) | Duyệt lần lượt từng câu |
| if, elseif, else | Chọn việc cần làm theo điều kiện |
| continue | Bỏ qua phần còn lại của lượt lặp này |
| require | Nạp tệp PHP tại vị trí đang viết |
| echo hienThi($chu) | In nội dung dưới dạng chữ để trình duyệt không hiểu thành mã HTML |
| list($tu, $den) = mocViet($so) | Nhận hai mốc thời gian do hàm trả về |
| Dấu ? trong SQL | Vị trí nhận giá trị truyền riêng qua mysqli |

Khi soạn Part 6, viết vị trí trống theo mẫu `(131) ____`. Với Part 7, nhập một dòng chỉ gồm `---` giữa hai tài liệu chung nhóm. Lưu từng nhóm Speaking 3 và 4 theo đúng thứ tự ba câu để nhận các mốc 15, 15, 30 giây.

## Cách kiểm tra

- Dùng ca bốn kỹ năng của TOEIC Test 01 để thử đủ 219 câu theo thứ tự Nghe, Đọc, Nói, Viết.
- Thử chọn và đổi đáp án, đánh dấu, tải lại, chuyển qua nhóm khác, tăng cỡ chữ và xem số câu đã làm.
- Chọn câu 5 phần Nói để thử đếm ngược ngắn. Chờ ghi xong, xác nhận đã lưu rồi mới chuyển phần. Sau khi nộp, mở phần Nói trong kết quả để nghe lại.
- Trong Viết, thử câu 6 lúc mới vào. Ô trả lời chưa mở. Sau mốc 8 phút, ô 6 mở và các ô 1–5 khóa.
- Dùng bản HTML riêng để xem ngay mọi dạng bài. Bản xem thử cho phép mở mọi câu Viết, không lưu vào CSDL, không tính điểm và đặt lại nội dung khi đổi kỹ năng.
