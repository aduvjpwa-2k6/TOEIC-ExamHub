# Phân tích trang và luồng giao diện TOEIC-ExamHub

Tài liệu này chuyển các luồng F01–F11 trong [phân tích chức năng](phan-tich-chuc-nang.md) thành màn hình và trạng thái giao diện. Các tên trang và bố cục dưới đây là thiết kế đề xuất để triển khai.

## 1. Điều hướng theo vai trò

| Vai trò | Mục điều hướng chính | Điểm vào sau đăng nhập |
| --- | --- | --- |
| Khách | Đăng nhập, Đăng ký | Điểm vào xác thực |
| Học viên | Kỳ thi, Bài nộp, Hồ sơ | Kỳ thi có thể tham gia và ca có thể tiếp tục |
| Giảng viên | Kỳ thi, Đề thi, Ngân hàng câu hỏi, Bộ tiêu chí, Chấm bài, Hồ sơ | Danh sách kỳ đang quản lý và lối vào các ca được giao chấm |
| Admin | Tài khoản, Hồ sơ | Danh sách tài khoản |

Trong ngữ cảnh thi, tiêu đề và điều hướng nội dung theo **Kỳ thi → Kỹ năng → Part/Dạng bài**. Tên ca và đề có thể xuất hiện cạnh thông tin kỳ hoặc trong phần tóm tắt lượt. Trước khi làm bài, học viên chọn ca để xác thực và nhận đề. Khi đã vào bài, nội dung, tiến độ và chấm điểm luôn theo kỹ năng và Part của đề đã cấp.

## 2. Danh mục trang

### Chung và quản trị

| Trang | Nội dung và thao tác | Trạng thái cần có |
| --- | --- | --- |
| Đăng nhập, Đăng ký (F01) | Biểu mẫu gắn nhãn, lỗi sát trường, trở về điểm truy cập hợp lệ sau xác thực. | Đang gửi, sai thông tin, tên trùng, tài khoản bị khóa, đăng ký thành công. |
| Hồ sơ (F01) | Thông tin hiện tại, nút lưu, biểu mẫu đổi mật khẩu riêng nếu có. | Lỗi trường, lưu thành công, phiên hết hạn. |
| Danh sách và biểu mẫu tài khoản (F02) | Danh sách theo vai trò/trạng thái, thêm, sửa, khóa, xóa theo ma trận. Hiển thị tài khoản đích trong hộp xác nhận. | Rỗng, không có kết quả, bị chặn bởi dữ liệu phụ thuộc, tài khoản đã khóa. |

### Học viên

| Trang | Nội dung và thao tác | Trạng thái cần có |
| --- | --- | --- |
| Danh sách kỳ thi (F03, F05) | Tên kỳ, kỹ năng dự kiến nếu xác định được, trạng thái tham gia, hành động xem kỳ/ca hoặc tiếp tục. | Có thể đăng ký theo chính sách, đã đăng ký, danh sách rỗng. |
| Chi tiết kỳ và chọn ca (F04–F05) | Thông tin kỳ, danh sách ca được phép xem, giờ mở/đóng vào thi, trạng thái đăng ký. | Chưa được phân công, đã có ca, chưa mở, đóng nhận lượt mới. |
| Xác nhận vào ca (F09) | Mã dự thi, thông tin lịch, nút bắt đầu hoặc tiếp tục. Kiểm tra âm thanh/micro khi cấu hình ca cần thiết. | Sai mã, chưa tới giờ, không có đề, có lượt đang làm, lượt đã chốt. |
| Hướng dẫn kỹ năng (F09) | Thứ tự kỹ năng của đề đã cấp, thời lượng, quy tắc điều hướng và thiết bị cho kỹ năng sắp làm. | Chưa bắt đầu, sẵn sàng, chờ máy chủ xác nhận thời gian. |
| Màn hình làm bài dùng chung (F09) | Kỳ thi, kỹ năng, Part, đồng hồ, tiến độ, cụm ngữ liệu, câu, điều khiển trả lời và trạng thái lưu. | Đang tải, đang làm, đang lưu, mất kết nối, chuyển kỹ năng, hết giờ. |
| Rà soát và xác nhận nộp (F09) | Tổng hợp số câu đã trả lời/chưa trả lời theo kỹ năng và Part. Chỉ có lối quay lại câu nếu cấu hình cho phép. | Có câu trống, đang chốt, đã nộp, đã chốt do hết hạn. |
| Bài nộp và chi tiết kết quả (F11) | Tìm theo kỳ/ca, trạng thái bài, điểm theo kỹ năng và dữ liệu xem lại được phép. | Đang chờ chấm, đã chấm chờ công bố, đã công bố, hết hạn. |

