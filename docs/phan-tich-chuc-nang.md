# Phân tích chức năng TOEIC-ExamHub

Nguồn nghiệp vụ là hai sheet `Ma trận chức năng` và `CSDL` trong [ma trận Excel](Ma%20tr%E1%BA%ADn%20ch%E1%BB%A9c%20nawg.xlsx). [Tài liệu cấu trúc TOEIC](C%E1%BA%A5u-tr%C3%BAc-thi-TOEIC.html) cung cấp danh mục dạng bài tham chiếu. Mẫu Word của hệ thống diễn đàn được dùng để tham khảo cách viết tác nhân, đầu vào, xử lý và kết quả. Các luồng suy ra từ CSDL và các quyết định thiết kế đề xuất được ghi rõ trong tài liệu.

## 1. Tác nhân và phạm vi quyền

| Tác nhân | Quyền theo ma trận | Phạm vi dữ liệu |
| --- | --- | --- |
| Khách | Đăng ký tài khoản | Biểu mẫu xác thực. Cột Khách ở dòng Đăng nhập là `0`; trang đăng nhập vẫn cần truy cập trước xác thực để tài khoản hiện có đăng nhập theo vai trò được cấp. |
| Học viên (`candidate`) | Đăng nhập, sửa hồ sơ, đăng ký kỳ và ca, xem kỳ/ca/đề, tìm bài nộp và xem điểm | Dữ liệu của mình và các kỳ/ca được phép xem. Quyền xem đề chịu điều kiện cấp đề và chính sách xem lại. |
| Giảng viên (`lecturer`) | Đăng nhập, sửa hồ sơ, quản lý kỳ/ca/đề/câu hỏi/bộ tiêu chí, phân công và chấm, xem điểm, tìm câu hỏi và bài nộp | Kỳ do mình quản lý và ca được giao chấm. Phạm vi chia sẻ đề và ngân hàng giữa giảng viên cần chốt. |
| Admin (`admin`) | Đăng nhập, sửa hồ sơ, thêm/sửa/xóa/khóa tài khoản | Quản trị tài khoản. Quyền thi và chấm áp dụng theo cột vai trò trong ma trận. |

Mỗi lần đọc hoặc thay đổi dữ liệu, hệ thống kiểm tra tài khoản đang hoạt động, vai trò, quan hệ với đối tượng và trạng thái nghiệp vụ. Ví dụ, giảng viên được giao chấm ca A được xem bài cần chấm của ca A. Quyền quản lý lịch và kho đề của ca dựa trên quyền quản lý kỳ.

## 2. Cấu trúc kỳ thi và bài thi

- Cây nghiệp vụ người dùng đi theo **Kỳ thi → Kỹ năng → Part/Dạng bài → Cụm ngữ liệu → Câu hỏi**. Ca và đề là ngữ cảnh cấp nội dung. Bên dưới một kỳ có các ca, mỗi ca có kho đề và lượt làm giữ một đề đã được gán.
- Cây dữ liệu đề đi theo `tests → test_skills → test_sections → test_groups → test_questions`. Mỗi Part thuộc đúng kỹ năng, mỗi cụm lấy ngữ liệu từ `QUESTION_GROUPS`, mỗi vị trí câu lấy nội dung từ `questions`. Câu độc lập dùng cụm một câu. Đề lưu thứ tự kỹ năng, Part, cụm và câu.
- Đề có thể chứa một hoặc nhiều kỹ năng theo cấu hình. Đề theo mẫu TOEIC đầy đủ kiểm tra số câu, thứ tự và thời gian theo mẫu tương ứng. Đề tùy biến dùng cấu hình của đề. Các dạng Nói/Viết được lưu như Part thuộc từng kỹ năng, dùng khóa `(skill_id, part_number)`. Nhãn hiển thị ưu tiên tên dạng bài.

