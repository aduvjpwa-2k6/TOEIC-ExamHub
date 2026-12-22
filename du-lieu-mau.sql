-- Chỉ nhập một lần sau database.sql trong cơ sở dữ liệu học tập mới.
-- Ba tài khoản mẫu dùng cùng mật khẩu Toeic123!
SET NAMES utf8mb4;
START TRANSACTION;
SET @mat_khau = '$2y$10$lTs9tHeGdNyVEMHac0vKdeK1reU0FO/t6unAAp0tsyF1V/fR9HLia';
INSERT INTO users (id, username, password_hash, full_name, role, created_at) VALUES
(1,'admin',@mat_khau,'Quản trị hệ thống','admin',UTC_TIMESTAMP(3)),
(2,'giangvien',@mat_khau,'Nguyễn Minh Anh','lecturer',UTC_TIMESTAMP(3)),
(3,'thisinh',@mat_khau,'Trần Hoàng Nam','candidate',UTC_TIMESTAMP(3));

INSERT INTO question_groups (id, part_id, passage_text, audio_url, instruction) VALUES
(1,4,'','templates/uploads/huong-dan.wav','Listen to the announcement and answer the question.'),
(2,7,'Our library will be closed on Friday for repairs. Please return books at the west entrance.','','Read the notice.'),
(3,9,'Could we meet on Monday at 10 a.m. to review the budget?','','Reply to this email. Suggest another time and give a reason.'),
(4,15,'','','Give your opinion and explain it with an example.');
INSERT INTO questions (id, question_group_id, created_by, created_at, question_text, explanation) VALUES
(1,1,2,UTC_TIMESTAMP(3),'Which platform will the train leave from?','Thông báo có cụm from platform four.'),
(2,2,2,UTC_TIMESTAMP(3),'Why will the library be closed?','Cụm for repairs chỉ lý do đóng cửa.'),
(3,2,2,UTC_TIMESTAMP(3),'Where can readers return their books?','Thông báo hướng dẫn trả sách tại lối vào phía tây.'),
(4,3,2,UTC_TIMESTAMP(3),'Write your reply below.',''),
(5,4,2,UTC_TIMESTAMP(3),'Do you prefer working from home or in an office?','');
INSERT INTO question_options (question_id, option_text, is_correct) VALUES
(1,'A. Two',0),(1,'B. Four',1),(1,'C. Nine',0),(1,'D. Ten',0),
(2,'A. For repairs',1),(2,'B. For a holiday',0),(2,'C. For a meeting',0),
(3,'A. At the front desk',0),(3,'B. At a school',0),(3,'C. At the west entrance',1);

INSERT INTO criteria_sets (id, set_code, name, max_raw) VALUES (1,'EMAIL','Trả lời thư',5),(2,'OPINION','Trình bày ý kiến',4);
INSERT INTO criteria (set_id, position, name, description, max_score) VALUES
(1,1,'Nội dung','Đề xuất thời gian khác và nêu lý do.',3),
(1,2,'Ngôn ngữ','Câu rõ nghĩa và đúng ngữ pháp.',2);
INSERT INTO tests (id, title, created_by, created_at) VALUES (1,'Đề làm quen 5 câu',2,UTC_TIMESTAMP(3));
INSERT INTO test_skills (id, test_id, skill_id, position, limit_time) VALUES
(1,1,1,1,90),(2,1,2,2,120),(3,1,3,3,180),(4,1,4,4,120);
INSERT INTO test_sections (id, test_skill_id, part_id, position) VALUES (1,1,4,1),(2,2,7,1),(3,3,9,1),(4,4,15,1);
INSERT INTO test_groups (id, test_section_id, question_group_id, position) VALUES (1,1,1,1),(2,2,2,1),(3,3,3,1),(4,4,4,1);
INSERT INTO test_questions (id, group_id, question_id, position, criteria_set_id) VALUES
(1,1,1,1,NULL),(2,2,2,1,NULL),(3,2,3,2,NULL),(4,3,4,1,1),(5,4,5,1,2);

INSERT INTO exams (id, title, description, created_by, created_at)
VALUES (1,'Thi thử TOEIC bốn kỹ năng','Bài ngắn để làm quen với phòng thi.',2,UTC_TIMESTAMP(3));
INSERT INTO exam_sessions (id, exam_id, name, room, start_join_time, end_join_time, published_at)
VALUES (1,1,'Ca trải nghiệm','Trực tuyến',UTC_TIMESTAMP() - INTERVAL 1 MINUTE,UTC_TIMESTAMP() + INTERVAL 7 DAY,UTC_TIMESTAMP() - INTERVAL 2 MINUTE);
INSERT INTO session_tests (session_id, test_id) VALUES (1,1);
INSERT INTO session_candidates (session_id, candidate_id, exam_code) VALUES (1,3,'THU0001');
INSERT INTO exam_session_grader (exam_session_id, grader_id) VALUES (1,2);
COMMIT;
