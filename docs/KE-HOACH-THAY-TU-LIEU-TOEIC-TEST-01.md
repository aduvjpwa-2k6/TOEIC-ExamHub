# Kế hoạch đưa TOEIC Test 01 vào ExamHub

## Kết quả triển khai

Đã tạo bảng đối soát [toeic-test-01-du-lieu.json](toeic-test-01-du-lieu.json), nhập [nhom9-toeic-test-01.sql](../database/nhom9-toeic-test-01.sql) vào `nhom9` và bổ sung bộ đề vào gói cài mới `nhom9.sql`. Hai ca **Nghe và Đọc · 200 câu** và **Bốn kỹ năng · 219 câu** đã được công bố dưới kỳ thi **TOEIC Test 01 · Tư liệu mới**. Cả hai dùng 50 phút luyện tập Nghe, do phòng thi phát từng tệp theo thao tác người dùng.

Part 7 dùng 15 ảnh tài liệu cắt từ PDF để giữ nguyên bố cục bảng biểu, tin nhắn và ký hiệu. Có thể mở ảnh phóng to trong tab mới. Đã đặt quy tắc Apache chặn thư mục nguồn `docs/`. Đã kiểm tra đủ 200 đáp án, trong đó 191 ô khớp giữa OCR và đối chiếu hình ảnh, 9 ô còn lại lấy từ ảnh đáp án. Các kiểm thử cấu trúc và chấm điểm đã chạy trên CSDL riêng. Chưa thực hiện một lượt nghe thủ công hết 54 đoạn.

## Phạm vi

Bộ tư liệu mới cung cấp **200 câu Nghe và Đọc**. Đề mẫu hiện tại có **219 câu**, gồm 100 Nghe, 100 Đọc, 11 Nói và 8 Viết. Đề xuất tạo một đề Nghe và Đọc mới để kiểm thử, sau đó tạo bản 219 câu mới bằng cách dùng chung 200 câu đã đối soát và giữ 19 câu Nói, Viết hiện tại. Giữ các đề và bài làm cũ ở nguyên bản để xem lại.

## Kiểm kê tư liệu

| Nguồn trong `docs/Đề thi TOEIC 1/` | Kết quả kiểm tra | Dữ liệu sẽ lấy |
| --- | --- | --- |
| `EBOOK/LC-TEST 1.pdf` | 11 trang PDF, có sáu ảnh đầu đề, câu hỏi Part 3–4 và năm hình tham chiếu trong các nhóm bài nghe | Ảnh Part 1, bảng hoặc sơ đồ, câu hỏi và phương án có in trong đề |
| `File nghe đề 1/` | 54 MP3 khác nhau, tên tệp phủ đúng câu 1–100, không trùng hoặc thiếu dải câu. Tổng thời lượng khoảng 44 phút 14 giây | Audio phát trong phần Nghe |
| `EBOOK/RC-TEST 1.pdf` | 28 trang PDF, có câu 101–200. Part 7 gồm 10 nhóm một tài liệu, hai nhóm hai tài liệu và ba nhóm ba tài liệu | Câu hỏi, phương án, đoạn văn, tin nhắn, bảng và biểu mẫu |
| `Đáp án LR/ANSWER KEY [LISTENING].pdf` và `Đáp án LR/ANSWER KEY [READING].pdf` | Mỗi PDF có 4 trang và chứa đáp án của nhiều đề. Khối cần lấy là **TEST 1** ở phần trên bên trái trang PDF thứ 2 | Đáp án đúng cho câu 1–100 và 101–200 |

Không có thư mục ảnh rời hoặc tư liệu Nói, Viết trong bộ này. Đã kiểm tra ảnh và sơ đồ trên PDF, tên và thời lượng các MP3. Chưa nghe đối chiếu từng MP3 với nội dung câu và chưa nhập bảng đáp án.

## Cách ghép câu với ngữ liệu

| Part | Câu | Cách tạo nhóm và lưu |
| --- | --- | --- |
| 1 · Nghe | 1–6 | Sáu nhóm, mỗi nhóm một ảnh từ ba trang PDF đầu và một MP3 trùng số câu. Chỉ hiện A–D khi thi. |
| 2 · Nghe | 7–31 | 25 nhóm, mỗi nhóm một MP3 trùng số câu. Chỉ hiện A–C. Nội dung các phương án được đọc trong audio, nên chưa cần bản chép lời để chấm. |
| 3 · Nghe | 32–70 | 13 nhóm ba câu, mỗi nhóm dùng chung một MP3. Trích câu hỏi và bốn phương án từ PDF. Gắn hình đúng vào các nhóm **62–64**, **65–67**, **68–70**. |
| 4 · Nghe | 71–100 | 10 nhóm ba câu, mỗi nhóm dùng chung một MP3. Trích câu hỏi và bốn phương án từ PDF. Gắn hình đúng vào các nhóm **95–97** và **98–100**. |
| 5 · Đọc | 101–130 | 30 câu độc lập. Nhập câu và bốn phương án theo thứ tự gốc. |
| 6 · Đọc | 131–146 | Bốn đoạn, mỗi đoạn bốn câu. Chuẩn hóa chỗ trống thành `(131) ____` và các số tương ứng để bấm được trong phòng thi. |
| 7 · Đọc | 147–200 | Giữ đúng 15 nhóm theo đề. Tách tài liệu bằng dòng `---` theo cơ chế hiện có. Giữ các ký hiệu chèn câu, thứ tự tin nhắn, số tiền và thông tin bảng. Nếu bảng hoặc biểu mẫu mất ý nghĩa khi chuyển sang văn bản, dùng ảnh cắt đúng vùng ngữ liệu. |