### Giảng viên

| Trang | Nội dung và thao tác | Trạng thái cần có |
| --- | --- | --- |
| Danh sách và biểu mẫu kỳ thi (F03) | Tìm kỳ, tạo/sửa/xóa theo quyền, mở chi tiết kỳ. | Rỗng, lỗi dữ liệu, kỳ có dữ liệu phụ thuộc. |
| Chi tiết kỳ thi (F03–F05) | Tổng quan, danh sách ca, thao tác thêm ca và gán thí sinh theo quy trình đã chốt. | Ca chưa cấu hình đủ, kỳ chưa có ca. Quyền “Xóa ca thi trong kỳ thi” chờ làm rõ. |
| Chi tiết và biểu mẫu ca (F04, F10) | Lịch mở/đóng, danh sách thí sinh, kho đề, người chấm và bài nộp theo ca. | Chưa công bố, không có kho đề, trùng phân công, đã có lượt. |
| Danh sách đề, trình soạn và xem trước (F06) | Danh sách theo kỹ năng. Trình soạn có cây Kỹ năng → Part → Cụm → Câu, khu vực chỉnh sửa và chỉ báo lỗi tại từng mục. Xem trước theo màn hình thí sinh. | Đề thiếu câu/thời gian/bộ tiêu chí, câu sai Part, đề đủ cấu hình, dữ liệu đã sử dụng. |
| Ngân hàng và biểu mẫu câu hỏi (F07) | Lọc nội dung, kỹ năng, Part. Soạn nhóm ngữ liệu và các câu con, xem trước audio/ảnh/đoạn văn. | Không có kết quả, thiếu media bắt buộc, câu đang được tham chiếu. |
| Danh sách và chi tiết bộ tiêu chí (F08) | Quản lý bộ, điểm tối đa và thứ tự tiêu chí. Cho xem nơi đang sử dụng bộ nếu có dữ liệu liên kết. | Mã trùng, sai giới hạn điểm, bộ đã dùng, lỗi không tương thích khi gán. |
| Danh sách chấm và màn hình chấm (F10–F11) | Lọc bài theo kỳ, ca, kỹ năng và trạng thái. Mở bài ở Part/câu cần chấm, xem đề và bài trả lời cạnh phiếu chấm. | Chưa nộp, chưa được phân công, câu bỏ trống, đang lưu, có nhiều lần chấm, chờ công bố. |

## 3. Luồng chuyển trang

