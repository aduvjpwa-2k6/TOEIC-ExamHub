-- Chạy trong CSDL nhom9 đang sử dụng. Chỉ bổ sung cách chấm và bộ mẫu.
-- Điểm, phiếu chấm và bộ đã gán cho đề cũ được giữ nguyên.
SET NAMES utf8mb4;

SET @lenh = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'criteria_sets' AND COLUMN_NAME = 'aggregation'),
    'DO 0', 'ALTER TABLE criteria_sets ADD COLUMN aggregation enum(''sum'',''average'',''levels'') NOT NULL DEFAULT ''sum''');
PREPARE cap_nhat FROM @lenh;
EXECUTE cap_nhat;
DEALLOCATE PREPARE cap_nhat;

SET @lenh = IF(EXISTS (SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'criteria_sets' AND COLUMN_NAME = 'scoring_guide'),
    'DO 0', 'ALTER TABLE criteria_sets ADD COLUMN scoring_guide text NULL');
PREPARE cap_nhat FROM @lenh;
EXECUTE cap_nhat;
DEALLOCATE PREPARE cap_nhat;

START TRANSACTION;
SET @them_bo_doc = NOT EXISTS (SELECT 1 FROM criteria_sets WHERE set_code='EH-TOEIC-speaking-1');
INSERT INTO criteria_sets (set_code, name, max_raw, aggregation, scoring_guide) VALUES
('EH-TOEIC-speaking-1', 'Speaking Part 1 · Đọc thành tiếng', 3, 'average', 'Chấm phát âm và ngữ điệu, trọng âm riêng từ 0 đến 3. Điểm câu là trung bình hai mức.'),
('EH-TOEIC-speaking-2', 'Speaking Part 2 · Mô tả tranh', 3, 'levels', '3 — Mô tả rõ các chi tiết chính, lời nói dễ hiểu và có liên kết.
2 — Mô tả được một số chi tiết liên quan nhưng còn thiếu hoặc có lỗi.
1 — Mô tả rất ít, rời rạc hoặc khó hiểu.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.'),
('EH-TOEIC-speaking-3', 'Speaking Part 3 · Trả lời câu hỏi', 3, 'levels', '3 — Trả lời trực tiếp, đủ ý và dễ hiểu.
2 — Đúng trọng tâm nhưng thiếu một phần nội dung hoặc diễn đạt chưa rõ.
1 — Câu trả lời rất hạn chế hoặc chỉ liên quan một phần.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.'),
('EH-TOEIC-speaking-4', 'Speaking Part 4 · Dùng thông tin cho sẵn', 3, 'levels', '3 — Chọn đúng thông tin, trả lời đầy đủ và dễ hiểu.
2 — Trả lời được nội dung chính nhưng thiếu hoặc sai một chi tiết.
1 — Chỉ nêu một phần nhỏ thông tin, hoặc diễn đạt rất khó hiểu.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.'),
('EH-TOEIC-speaking-5', 'Speaking Part 5 · Nêu quan điểm', 5, 'levels', '5 — Nêu quan điểm rõ, phát triển bằng lý do hoặc ví dụ phù hợp, diễn đạt mạch lạc.
4 — Quan điểm rõ và có phát triển, còn một số hạn chế nhỏ.
3 — Có quan điểm và phần giải thích, nhưng phát triển chưa đủ.
2 — Nêu được quan điểm, hỗ trợ rất ít hoặc thiếu rõ ràng.
1 — Phản hồi rời rạc, khó hiểu hoặc rất ít nội dung.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.'),
('EH-TOEIC-writing-1', 'Writing Part 1 · Viết câu theo tranh', 3, 'levels', '3 — Một câu đúng ngữ pháp, phù hợp hình và sử dụng cả hai từ yêu cầu.
2 — Có liên hệ với hình và hai từ yêu cầu, nhưng còn lỗi ngữ pháp.
1 — Câu có liên quan một phần, thiếu từ yêu cầu hoặc lỗi làm khó hiểu.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.'),
('EH-TOEIC-writing-2', 'Writing Part 2 · Phản hồi yêu cầu', 4, 'levels', '4 — Đáp ứng đầy đủ yêu cầu, thông tin rõ và tổ chức phù hợp.
3 — Đáp ứng phần lớn yêu cầu, có vài lỗi hoặc thiếu sót nhỏ.
2 — Đáp ứng một phần, thông tin hoặc cách diễn đạt còn hạn chế.
1 — Có rất ít nội dung đáp ứng, hoặc khó hiểu.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.'),
('EH-TOEIC-writing-3', 'Writing Part 3 · Viết bài luận', 5, 'levels', '5 — Quan điểm rõ, lập luận phát triển bằng lý do và ví dụ, tổ chức tốt.
4 — Đáp ứng yêu cầu và có lập luận, còn một số hạn chế nhỏ.
3 — Có luận điểm và lý do, nhưng phát triển hoặc tổ chức chưa đồng đều.
2 — Lập luận hạn chế, ít ví dụ hoặc nhiều lỗi ảnh hưởng đến ý nghĩa.
1 — Rất ít nội dung phù hợp hoặc khó hiểu.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.')
ON DUPLICATE KEY UPDATE set_code = criteria_sets.set_code;
SET @bo_doc = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-speaking-1');
INSERT INTO criteria (set_id, position, name, description, max_score)
SELECT @bo_doc, 1, 'Phát âm', '3 — Phát âm dễ hiểu, chỉ có sơ suất nhỏ.
2 — Nhìn chung dễ hiểu, còn một số chỗ phát âm chưa rõ.
1 — Chỉ hiểu được từng phần.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.', 3 WHERE @them_bo_doc;
INSERT INTO criteria (set_id, position, name, description, max_score)
SELECT @bo_doc, 2, 'Ngữ điệu và trọng âm', '3 — Ngắt nghỉ, nhấn giọng và cao độ phù hợp.
2 — Nhìn chung phù hợp, còn vài chỗ chưa tự nhiên.
1 — Nhấn giọng hoặc ngắt nghỉ khiến bài đọc khó theo dõi.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.', 3 WHERE @them_bo_doc;
COMMIT;