Số câu trên PDF dùng để đối soát. ID trong MySQL do hệ thống cấp. Trong `nhom9`, lưu ngữ liệu vào `question_groups.passage_text`, đường dẫn ảnh vào `question_groups.image` và đường dẫn MP3 vào `question_groups.audio`. Lưu A–D và đáp án đúng qua `question_options.option_code` và `is_correct`. Đề Nghe, Đọc dùng cấu trúc hiện có. `answers.audio` vẫn dành cho bản ghi WebM của thí sinh ở kỹ năng Nói.

## Các bước thực hiện

1. **Lập bảng đối soát nguồn.** Mỗi câu có số gốc, Part, mã nhóm, trang PDF, tệp MP3 hoặc ảnh, các phương án và đáp án. Dùng số in trên đề để ghép, nên một nhóm kéo dài qua hai trang vẫn giữ chung một mã.
2. **Chuẩn hóa câu và cắt hình.** Dùng OCR làm bản nháp, sau đó so trực tiếp với PDF. Đọc theo cột đối với trang hai cột. Ưu tiên rà số câu, ký hiệu A–D, chỗ trống, bảng và mẫu biểu. Cắt sáu ảnh Part 1 và năm hình tham chiếu phần Nghe, chỉ lấy vùng cần hiển thị. Chép 54 MP3 sang thư mục riêng, ví dụ `templates/uploads/mau/test-01-lr/`. Ghi cả tên nguồn và đường dẫn mới trong bảng đối soát.
3. **Đối chiếu đáp án độc lập.** Lấy đúng khối Test 1 ở mỗi PDF đáp án. So lại đủ 200 cặp số câu và đáp án với ảnh PDF gốc, nhất là các ô OCR dễ nhầm hoặc đọc sai cột. Mỗi câu phải có đúng một phương án chính xác. Part 2 chỉ nhận A–C.
4. **Nhập vào CSDL thử.** Sinh tệp nhập riêng để thêm nhóm, câu, phương án, đề và thứ tự Part. Tạo đề Nghe và Đọc mới, thời lượng Đọc theo nguồn là 75 phút. Giữ đề 219 câu cũ để đối chiếu. Sau khi đạt kiểm thử, tạo bản 219 câu mới nếu cần giữ luồng thi bốn kỹ năng. Dùng ca mới để chuyển sang đề mới nhằm giữ lịch sử bài làm.
5. **Bảo vệ tài liệu nguồn.** Đã xác nhận Apache tại localhost trả mã HTTP 200 cho PDF đáp án trong `docs/`. Trước khi đưa đề vào ca có thí sinh, chặn truy cập web vào thư mục nguồn hoặc lưu nguồn ngoài thư mục web. Chỉ đưa MP3 và ảnh cần hiển thị vào thư mục phục vụ phòng thi. Nhập đáp án vào CSDL và kiểm tra quyền mở đáp án qua trang Kết quả.
6. **Chạy thử và cập nhật gói mẫu.** Chạy thử một ca bằng tài khoản thí sinh. Khi đạt tiêu chí bên dưới, đưa phần nhập mới vào `database/nhom9.sql` và cập nhật hướng dẫn. Với CSDL đã vận hành, dùng tệp nhập thêm đã kiểm chứng để tránh nhập lại dữ liệu khởi tạo.

## Tiêu chí nghiệm thu

- Có đúng 200 câu, đủ dải 1–200 và đúng số câu theo từng Part. Có đúng 54 nhóm Nghe có audio theo các dải câu đã kiểm kê. Tất cả đường dẫn ảnh và âm thanh đều mở được trong phòng thi.
- Sáu ảnh Part 1 và năm hình tham chiếu Part 3–4 hiển thị đúng nhóm. Part 6 cuộn đến đúng câu khi bấm chỗ trống. Part 7 hiển thị đủ tài liệu và đúng thứ tự, kể cả nhóm 196–200 kéo dài qua hai trang.
- Nghe thử các điểm đầu, cuối và điểm chuyển giữa các Part. Tên tệp đủ dải câu vẫn cần được đối chiếu với tiếng đọc thực tế. Với tổng audio 44 phút 14 giây, đồng hồ 45 phút chỉ còn khoảng 46 giây cho thao tác bấm phát, chuyển nhóm và chờ tải. Cần đo một lượt làm thực tế trước khi chốt chế độ thi. Có thể dùng chế độ luyện tập với thời gian phù hợp hoặc triển khai phát nối tiếp để thử mốc 45 phút.
- Chấm thử theo bộ đáp án đã kiểm tra và đạt 100/100 cho từng kỹ năng Nghe, Đọc. Xác nhận đáp án không xuất hiện trong lúc làm bài và chỉ mở theo quy tắc công bố hiện có.
- Nếu phát hành đề 219 câu mới, kiểm tra lại thời lượng, giao diện và chấm điểm của 19 câu Nói, Viết được dùng lại. Bài Nói mẫu đã nộp và các bài làm cũ vẫn xem, nghe được.