| Kỹ năng | Part hoặc dạng bài theo tài liệu nội bộ |
| --- | --- |
| Nghe | Part 1 Photographs (6), Part 2 Question-Response (25), Part 3 Conversations (39), Part 4 Talks (30). |
| Đọc | Part 5 Incomplete Sentences (30), Part 6 Text Completion (16), Part 7 Reading Comprehension (54). |
| Nói | Dạng 1 đọc thành tiếng (câu 1–2), dạng 2 mô tả tranh (3–4), dạng 3 trả lời câu hỏi (5–7), dạng 4 trả lời dựa trên thông tin (8–10), dạng 5 trình bày quan điểm (11). |
| Viết | Dạng 1 viết câu theo tranh (câu 1–5), dạng 2 phản hồi yêu cầu bằng văn bản (6–7), dạng 3 viết luận nêu quan điểm (8). |

## 3. Đặc tả các luồng chức năng

| Luồng và dòng Excel | Tác nhân và đầu vào | Xử lý và nhánh ngoại lệ | Kết quả |
| --- | --- | --- | --- |
| **F01. Xác thực và hồ sơ** (2–4) | Khách gửi thông tin đăng ký. Tài khoản gửi thông tin đăng nhập hoặc dữ liệu hồ sơ của mình. | Kiểm tra trường bắt buộc, tên đăng nhập duy nhất và mật khẩu. Đăng ký tự phục vụ cấp vai trò Học viên. Khi đăng nhập, xác minh mật khẩu và trạng thái. Hồ sơ chỉ cập nhật trường được phép. Đăng xuất kết thúc phiên. | Tài khoản mới, phiên đăng nhập theo vai trò hoặc hồ sơ cập nhật. Dữ liệu sai hay tài khoản bị khóa trả lỗi phù hợp. |
| **F02. Quản lý tài khoản** (5–8) | Admin chọn tài khoản hoặc nhập tài khoản mới, vai trò và thao tác. | Kiểm tra trùng tên, vai trò và dữ liệu phụ thuộc. Khóa chặn truy cập theo trạng thái hiện hành. Đề xuất chặn xóa cứng khi tài khoản đã có dữ liệu kỳ, bài hoặc điểm và dùng khóa tài khoản. | Danh sách cập nhật hoặc thông báo ràng buộc. |
| **F03. Quản lý kỳ thi** (11–17) | Giảng viên nhập thông tin kỳ, chọn học viên hoặc thêm ca. Học viên mở kỳ được phép xem. | Kiểm tra quyền quản lý trước khi tạo/sửa/xóa, gán thí sinh hoặc thêm ca. Đề xuất chặn xóa kỳ có ca hoặc lịch sử. Dòng 17 “Xóa ca thi trong kỳ thi” có toàn `0`; thao tác tại trang kỳ chờ làm rõ với chức năng xóa ca ở dòng 20. | Mã kỳ, danh sách ca/thí sinh hoặc thông báo xung đột. |
| **F04. Quản lý ca và kho đề** (18–24) | Giảng viên chọn kỳ, lịch, ca, thí sinh và đề. Học viên mở ca được phép truy cập. | Kiểm tra giờ đóng sau giờ mở, ca thuộc đúng kỳ, thí sinh/đề chưa có trong ca và đề sẵn sàng cấp. Đề xuất khóa thao tác làm mất lịch sử sau khi phát sinh lượt thi. Ca có `published_at` phục vụ hiển thị cho người được phân công. | Ca, kho đề, danh sách phân công và mã dự thi. |
| **F05. Đăng ký kỳ và ca** (9–10) | Học viên chọn kỳ rồi ca. Giảng viên có thể gán theo F03/F04. | Kiểm tra điều kiện tham gia, quan hệ kỳ–ca và trùng đăng ký. `session_candidates` ghi nhận một phân công cho mỗi học viên trong một ca. Quy trình đăng ký cấp kỳ, hiển thị ca để tự đăng ký và điều kiện mở đăng ký chờ chốt. | Trạng thái đăng ký và mã dự thi sau khi có phân công ca, hoặc lý do chưa thể đăng ký. |
| **F06. Quản lý đề** (25–31) | Giảng viên tạo/sửa/xóa/xem đề, thêm kỹ năng/Part/câu, gán bộ tiêu chí. Học viên xem phần đề được phép. | Chọn kỹ năng, Part đúng kỹ năng, cụm đúng Part và câu đúng cụm. Valid hóa thứ tự, thời gian, đáp án và bộ tiêu chí theo §4. Kiểm tra đề đã được sử dụng trước khi sửa/xóa. Xem đề từ phía học viên chỉ cấp nội dung phù hợp giai đoạn và luôn kiểm tra quyền theo lượt. | Cấu trúc đề để xem trước hoặc cấp vào kho ca. Thông báo cụ thể tại kỹ năng, Part hoặc câu thiếu cấu hình. |
| **F07. Ngân hàng câu hỏi** (32–35, 46) | Giảng viên tạo/sửa/xóa câu mẫu, gán bộ tiêu chí hoặc tìm theo nội dung/kỹ năng. | Chọn kỹ năng → Part → tạo/chọn nhóm. Nhập ngữ liệu, câu hỏi, lựa chọn hoặc yêu cầu trả lời. Lọc kết quả theo phạm vi truy cập. Câu đã dùng chỉ được sửa theo cơ chế bảo toàn dữ liệu cũ. | Câu và cụm có thể chọn vào đề hoặc kết quả tìm kiếm. |
| **F08. Bộ tiêu chí** (36–42) | Giảng viên nhập mã, tên, điểm tối đa, danh sách và thứ tự tiêu chí. | Kiểm tra mã duy nhất, mức điểm dương và ràng buộc tiêu chí. Xem, thêm, sửa, xóa bộ và tiêu chí theo quyền. Bộ đã được dùng để chấm cần bảo toàn phiên bản đã áp dụng. Cách chấm tổng thể hoặc theo tiêu chí chi tiết cần được xác định khi cấu hình. | Bộ tiêu chí có thể gán cho câu Viết/Nói hoặc lỗi điều kiện. |
| **F09. Làm và nộp bài** (suy ra từ CSDL lượt thi) | Học viên có phân công ca, mã dự thi và lượt đang làm nếu có. | Khi tạo lượt mới, kiểm tra ca đã công bố, giờ vào thi và kho đề. Tạo tối đa một lượt cho mỗi phân công, gán cố định đề và vị trí câu. Lưu đáp án theo câu của lượt, chuyển kỹ năng theo thứ tự và xử lý hết giờ theo §4. Yêu cầu vào lại phục hồi lượt đang làm, dùng hạn đã lưu. | Lượt thi, trạng thái lưu hoặc xác nhận bài đã chốt. |
| **F10. Phân công và chấm** (43–44) | Giảng viên quản lý chọn người chấm theo ca. Người được phân công chọn bài đã chốt và nhập điểm. | Kiểm tra ca được giao, bài thuộc ca và dạng chấm phù hợp. Hệ thống tính số câu đúng Nghe/Đọc. Viết/Nói dùng bộ tiêu chí của vị trí câu trong đề đã cấp. Kiểm tra điểm từng tiêu chí và điểm tổng. Lưu mỗi lần chấm riêng. | Phân công, phiếu chấm hoặc kết quả từng kỹ năng. Việc chọn lần chấm chính thức và công bố cần quy tắc riêng. |
| **F11. Tìm bài nộp và xem điểm** (45, 47) | Học viên tìm bài của mình. Giảng viên tìm trong kỳ/ca mình có quyền xem. | Lọc theo kỳ, ca và trạng thái trong phạm vi quyền. Điểm hiện cho học viên theo mốc công bố. Chính sách xem lại câu, đáp án chuẩn, lời giải và nhận xét cần được cấu hình trước khi trả nội dung. | Danh sách bài, tiến độ chấm và kết quả theo kỹ năng. |