1. **Học viên dự thi.** Đăng nhập → Kỳ thi → Chi tiết kỳ → Đăng ký/chọn ca → Xác nhận vào ca → Hướng dẫn kỹ năng đầu tiên → Các Part theo thứ tự → Kỹ năng tiếp theo nếu có → Xác nhận nộp → Chi tiết bài nộp. Khi tải lại hoặc vào từ đường dẫn của một lượt đang làm, hệ thống khôi phục đúng kỹ năng/Part và hạn đã lưu. Khi lượt đã chốt, mở trang chi tiết bài nộp.
2. **Giảng viên chuẩn bị kỳ.** Kỳ thi → Chi tiết kỳ → Thêm ca → Chi tiết ca → Gán thí sinh và thêm đề → Kiểm tra điều kiện công bố → Danh sách bài nộp. Trang chi tiết ca dẫn đến cấu hình riêng cho kho đề và phân công chấm.
3. **Giảng viên soạn đề.** Đề thi → Trình soạn → Kỹ năng → Part/Dạng bài → Chọn cụm/câu từ ngân hàng → Gán bộ tiêu chí nếu là Viết/Nói → Xem trước → Lưu cấu hình → Cấp đề vào kho ca. Nếu mở ngân hàng từ trình soạn, bộ lọc giữ đúng kỹ năng và Part, rồi trả người dùng về vị trí đang soạn.
4. **Giảng viên chấm.** Danh sách chấm → Kỳ/ca được giao → Bài đã chốt → Kỹ năng Viết/Nói → Part/câu → Lưu lần chấm → Cập nhật tiến độ. Việc chọn điểm chính thức và công bố đi theo chính sách được chốt trong F10–F11.
5. **Học viên xem điểm.** Bài nộp → Chọn kỳ/ca → Chi tiết → Kết quả được công bố theo kỹ năng → Xem lại phần được phép. Đường dẫn trực tiếp kiểm tra lại chủ bài, quyền và trạng thái công bố.

## 4. Các điểm xử lý đặc biệt trên giao diện

| Tình huống | Thiết kế và phản hồi |
| --- | --- |
| Quyền gán bộ tiêu chí | Ở câu Viết/Nói, hiển thị lựa chọn bộ tiêu chí, nguồn mặc định từ ngân hàng và bộ áp dụng tại vị trí đề. Lọc bộ theo kỹ năng/dạng khi dữ liệu tương thích có sẵn. Nếu thiếu bộ ở một câu, dẫn thẳng đến câu đó khi kiểm tra đề. Với Nghe/Đọc, hiển thị cấu hình phương án và đáp án đúng. |
| Nghe | Trình phát nằm ở cụm khi nhiều câu dùng chung audio. Part 1 có ảnh, Part 2 chỉ hiển thị A–C nếu lựa chọn nằm trong audio. Part 3–4 giữ ngữ liệu chung khi đổi giữa các câu của cùng cụm. Việc phát lại theo cấu hình thi. |
| Đọc | Part 5 hiển thị câu độc lập. Part 6–7 đặt đoạn đọc cạnh nhóm câu trên màn hình rộng, xếp dọc trên màn hình hẹp. Các đoạn đơn/kép/ba giữ đúng thứ tự nguồn. |
| Viết | Câu theo tranh có ảnh và từ khóa, câu phản hồi có yêu cầu gốc, câu luận có đề bài. Trình soạn hiển thị trạng thái lưu và số từ khi dạng bài cần. Quy tắc số từ được truyền theo cấu hình. |
| Nói | Hiển thị bước xin quyền micro, thử thiết bị, chuẩn bị, ghi âm và gửi tệp. Phân biệt đã ghi và đã lưu thành công. Nếu tệp lỗi hoặc trình duyệt từ chối quyền, báo rõ cách thử lại trong thời gian còn lại theo quy định ca. Khi có đồng hồ theo dạng, hiển thị riêng pha chuẩn bị và trả lời dựa trên cấu hình. |
| Đồng hồ và chuyển chặng | Trang ca ghi “Hạn bắt đầu lượt mới”. Trang thi hiển thị thời gian còn lại của kỹ năng hoặc hạn chung nếu áp dụng. Thông báo mốc quan trọng bằng chữ, tránh đọc đồng hồ mỗi giây cho trình đọc màn hình. Hết giờ chuyển theo trạng thái máy chủ và giải thích bài đã được xử lý thế nào. |
| Lưu bài và nộp bài | Hiển thị Đang lưu, Đã lưu hoặc Chưa lưu được. Giữ phần nhập còn trên màn hình khi gửi thất bại; khi kết nối lại, chỉ gửi nếu lượt và chặng còn mở. Khóa gửi lặp khi chờ phản hồi và ưu tiên trạng thái bài từ máy chủ. Nếu bước nộp mất phản hồi, tải lại trạng thái trước khi hiện xác nhận hoặc cho thử lại. |
| Chấm và xem điểm | Người chấm thấy câu hỏi, đáp án đã nộp, bộ tiêu chí của đề và giới hạn điểm. Học viên thấy rõ “Chờ chấm” và “Chờ công bố”. Điểm thô và quy đổi có nhãn riêng. |
| Thay đổi quyền hoặc liên kết sai | Đường dẫn mang ngữ cảnh kỳ và đối tượng. Kiểm tra quan hệ giữa kỳ, ca, đề, lượt và người thực hiện. Khi đối tượng hết hiệu lực hoặc quyền thay đổi, hiện thông báo và đường về trang hợp lệ. |