## 4. Quy tắc cần giữ xuyên suốt

**Bộ tiêu chí.** Chỉ gán cho câu Viết/Nói. Ở ngân hàng, bộ tiêu chí là mặc định đề xuất. Khi đưa câu vào đề, đề xuất sao chép mặc định vào `test_questions.criteria_set_id` và cho giảng viên đổi sang bộ phù hợp trước khi cấp đề. Phiếu chấm đọc bộ tại vị trí câu đã cấp. Nghe/Đọc dùng phương án và đáp án đúng, với `criteria_set_id = NULL`. Viết/Nói cần đủ cấu hình bộ tiêu chí trước khi đề sẵn sàng cấp. Vì CSDL chưa có trường phạm vi kỹ năng/dạng bài của bộ, cần bổ sung quy tắc hoặc dữ liệu để lọc và kiểm tra tương thích.

**Đáp án theo dạng.** Nghe/Đọc dùng lựa chọn theo đúng số phương án, trong đó Listening Part 2 có A–C. Câu chỉ phát phương án qua âm thanh vẫn dùng nhãn lựa chọn. Viết lưu văn bản. Nói lưu tham chiếu tệp ghi âm theo câu và lượt. Mỗi câu có tối đa một bản ghi đáp án hiện tại.

**Thời gian và đồng thời.** `end_join_time` là hạn mở lượt mới. `submission_skills.deadline_at` là hạn làm của chặng, do máy chủ xác lập khi bắt đầu và giữ qua tải lại. Hạn chung của lượt áp dụng nếu có cấu hình. Đề xuất chốt trạng thái và đáp án bằng thao tác có thể thử lại an toàn, xử lý gửi trùng và loại bỏ yêu cầu sửa sau thời điểm chốt. CSDL hiện mô tả đồng hồ theo kỹ năng. Đồng hồ chuẩn bị, ghi âm hoặc cụm câu tính giờ riêng cần cấu hình bổ sung trước khi áp dụng.