## 5. Định hướng giao diện theo UI/UX Pro Max

Tra cứu trong `skills/ui-ux-pro-max-skill` với nhóm sản phẩm quản lý kỳ thi trên web và hướng dẫn UX về phản hồi biểu mẫu, bàn phím và focus. Áp dụng bố cục quản trị có bảng, bộ lọc và cột thao tác rõ. Màn hình thi ưu tiên vùng đọc/nghe, vùng trả lời và thao tác nộp. Màn hình chấm đặt bài nộp cạnh phiếu chấm trên màn hình rộng và xếp dọc khi hẹp.

- Màu khởi điểm từ kết quả tra cứu gồm teal `#0F766E` cho thao tác chính, nền `#F8FAFC`, bề mặt `#FFFFFF` và chữ `#0F172A`. Dùng nhãn chữ cho trạng thái và kiểm tra tương phản chữ thường tối thiểu 4.5:1. Ưu tiên phông sans-serif hỗ trợ dấu tiếng Việt, cỡ nội dung từ 16 px ở màn hình làm bài.
- Bố cục đáp ứng ở màn hình điện thoại, máy tính bảng và máy tính. Thanh bên chuyển thành menu trên màn hình hẹp. Trình điều hướng câu có thể mở theo từng Part. Giữ đồng hồ và trạng thái lưu dễ tìm, chừa chỗ để thanh cố định không che điều khiển đang focus.
- Cho phép điều khiển bằng bàn phím, focus nhìn thấy, thứ tự tab theo bố cục và nhãn rõ cho lựa chọn, nút phát và ghi âm. Hộp xác nhận đưa focus về nút mở khi đóng. Vùng chạm ưu tiên tối thiểu 44 × 44 px.
- Biểu mẫu giữ dữ liệu đã nhập khi lỗi, gắn lỗi với trường tương ứng và báo trạng thái đang gửi, thành công hoặc thất bại. Danh sách có trạng thái tải, rỗng, không tìm thấy và lỗi tải.
- Nếu ảnh hoặc audio là một phần câu hỏi, nội dung trợ năng và hỗ trợ thi cần theo cấu hình để bảo toàn mục tiêu đánh giá của câu. Micro và âm thanh cần xác minh trên trình duyệt hỗ trợ trước khi đưa vào ca thi.

## 6. Kiểm tra trước khi dựng giao diện

- Mỗi vai trò thấy đúng điểm vào, thao tác và dữ liệu theo quyền. Đường dẫn trực tiếp cũng đi qua cùng kiểm tra.
- Hai luồng Nghe/Đọc và Viết/Nói đều giữ thứ tự **Kỳ thi → Kỹ năng → Part/Dạng bài**. Chỉ câu Viết/Nói có điều khiển gán bộ tiêu chí.
- Kiểm tra tiếp tục sau tải lại, hết giờ, mất kết nối khi nộp, quyền micro bị từ chối và truy cập kết quả trước công bố.
- Đối chiếu danh mục trang với F01–F11. Các thao tác còn chờ quyết định trong đặc tả chức năng cần xác nhận trước khi chốt hành vi giao diện.