**Lịch sử và điểm.** Quan hệ `submission_items` cố định vị trí câu nhưng vẫn dẫn về nội dung nguồn. Đề xuất bảo vệ nội dung, đáp án, ngữ liệu và bộ tiêu chí đã sử dụng bằng bản chụp/phiên bản hoặc khóa chỉnh sửa các bản ghi đang được tham chiếu. Kết quả lưu điểm thô, điểm quy đổi nếu có bảng quy đổi và thời điểm công bố. Khi chưa có quy đổi, hiển thị điểm thô và tối đa tương ứng.

## 5. Các điểm cần chốt trước khi triển khai

| Điểm còn mở | Dữ liệu hoặc quyết định cần bổ sung |
| --- | --- |
| Đăng ký kỳ, gán thí sinh vào kỳ và khám phá ca để đăng ký | Sheet CSDL hiện có liên kết theo ca. Cần mô hình đăng ký cấp kỳ và điều kiện xem ca chưa được phân công, hoặc quy tắc suy ra đăng ký cấp kỳ từ ca. |
| Dòng 17 và dòng 20 của ma trận | Xác định xóa ca tại trang quản lý ca tác động thế nào đến kỳ và điều kiện khi ca đã có bài. |
| Nhiều đề trong một ca | Chốt tiêu chí tương đương về tập kỹ năng, Part, thời gian và thang điểm nếu bốc ngẫu nhiên. |
| Đồng hồ dạng bài và quyền quay lại | Chốt theo từng cấu hình thi. Bổ sung dữ liệu cho giai đoạn chuẩn bị, trả lời và quy tắc chuyển Part nếu thực thi. |
| Chấm và công bố | Chốt vai trò được chọn lần chấm chính thức, công bố điểm, cấu hình kiểu barem và bảng quy đổi. |
| Vòng đời dữ liệu | Chốt phiên bản câu/đề/bộ tiêu chí, nơi lưu tệp ghi âm, quyền xem lại và thời điểm hiện đáp án/lời giải. |

Xem [phân tích trang và điều hướng](phan-tich-trang-va-luong-giao-dien.md) để đối chiếu màn hình theo mã F01–F11.
