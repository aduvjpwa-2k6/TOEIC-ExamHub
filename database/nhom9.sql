-- CSDL cho MySQL 8.0.16 trở lên hoặc MariaDB 10.4 trở lên.
-- Nhập tệp vào nhom9 chưa có bảng. Không xóa hoặc thay thế CSDL đang sử dụng.
-- Tài khoản test: admin, giangvien, thisinh. Mật khẩu test: 123456.
CREATE DATABASE IF NOT EXISTS nhom9 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE nhom9;
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `role` enum('admin','lecturer','candidate') NOT NULL DEFAULT 'candidate',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  CONSTRAINT `users_chk_1` CHECK ((`is_active` in (0,1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `skills` (
  `id` int NOT NULL AUTO_INCREMENT,
  `skill_code` enum('listening','reading','writing','speaking') NOT NULL,
  `skill_name` varchar(100) NOT NULL,
  `instruction` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `skill_code` (`skill_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `parts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `skill_id` int NOT NULL,
  `part_number` smallint unsigned NOT NULL,
  `instruction` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `skill_id` (`skill_id`,`part_number`),
  CONSTRAINT `parts_ibfk_1` FOREIGN KEY (`skill_id`) REFERENCES `skills` (`id`),
  CONSTRAINT `parts_chk_1` CHECK ((`part_number` between 1 and 7))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `question_groups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `part_id` int NOT NULL,
  `passage_text` text,
  `audio` varchar(2048) DEFAULT NULL,
  `image` varchar(2048) DEFAULT NULL,
  `instruction` text,
  PRIMARY KEY (`id`),
  KEY `part_id` (`part_id`),
  CONSTRAINT `question_groups_ibfk_1` FOREIGN KEY (`part_id`) REFERENCES `parts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `criteria_sets` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `set_code` varchar(64) NOT NULL,
  `name` varchar(150) NOT NULL,
  `max_raw` decimal(7,2) NOT NULL,
  `aggregation` enum('sum','average','levels') NOT NULL DEFAULT 'sum',
  `scoring_guide` text NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `set_code` (`set_code`),
  CONSTRAINT `criteria_sets_chk_1` CHECK ((`max_raw` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `questions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `question_group_id` bigint unsigned NOT NULL,
  `created_by` int NOT NULL,
  `created_at` datetime(3) NOT NULL,
  `question_text` text,
  `explanation` text,
  `edited_at` datetime(3) DEFAULT NULL,
  `criteria_set_id` bigint unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `question_group_id` (`question_group_id`),
  KEY `created_by` (`created_by`),
  KEY `fk_questions_default_criteria` (`criteria_set_id`),
  CONSTRAINT `fk_questions_default_criteria` FOREIGN KEY (`criteria_set_id`) REFERENCES `criteria_sets` (`id`),
  CONSTRAINT `questions_ibfk_1` FOREIGN KEY (`question_group_id`) REFERENCES `question_groups` (`id`),
  CONSTRAINT `questions_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `questions_chk_1` CHECK ((`edited_at` >= `created_at`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `question_options` (
  `question_id` int NOT NULL,
  `option_code` char(1) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `option_text` text,
  `is_correct` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`question_id`,`option_code`),
  CONSTRAINT `question_options_ibfk_1` FOREIGN KEY (`question_id`) REFERENCES `questions` (`id`),
  CONSTRAINT `question_options_chk_1` CHECK ((`option_code` in (_utf8mb4'A',_utf8mb4'B',_utf8mb4'C',_utf8mb4'D'))),
  CONSTRAINT `question_options_chk_2` CHECK ((`is_correct` in (0,1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `criteria` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `set_id` bigint unsigned NOT NULL,
  `position` smallint unsigned NOT NULL,
  `name` varchar(150) NOT NULL,
  `description` text,
  `max_score` decimal(7,2) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `set_id` (`set_id`,`position`),
  CONSTRAINT `criteria_ibfk_1` FOREIGN KEY (`set_id`) REFERENCES `criteria_sets` (`id`),
  CONSTRAINT `criteria_chk_1` CHECK ((`position` > 0)),
  CONSTRAINT `criteria_chk_2` CHECK ((`max_score` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `tests` (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL,
  `created_by` int NOT NULL,
  `created_at` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `tests_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `test_skills` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `test_id` int NOT NULL,
  `skill_id` int NOT NULL,
  `position` smallint unsigned NOT NULL,
  `limit_time` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `test_id` (`test_id`,`skill_id`),
  UNIQUE KEY `test_id_2` (`test_id`,`position`),
  KEY `skill_id` (`skill_id`),
  CONSTRAINT `test_skills_ibfk_1` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`),
  CONSTRAINT `test_skills_ibfk_2` FOREIGN KEY (`skill_id`) REFERENCES `skills` (`id`),
  CONSTRAINT `test_skills_chk_1` CHECK ((`position` > 0)),
  CONSTRAINT `test_skills_chk_2` CHECK ((`limit_time` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `test_sections` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `test_skill_id` bigint unsigned NOT NULL,
  `part_id` int NOT NULL,
  `position` smallint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `test_skill_id` (`test_skill_id`,`part_id`),
  UNIQUE KEY `test_skill_id_2` (`test_skill_id`,`position`),
  KEY `part_id` (`part_id`),
  CONSTRAINT `test_sections_ibfk_1` FOREIGN KEY (`test_skill_id`) REFERENCES `test_skills` (`id`),
  CONSTRAINT `test_sections_ibfk_2` FOREIGN KEY (`part_id`) REFERENCES `parts` (`id`),
  CONSTRAINT `test_sections_chk_1` CHECK ((`position` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `test_groups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `test_section_id` bigint unsigned NOT NULL,
  `question_group_id` bigint unsigned NOT NULL,
  `position` smallint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `test_section_id` (`test_section_id`,`position`),
  KEY `question_group_id` (`question_group_id`),
  CONSTRAINT `test_groups_ibfk_1` FOREIGN KEY (`test_section_id`) REFERENCES `test_sections` (`id`),
  CONSTRAINT `test_groups_ibfk_2` FOREIGN KEY (`question_group_id`) REFERENCES `question_groups` (`id`),
  CONSTRAINT `test_groups_chk_1` CHECK ((`position` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `test_questions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `group_id` bigint unsigned NOT NULL,
  `question_id` int NOT NULL,
  `position` smallint unsigned NOT NULL,
  `criteria_set_id` bigint unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `group_id` (`group_id`,`question_id`),
  UNIQUE KEY `group_id_2` (`group_id`,`position`),
  KEY `question_id` (`question_id`),
  KEY `criteria_set_id` (`criteria_set_id`),
  CONSTRAINT `test_questions_ibfk_1` FOREIGN KEY (`group_id`) REFERENCES `test_groups` (`id`),
  CONSTRAINT `test_questions_ibfk_2` FOREIGN KEY (`question_id`) REFERENCES `questions` (`id`),
  CONSTRAINT `test_questions_ibfk_3` FOREIGN KEY (`criteria_set_id`) REFERENCES `criteria_sets` (`id`),
  CONSTRAINT `test_questions_chk_1` CHECK ((`position` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `exams` (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL,
  `description` text,
  `created_by` int NOT NULL,
  `created_at` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `exams_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `exam_sessions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `exam_id` int NOT NULL,
  `name` varchar(150) NOT NULL,
  `room` varchar(50) DEFAULT NULL,
  `start_join_time` datetime(3) NOT NULL,
  `end_join_time` datetime(3) NOT NULL,
  `published_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `exam_id` (`exam_id`),
  CONSTRAINT `exam_sessions_ibfk_1` FOREIGN KEY (`exam_id`) REFERENCES `exams` (`id`),
  CONSTRAINT `exam_sessions_chk_1` CHECK ((`end_join_time` > `start_join_time`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `exam_session_grader` (
  `exam_session_id` int NOT NULL,
  `grader_id` int NOT NULL,
  PRIMARY KEY (`exam_session_id`,`grader_id`),
  KEY `grader_id` (`grader_id`),
  CONSTRAINT `exam_session_grader_ibfk_1` FOREIGN KEY (`exam_session_id`) REFERENCES `exam_sessions` (`id`),
  CONSTRAINT `exam_session_grader_ibfk_2` FOREIGN KEY (`grader_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `session_tests` (
  `id` int NOT NULL AUTO_INCREMENT,
  `session_id` int NOT NULL,
  `test_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `session_id` (`session_id`,`test_id`),
  KEY `test_id` (`test_id`),
  CONSTRAINT `session_tests_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `exam_sessions` (`id`),
  CONSTRAINT `session_tests_ibfk_2` FOREIGN KEY (`test_id`) REFERENCES `tests` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `session_candidates` (
  `id` int NOT NULL AUTO_INCREMENT,
  `session_id` int NOT NULL,
  `candidate_id` int NOT NULL,
  `exam_code` varchar(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `exam_code` (`exam_code`),
  UNIQUE KEY `session_id` (`session_id`,`candidate_id`),
  KEY `candidate_id` (`candidate_id`),
  CONSTRAINT `session_candidates_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `exam_sessions` (`id`),
  CONSTRAINT `session_candidates_ibfk_2` FOREIGN KEY (`candidate_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `submissions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `session_candidate_id` int NOT NULL,
  `session_test_id` int NOT NULL,
  `status` enum('in_progress','submitted','expired') NOT NULL DEFAULT 'in_progress',
  `started_at` datetime(3) NOT NULL,
  `deadline_at` datetime(3) DEFAULT NULL,
  `submitted_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `session_candidate_id` (`session_candidate_id`),
  KEY `session_test_id` (`session_test_id`),
  CONSTRAINT `submissions_ibfk_1` FOREIGN KEY (`session_candidate_id`) REFERENCES `session_candidates` (`id`),
  CONSTRAINT `submissions_ibfk_2` FOREIGN KEY (`session_test_id`) REFERENCES `session_tests` (`id`),
  CONSTRAINT `submissions_chk_1` CHECK ((`deadline_at` >= `started_at`)),
  CONSTRAINT `submissions_chk_2` CHECK ((`submitted_at` >= `started_at`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `submission_skills` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `submission_id` int NOT NULL,
  `skill_id` bigint unsigned NOT NULL,
  `status` enum('pending','active','complete','expired') NOT NULL DEFAULT 'pending',
  `started_at` datetime(3) DEFAULT NULL,
  `deadline_at` datetime(3) DEFAULT NULL,
  `ended_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `submission_id` (`submission_id`,`skill_id`),
  KEY `skill_id` (`skill_id`),
  CONSTRAINT `submission_skills_ibfk_1` FOREIGN KEY (`submission_id`) REFERENCES `submissions` (`id`),
  CONSTRAINT `submission_skills_ibfk_2` FOREIGN KEY (`skill_id`) REFERENCES `test_skills` (`id`),
  CONSTRAINT `submission_skills_chk_1` CHECK ((`deadline_at` >= `started_at`)),
  CONSTRAINT `submission_skills_chk_2` CHECK ((`ended_at` >= `started_at`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `submission_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `submission_id` int NOT NULL,
  `test_question_id` bigint unsigned NOT NULL,
  `display_position` smallint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `submission_id` (`submission_id`,`test_question_id`),
  UNIQUE KEY `submission_id_2` (`submission_id`,`display_position`),
  KEY `test_question_id` (`test_question_id`),
  CONSTRAINT `submission_items_ibfk_1` FOREIGN KEY (`submission_id`) REFERENCES `submissions` (`id`),
  CONSTRAINT `submission_items_ibfk_2` FOREIGN KEY (`test_question_id`) REFERENCES `test_questions` (`id`),
  CONSTRAINT `submission_items_chk_1` CHECK ((`display_position` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `answers` (
  `id` int NOT NULL AUTO_INCREMENT,
  `submission_item_id` bigint unsigned NOT NULL,
  `chosen_option` char(1) DEFAULT NULL,
  `text_answer` text,
  `audio` mediumblob COMMENT 'Nội dung nhị phân WebM của câu trả lời phần Nói',
  `updated_at` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `submission_item_id` (`submission_item_id`),
  CONSTRAINT `answers_ibfk_1` FOREIGN KEY (`submission_item_id`) REFERENCES `submission_items` (`id`),
  CONSTRAINT `answers_chk_1` CHECK ((`chosen_option` in (_utf8mb4'A',_utf8mb4'B',_utf8mb4'C',_utf8mb4'D')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `attempt_item_grades` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `submission_item_id` bigint unsigned NOT NULL,
  `criteria_set_id` bigint unsigned NOT NULL,
  `grader_id` int NOT NULL,
  `raw_score` decimal(7,2) NOT NULL,
  `comment` text,
  `graded_at` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `submission_item_id` (`submission_item_id`),
  KEY `criteria_set_id` (`criteria_set_id`),
  KEY `grader_id` (`grader_id`),
  CONSTRAINT `attempt_item_grades_ibfk_1` FOREIGN KEY (`submission_item_id`) REFERENCES `submission_items` (`id`),
  CONSTRAINT `attempt_item_grades_ibfk_2` FOREIGN KEY (`criteria_set_id`) REFERENCES `criteria_sets` (`id`),
  CONSTRAINT `attempt_item_grades_ibfk_3` FOREIGN KEY (`grader_id`) REFERENCES `users` (`id`),
  CONSTRAINT `attempt_item_grades_chk_1` CHECK ((`raw_score` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `grade_details` (
  `item_grade_id` bigint unsigned NOT NULL,
  `criterion_id` bigint unsigned NOT NULL,
  `score` decimal(7,2) NOT NULL,
  `comment` text,
  PRIMARY KEY (`item_grade_id`,`criterion_id`),
  KEY `criterion_id` (`criterion_id`),
  CONSTRAINT `grade_details_ibfk_1` FOREIGN KEY (`item_grade_id`) REFERENCES `attempt_item_grades` (`id`),
  CONSTRAINT `grade_details_ibfk_2` FOREIGN KEY (`criterion_id`) REFERENCES `criteria` (`id`),
  CONSTRAINT `grade_details_chk_1` CHECK ((`score` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `grades` (
  `id` int NOT NULL AUTO_INCREMENT,
  `submission_id` int NOT NULL,
  `skill` int NOT NULL,
  `status` enum('pending','final') NOT NULL DEFAULT 'pending',
  `raw_score` decimal(8,2) DEFAULT NULL,
  `max_score` decimal(8,2) DEFAULT NULL,
  `raw_score_scaled` decimal(8,2) DEFAULT NULL,
  `max_score_scaled` decimal(8,2) DEFAULT NULL,
  `grader_id` int DEFAULT NULL,
  `comment` text,
  `graded_at` datetime(3) DEFAULT NULL,
  `published_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `submission_id` (`submission_id`,`skill`),
  KEY `skill` (`skill`),
  KEY `grader_id` (`grader_id`),
  CONSTRAINT `grades_ibfk_1` FOREIGN KEY (`submission_id`) REFERENCES `submissions` (`id`),
  CONSTRAINT `grades_ibfk_2` FOREIGN KEY (`skill`) REFERENCES `skills` (`id`),
  CONSTRAINT `grades_ibfk_3` FOREIGN KEY (`grader_id`) REFERENCES `users` (`id`),
  CONSTRAINT `grades_chk_1` CHECK ((`max_score` > 0)),
  CONSTRAINT `grades_chk_2` CHECK ((`max_score_scaled` > 0)),
  CONSTRAINT `grades_chk_3` CHECK (((`raw_score` >= 0) and (`raw_score` <= `max_score`))),
  CONSTRAINT `grades_chk_4` CHECK (((`raw_score_scaled` >= 0) and (`raw_score_scaled` <= `max_score_scaled`))),
  CONSTRAINT `grades_chk_5` CHECK ((`published_at` >= `graded_at`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO skills (skill_code, skill_name) VALUES
('listening','Nghe'), ('reading','Đọc'), ('writing','Viết'), ('speaking','Nói');
INSERT INTO parts (skill_id, part_number, instruction) VALUES
(1,1,'Mô tả tranh'), (1,2,'Hỏi đáp'), (1,3,'Hội thoại'), (1,4,'Bài nói ngắn'),
(2,5,'Hoàn thành câu'), (2,6,'Hoàn thành đoạn'), (2,7,'Đọc hiểu'),
(3,1,'Viết câu theo tranh'), (3,2,'Phản hồi email'), (3,3,'Viết luận'),
(4,1,'Đọc thành tiếng'), (4,2,'Mô tả tranh'), (4,3,'Trả lời câu hỏi'),
(4,4,'Dùng thông tin cho sẵn'), (4,5,'Nêu quan điểm');

-- Ba tài khoản dành riêng cho CSDL test.
START TRANSACTION;
INSERT INTO users (id, username, password_hash, full_name, role, created_at) VALUES
(1,'admin','$2y$10$LETBC1kRo7XeRUiOk7Fio.IlHflLKo8eyisKCLnQEjcI8Bi2RNxoC','Quản trị hệ thống','admin',UTC_TIMESTAMP(3)),
(2,'giangvien','$2y$10$iNncrMC.1O.IRjyWqz0oludtojUfBrn645gOO0LFe9K7PhI.Wvx0O','Nguyễn Minh Anh','lecturer',UTC_TIMESTAMP(3)),
(3,'thisinh','$2y$10$afOJapmR5yYN42PTVyDb2.UEo9wmYN1WQ3aUn5ne9zutJtN.RUYfe','Trần Hoàng Nam','candidate',UTC_TIMESTAMP(3));

-- Câu hỏi Nói và Viết dùng lại trong đề bốn kỹ năng.
SET @gv = (SELECT id FROM users WHERE username='giangvien' AND role='lecturer');
INSERT INTO tests(title,created_by,created_at) VALUES ('Bộ mẫu Nói và Viết · 19 câu',@gv,UTC_TIMESTAMP(3));
SET @de = LAST_INSERT_ID();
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
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.');
SET @bo_doc = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-speaking-1');
INSERT INTO criteria (set_id, position, name, description, max_score) VALUES
(@bo_doc, 1, 'Phát âm', '3 — Phát âm dễ hiểu, chỉ có sơ suất nhỏ.
2 — Nhìn chung dễ hiểu, còn một số chỗ phát âm chưa rõ.
1 — Chỉ hiểu được từng phần.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.', 3),
(@bo_doc, 2, 'Ngữ điệu và trọng âm', '3 — Ngắt nghỉ, nhấn giọng và cao độ phù hợp.
2 — Nhìn chung phù hợp, còn vài chỗ chưa tự nhiên.
1 — Nhấn giọng hoặc ngắt nghỉ khiến bài đọc khó theo dõi.
0 — Bỏ trống, lạc đề hoặc không dùng tiếng Anh.', 3);
SET @bo_speaking_1 = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-speaking-1');
SET @bo_speaking_2 = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-speaking-2');
SET @bo_speaking_3 = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-speaking-3');
SET @bo_speaking_4 = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-speaking-4');
SET @bo_speaking_5 = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-speaking-5');
SET @bo_writing_1 = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-writing-1');
SET @bo_writing_2 = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-writing-2');
SET @bo_writing_3 = (SELECT id FROM criteria_sets WHERE set_code='EH-TOEIC-writing-3');
INSERT INTO test_skills(test_id,skill_id,position,limit_time) VALUES (@de,4,3,1200);
SET @kn = LAST_INSERT_ID();

-- Part ID 11
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,11,11);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (11,'Read the text aloud as clearly as possible.','Good morning, and welcome to the Riverside Hotel. Breakfast is served each morning from six to ten in the dining room. If you need a taxi to the airport, please speak to a member of our reception team the evening before you travel.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,104);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Read the passage aloud.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_speaking_1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (11,'Read the text aloud as clearly as possible.','Thank you for calling Green Valley Books. Our store is open daily until eight in the evening. To ask about an order, press one. To speak to a member of our events team, please press two.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,105);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Read the passage aloud.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_speaking_1);

-- Part ID 12
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,12,12);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (12,'Describe what you see in the picture in as much detail as you can.','','templates/uploads/mau/photo-09.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,106);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Describe the picture.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_speaking_2);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (12,'Describe what you see in the picture in as much detail as you can.','','templates/uploads/mau/photo-14.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,107);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Describe the picture.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_speaking_2);

-- Part ID 13
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,13,13);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (13,'Imagine that you are taking part in a survey about commuting.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,108);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How do you usually get to work or school?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_speaking_3);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How long does the trip take, and what do you do during it?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,@bo_speaking_3);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What change would improve travel in your area? Give a reason.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,@bo_speaking_3);

-- Part ID 14
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,14,14);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (14,'Use the schedule to answer the caller’s questions.','Design Forum  /  June 14
Harbor Conference Center · Hall B

09:00     Welcome and registration
09:30     Keynote · Kim Lee
11:00     Product design · Alan Park
12:00     Lunch
13:30     Team planning · Sue Tran
15:00     Design review · Ben West
16:00     Closing remarks',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,109);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where will the event take place and when does it begin?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_speaking_4);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'I heard lunch starts at eleven. Is that correct?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,@bo_speaking_4);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please tell me about both afternoon sessions.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,@bo_speaking_4);

-- Part ID 15
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,15,15);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (15,'State your opinion and support it with specific reasons and examples.','Consider your daily routine, the needs of your team and the time you spend traveling.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,110);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Would you prefer flexible working hours or a fixed daily schedule? Why?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_speaking_5);
INSERT INTO test_skills(test_id,skill_id,position,limit_time) VALUES (@de,3,4,3600);
SET @kn = LAST_INSERT_ID();

-- Part ID 8
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,8,8);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-07.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,111);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'chair / near','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_writing_1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-12.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,112);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'map / on','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_writing_1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-11.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,113);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'table / arrange','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_writing_1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-01.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,114);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'office / glass','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_writing_1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-13.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,115);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'buildings / city','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_writing_1);

-- Part ID 9
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,9,9);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (9,'Read the email and write a reply. You have 10 minutes.','From: Sara Green
To: Project team
Subject: Budget review

Hi,

Could we meet at 10 a.m. on Monday to review next quarter’s budget? Let me know if you need to change the meeting time.

Thanks,
Sara',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,116);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Suggest two alternative times and explain why you cannot attend.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_writing_2);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (9,'Read the email and write a reply. You have 10 minutes.','From: Andy Liu
To: Volunteers
Subject: Community book fair

Dear volunteers,

We are planning a book fair next month. Please send me any questions or ideas you have before we choose the final arrangements.

Regards,
Andy',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,117);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Ask two questions about the event and offer one suggestion.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_writing_2);

-- Part ID 10
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,10,10);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (10,'Write an essay. Support your opinion with reasons and examples. Aim for at least 300 words.','Some employers pay for professional training courses, while others give employees extra time to study independently. Which approach is more helpful for developing new skills?',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,118);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which approach do you prefer, and why?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo_writing_3);

-- Bộ chấm của câu trong đề mẫu cũng là gợi ý khi chọn câu từ ngân hàng.
UPDATE questions q JOIN test_questions tq ON tq.question_id = q.id
SET q.criteria_set_id = tq.criteria_set_id
WHERE tq.criteria_set_id IS NOT NULL;

-- Bộ mẫu là lựa chọn mặc định của các câu demo, độc lập với bảng Part.
UPDATE questions q JOIN test_questions tq ON tq.question_id = q.id
SET q.criteria_set_id = tq.criteria_set_id
WHERE tq.criteria_set_id IS NOT NULL AND q.criteria_set_id IS NULL;
COMMIT;

-- Bổ sung bộ tư liệu TOEIC Test 01 vào nhom9. Chạy một lần.
-- Nguồn đối soát nằm trong docs/toeic-test-01-du-lieu.json.
-- Dùng hai bản đề Test 01 và 19 câu Nói–Viết để dựng bộ dữ liệu mẫu.
USE nhom9;
SET NAMES utf8mb4;
SET time_zone = '+00:00';

SET @test01_teacher = (SELECT id FROM users WHERE username='giangvien' AND role='lecturer');
SET @test01_candidate = (SELECT id FROM users WHERE username='thisinh' AND role='candidate');
SET @test01_base = (
    SELECT id FROM tests
    WHERE created_by=@test01_teacher AND title IN ('Bộ mẫu Nói và Viết · 19 câu','ExamHub · Practice 01 · 219 câu')
    ORDER BY (title='Bộ mẫu Nói và Viết · 19 câu') DESC, id LIMIT 1
);
CREATE TEMPORARY TABLE toeic_test01_preflight (can_import TINYINT NOT NULL CHECK (can_import = 1));
INSERT INTO toeic_test01_preflight (can_import) SELECT IF(
    @test01_teacher IS NOT NULL AND @test01_candidate IS NOT NULL AND @test01_base IS NOT NULL
    AND NOT EXISTS (SELECT 1 FROM tests WHERE title IN ('TOEIC Test 01 · Nghe và Đọc · 200 câu','TOEIC Test 01 · Bốn kỹ năng · 219 câu'))
    AND NOT EXISTS (SELECT 1 FROM exams WHERE title='TOEIC Test 01 · Tư liệu mới')
    AND 19 = (SELECT COUNT(*) FROM test_questions tq JOIN test_groups g ON g.id=tq.group_id
        JOIN test_sections p ON p.id=g.test_section_id JOIN test_skills sk ON sk.id=p.test_skill_id
        WHERE sk.test_id=@test01_base AND sk.skill_id IN (3,4)), 1, 0);
DROP TEMPORARY TABLE toeic_test01_preflight;

START TRANSACTION;
INSERT INTO tests (title, created_by, created_at) VALUES ('TOEIC Test 01 · Nghe và Đọc · 200 câu', @test01_teacher, UTC_TIMESTAMP(3));
SET @test01_lr = LAST_INSERT_ID();
-- Chừa thời gian thao tác chuyển đoạn cho chế độ luyện tập phát từng tệp.
INSERT INTO test_skills (test_id, skill_id, position, limit_time) VALUES (@test01_lr,1,1,3000);
SET @test01_listening = LAST_INSERT_ID();
INSERT INTO test_skills (test_id, skill_id, position, limit_time) VALUES (@test01_lr,2,2,4500);
SET @test01_reading = LAST_INSERT_ID();

-- Part 1
INSERT INTO test_sections (test_skill_id,part_id,position) VALUES (@test01_listening,1,1);
SET @test01_section=LAST_INSERT_ID();

-- p1-001, LC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (1, 'Look at the photograph. Listen to the four statements and choose the best description.', NULL, 'templates/uploads/mau/test-01-lr/p1-001.jpg', 'templates/uploads/mau/test-01-lr/p1-001.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,1);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Which statement best describes the photograph?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,1);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0),(@test01_question,'D',NULL,0);


-- p1-002, LC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (1, 'Look at the photograph. Listen to the four statements and choose the best description.', NULL, 'templates/uploads/mau/test-01-lr/p1-002.jpg', 'templates/uploads/mau/test-01-lr/p1-002.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,2);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Which statement best describes the photograph?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,2);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0),(@test01_question,'D',NULL,0);


-- p1-003, LC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (1, 'Look at the photograph. Listen to the four statements and choose the best description.', NULL, 'templates/uploads/mau/test-01-lr/p1-003.jpg', 'templates/uploads/mau/test-01-lr/p1-003.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,3);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Which statement best describes the photograph?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,3);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1),(@test01_question,'D',NULL,0);


-- p1-004, LC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (1, 'Look at the photograph. Listen to the four statements and choose the best description.', NULL, 'templates/uploads/mau/test-01-lr/p1-004.jpg', 'templates/uploads/mau/test-01-lr/p1-004.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,4);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Which statement best describes the photograph?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,4);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1),(@test01_question,'D',NULL,0);


-- p1-005, LC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (1, 'Look at the photograph. Listen to the four statements and choose the best description.', NULL, 'templates/uploads/mau/test-01-lr/p1-005.jpg', 'templates/uploads/mau/test-01-lr/p1-005.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,5);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Which statement best describes the photograph?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,5);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0),(@test01_question,'D',NULL,1);


-- p1-006, LC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (1, 'Look at the photograph. Listen to the four statements and choose the best description.', NULL, 'templates/uploads/mau/test-01-lr/p1-006.jpg', 'templates/uploads/mau/test-01-lr/p1-006.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,6);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Which statement best describes the photograph?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,6);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0),(@test01_question,'D',NULL,0);


-- Part 2
INSERT INTO test_sections (test_skill_id,part_id,position) VALUES (@test01_listening,2,2);
SET @test01_section=LAST_INSERT_ID();

-- p2-007, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-007.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,7);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,7);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0);


-- p2-008, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-008.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,8);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,8);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0);


-- p2-009, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-009.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,9);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,9);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0);


-- p2-010, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-010.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,10);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,10);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1);


-- p2-011, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-011.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,11);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,11);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0);


-- p2-012, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-012.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,12);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,12);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0);


-- p2-013, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-013.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,13);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,13);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0);


-- p2-014, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-014.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,14);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,14);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1);


-- p2-015, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-015.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,15);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,15);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1);


-- p2-016, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-016.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,16);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,16);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0);


-- p2-017, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-017.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,17);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,17);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1);


-- p2-018, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-018.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,18);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,18);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0);


-- p2-019, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-019.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,19);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,19);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0);


-- p2-020, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-020.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,20);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,20);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0);


-- p2-021, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-021.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,21);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,21);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0);


-- p2-022, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-022.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,22);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,22);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1);


-- p2-023, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-023.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,23);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,23);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0);


-- p2-024, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-024.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,24);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,24);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0);


-- p2-025, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-025.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,25);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,25);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1);


-- p2-026, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-026.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,26);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,26);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,1),(@test01_question,'C',NULL,0);


-- p2-027, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-027.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,27);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,27);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0);


-- p2-028, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-028.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,28);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,28);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0);


-- p2-029, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-029.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,29);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,29);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1);


-- p2-030, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-030.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,30);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,30);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,0),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,1);


-- p2-031, LC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (2, 'Listen to the question or statement and choose the best response.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p2-031.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,31);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Select the best response.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,31);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A',NULL,1),(@test01_question,'B',NULL,0),(@test01_question,'C',NULL,0);


-- Part 3
INSERT INTO test_sections (test_skill_id,part_id,position) VALUES (@test01_listening,3,3);
SET @test01_section=LAST_INSERT_ID();

-- p3-032-034, LC-TEST 1.pdf / 5
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-032-034.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,32);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What product are the speakers discussing?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,32);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A laundry detergent',1),(@test01_question,'B','A hand cream',0),(@test01_question,'C','A hair care item',0),(@test01_question,'D','A household cleaner',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What do product testers like about the product?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,33);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','It is inexpensive.',0),(@test01_question,'B','It has attractive packaging.',0),(@test01_question,'C','It is environmentally friendly',0),(@test01_question,'D','It has a pleasant smell.',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What will the man''s team work on?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,34);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','User instructions',0),(@test01_question,'B','Sales projections',0),(@test01_question,'C','A marketing campaign',0),(@test01_question,'D','A product formula',1);


-- p3-035-037, LC-TEST 1.pdf / 5
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-035-037.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,35);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why is the woman moving out of her apartment?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,35);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','She wants to raise a pet.',0),(@test01_question,'B','She can no longer afford it.',1),(@test01_question,'C','She is tired of her commute.',0),(@test01_question,'D','She prefers to live in a quieter area.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the man remind the woman to do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,36);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Cancel her utility services',0),(@test01_question,'B','Repair damage to the apartment',1),(@test01_question,'C','Return a set of keys to him',0),(@test01_question,'D','Have her mail forwarded',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What will the speakers do next?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,37);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Reserve an elevator',1),(@test01_question,'B','Examine a lease',0),(@test01_question,'C','Walk through a lobby',0),(@test01_question,'D','Arrange an inspection',0);


-- p3-038-040, LC-TEST 1.pdf / 5
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-038-040.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,38);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What are the speakers mainly discussing?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,38);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Filling some job openings',0),(@test01_question,'B','Organizing a sales event',0),(@test01_question,'C','Solving a parking shortage',0),(@test01_question,'D','Spending a budget surplus',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the woman like about a suggestion?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,39);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','It will reduce an expense.',1),(@test01_question,'B','It will generate good publicity.',0),(@test01_question,'C','It can be implemented quickly.',0),(@test01_question,'D','It has not been tried before.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does Ted say he will do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,40);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Visit some potential sites',0),(@test01_question,'B','Create a short questionnaire',0),(@test01_question,'C','Contact some technology suppliers',1),(@test01_question,'D','Revise a project timeline',0);


-- p3-041-043, LC-TEST 1.pdf / 5
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-041-043.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,41);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Where does the man work?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,41);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','At a hair salon',1),(@test01_question,'B','At a coffee shop',0),(@test01_question,'C','At a public library',0),(@test01_question,'D','At a paint store',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What problem does the man discuss?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,42);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','An appliance is noisy.',0),(@test01_question,'B','A Wi-Fi connection is weak.',0),(@test01_question,'C','Some seating is uncomfortable.',0),(@test01_question,'D','Some lighting is inadequate.',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the woman ask the man to do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,43);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Provide a receipt',0),(@test01_question,'B','Wait for a manager',0),(@test01_question,'C','Look at some samples',1),(@test01_question,'D','Make a video recording',0);


-- p3-044-046, LC-TEST 1.pdf / 6
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-044-046.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,44);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What event is the woman most likely preparing for?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,44);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A store opening',0),(@test01_question,'B','A fitness class',1),(@test01_question,'C','A sports competition',0),(@test01_question,'D','A musical performance',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What problem does the woman mention?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,45);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Some equipment is malfunctioning.',1),(@test01_question,'B','Heavy rain is predicted.',0),(@test01_question,'C','A volunteer did not show up.',0),(@test01_question,'D','A sign-up sheet cannot be found.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'How will the man help the woman?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,46);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','By changing the venue',0),(@test01_question,'B','By setting up some furniture',0),(@test01_question,'C','By printing a document',0),(@test01_question,'D','By borrowing an item',1);


-- p3-047-049, LC-TEST 1.pdf / 6
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-047-049.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,47);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What are the speakers discussing?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,47);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Manufacturing new types of goods',0),(@test01_question,'B','Mining some metals from the ground',0),(@test01_question,'C','Outsourcing the design of some equipment',0),(@test01_question,'D','Treating metal components with heat',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the man imply when he says, "We''ve been relying on other companies for decades"?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,48);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','He thinks a procedure is out of date.',0),(@test01_question,'B','He is proud of some business partnerships.',0),(@test01_question,'C','He is frustrated about an expense.',0),(@test01_question,'D','He is uncertain about making a change.',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the woman offer to do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,49);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Lead a pilot project',1),(@test01_question,'B','Draft an announcement',0),(@test01_question,'C','Research competitors'' practices',0),(@test01_question,'D','Take a training course',0);


-- p3-050-052, LC-TEST 1.pdf / 6
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-050-052.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,50);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What most likely is the man''s job?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,50);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Carpet installer',0),(@test01_question,'B','Security consultant',0),(@test01_question,'C','Cleaner',0),(@test01_question,'D','Plumber',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the woman say about the office?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,51);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','It has a unique layout.',0),(@test01_question,'B','It will be shown to potential buyers.',0),(@test01_question,'C','It will be closed until a problem is resolved.',1),(@test01_question,'D','It is frequently visited by members of the public.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What will the man probably do next?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,52);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Look at his calendar',0),(@test01_question,'B','Return to his vehicle',1),(@test01_question,'C','Prepare a document',0),(@test01_question,'D','Call a colleague',0);


-- p3-053-055, LC-TEST 1.pdf / 6
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-053-055.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,53);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Who most likely is the man?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,53);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A bank loan officer',0),(@test01_question,'B','A sales representative',1),(@test01_question,'C','A government official',0),(@test01_question,'D','An auto mechanic',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What information does the man ask for?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,54);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A spending limit',0),(@test01_question,'B','A business location',0),(@test01_question,'C','Vehicle specifications',1),(@test01_question,'D','Work histories',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the man recommend doing?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,55);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Reviewing some regulations',1),(@test01_question,'B','Completing an application',0),(@test01_question,'C','Making an appointment',0),(@test01_question,'D','Considering leasing options',0);


-- p3-056-058, LC-TEST 1.pdf / 7
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-056-058.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,56);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is the conversation mostly about?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,56);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Improving employee benefits',0),(@test01_question,'B','Extending a facility''s operating hours',0),(@test01_question,'C','Negotiating a vendor agreement',1),(@test01_question,'D','Investing in new machinery',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Who most likely is the woman?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,57);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A financial analyst',1),(@test01_question,'B','An engineer',0),(@test01_question,'C','A company lawyer',0),(@test01_question,'D','A factory supervisor',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the speakers'' company manufacture?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,58);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Aircraft parts',0),(@test01_question,'B','Household furniture',0),(@test01_question,'C','Cooking appliances',1),(@test01_question,'D','Medical devices',0);


-- p3-059-061, LC-TEST 1.pdf / 7
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p3-059-061.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,59);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why is the woman meeting with the man?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,59);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To inspect a restaurant',0),(@test01_question,'B','To conduct an interview',1),(@test01_question,'C','To discuss a potential deal',0),(@test01_question,'D','To make plans for a dinner',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Who will the woman be introduced to?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,60);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A frequent customer',0),(@test01_question,'B','A food critic',0),(@test01_question,'C','A business owner',1),(@test01_question,'D','A catering manager',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why does the woman say, "I have to get back to my office by eleven-thirty"?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,61);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To justify a cost',0),(@test01_question,'B','To ask for some assistance',0),(@test01_question,'C','To give a deadline for a decision',0),(@test01_question,'D','To refuse an invitation',1);


-- p3-062-064, LC-TEST 1.pdf / 7
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, 'templates/uploads/mau/test-01-lr/p3-062-064.jpg', 'templates/uploads/mau/test-01-lr/p3-062-064.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,62);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why is the woman calling?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,62);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To inquire about returning some items',0),(@test01_question,'B','To place another order',0),(@test01_question,'C','To complain about a price increase',0),(@test01_question,'D','To report that a shipment is incomplete',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Look at the graphic. What is the item code for the product being discussed?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,63);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','N-90',0),(@test01_question,'B','V-34',0),(@test01_question,'C','B-15',0),(@test01_question,'D','K-78',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What will the man most likely do next?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,64);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Open a software program',1),(@test01_question,'B','Speak with a coworker',0),(@test01_question,'C','Look for some paperwork',0),(@test01_question,'D','Give the woman a phone number',0);


-- p3-065-067, LC-TEST 1.pdf / 8
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, 'templates/uploads/mau/test-01-lr/p3-065-067.jpg', 'templates/uploads/mau/test-01-lr/p3-065-067.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,65);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Look at the graphic. Which session did the woman lead?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,65);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Company Values Discussion',0),(@test01_question,'B','Industry Trends Seminar',0),(@test01_question,'C','Teambuilding Activity',1),(@test01_question,'D','Goal-setting Exercise',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What complaint did participants have about the company retreat?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,66);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The food was not good.',0),(@test01_question,'B','The location was too far away.',0),(@test01_question,'C','There was not enough free time.',1),(@test01_question,'D','Some of the sessions were boring.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is the company considering doing for next year''s retreat?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,67);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Changing the event site',0),(@test01_question,'B','Increasing the budget',1),(@test01_question,'C','Hiring a guest speaker',0),(@test01_question,'D','Making attendance optional',0);


-- p3-068-070, LC-TEST 1.pdf / 8
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (3, 'Listen to the conversation and answer the three questions.', NULL, 'templates/uploads/mau/test-01-lr/p3-068-070.jpg', 'templates/uploads/mau/test-01-lr/p3-068-070.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,68);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What kind of business is the man starting?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,68);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','An accounting firm',1),(@test01_question,'B','A software company',0),(@test01_question,'C','A medical practice',0),(@test01_question,'D','A graphic design studio',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Look at the graphic. Which office will the man see?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,69);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Office 1A',0),(@test01_question,'B','Office 1B',1),(@test01_question,'C','Office 1C',0),(@test01_question,'D','Office 1D',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is the man concerned about?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,70);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Dealing with noise',0),(@test01_question,'B','Maintaining privacy',0),(@test01_question,'C','Sharing resources',1),(@test01_question,'D','Breaking a contract',0);


-- Part 4
INSERT INTO test_sections (test_skill_id,part_id,position) VALUES (@test01_listening,4,4);
SET @test01_section=LAST_INSERT_ID();

-- p4-071-073, LC-TEST 1.pdf / 9
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p4-071-073.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,71);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why is the speaker calling?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,71);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To resolve a client complaint',0),(@test01_question,'B','To discuss redistributing workloads',1),(@test01_question,'C','To recommend allowing remote work',0),(@test01_question,'D','To request help with an assignment',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What problem does the speaker mention about some managers?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,72);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','They are rarely in the office.',0),(@test01_question,'B','They do not check e-mail frequently.',0),(@test01_question,'C','They prefer to handle a task in person.',1),(@test01_question,'D','They do not have support staff.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why should the listener return the call?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,73);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To explain a choice',0),(@test01_question,'B','To plan a meeting',0),(@test01_question,'C','To confirm receipt of a form',0),(@test01_question,'D','To give feedback on some ideas',1);


-- p4-074-076, LC-TEST 1.pdf / 9
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p4-074-076.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,74);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is the topic of the message?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,74);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A staff workshop',0),(@test01_question,'B','A product launch',0),(@test01_question,'C','An author reading',0),(@test01_question,'D','An inventory count',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the speaker say the listener can receive?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,75);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A discount on a book',0),(@test01_question,'B','A free meal',1),(@test01_question,'C','Extra time off',0),(@test01_question,'D','An employee award',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the speaker imply when she says, "I called a couple of staff members before this"?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,76);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The listener should respond quickly to an offer.',1),(@test01_question,'B','The listener''s coworkers are aware of a problem.',0),(@test01_question,'C','The speaker has not had time for some preparations.',0),(@test01_question,'D','The speaker has finalized the plan for an event.',0);


-- p4-077-079, LC-TEST 1.pdf / 9
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p4-077-079.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,77);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What did a company announce?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,77);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A rebranding effort',1),(@test01_question,'B','A corporate merger',0),(@test01_question,'C','An office relocation',0),(@test01_question,'D','An anniversary celebration',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Who did Su-Ho Park mention at a press conference?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,78);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A company''s founder',0),(@test01_question,'B','A celebrity spokesperson',0),(@test01_question,'C','Buyers for retail shoe stores',0),(@test01_question,'D','A company''s target customers',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is special about some new shoes?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,79);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','They come in unusual sizes.',0),(@test01_question,'B','They are resistant to staining.',0),(@test01_question,'C','They prevent wearers from slipping.',1),(@test01_question,'D','They are made from recycled materials.',0);


-- p4-080-082, LC-TEST 1.pdf / 9
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p4-080-082.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,80);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What industry do the listeners most likely work in?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,80);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Retail',0),(@test01_question,'B','Education',0),(@test01_question,'C','Publishing',0),(@test01_question,'D','Travel',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the speaker say the listeners can do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,81);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Sign up to receive a newsletter',0),(@test01_question,'B','Download some presentation slides',0),(@test01_question,'C','Schedule a personal consultation',1),(@test01_question,'D','Leave reviews on a Web site',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'According to the speaker, what will happen next week?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,82);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A registration period will end.',1),(@test01_question,'B','Additional seminars will be announced.',0),(@test01_question,'C','An industry journal will be published.',0),(@test01_question,'D','A special offer will expire.',0);


-- p4-083-085, LC-TEST 1.pdf / 10
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p4-083-085.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,83);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What change to the rail transit system is being discussed?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,83);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The extension of a rail line',0),(@test01_question,'B','The renovation of some stations',1),(@test01_question,'C','Revisions to operating timetables',0),(@test01_question,'D','The replacement of some trains',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What are some city residents concerned about?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,84);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Inconvenience to passengers',1),(@test01_question,'B','Fare prices',0),(@test01_question,'C','Safety',0),(@test01_question,'D','Environmental issues',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the speaker imply when she says, "the agency has created a new section on its Web site"?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,85);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Some information is being made available to the public.',0),(@test01_question,'B','People can submit suggestions for a project online.',1),(@test01_question,'C','An earlier report misidentified a communication method.',0),(@test01_question,'D','Steps have been taken to address some criticism,',0);


-- p4-086-088, LC-TEST 1.pdf / 10
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p4-086-088.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,86);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Where is the announcement most likely being made?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,86);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','At a train terminal',0),(@test01_question,'B','At a convention center',0),(@test01_question,'C','At a home goods store',0),(@test01_question,'D','At an amusement park',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What are the listeners encouraged to use?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,87);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A mobile app',0),(@test01_question,'B','Self-service kiosks',1),(@test01_question,'C','Storage lockers',0),(@test01_question,'D','A rest area',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What can listeners do near the entrance?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,88);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Try out a product',0),(@test01_question,'B','Watch a performance',0),(@test01_question,'C','Rent some equipment',1),(@test01_question,'D','Report lost belongings',0);


-- p4-089-091, LC-TEST 1.pdf / 10
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p4-089-091.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,89);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What event are the listeners preparing for?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,89);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A job fair',1),(@test01_question,'B','A training session',0),(@test01_question,'C','A groundbreaking ceremony',0),(@test01_question,'D','An awards banquet',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What service does the company provide?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,90);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Interior design',0),(@test01_question,'B','Corporate security',0),(@test01_question,'C','Property management',0),(@test01_question,'D','Housing construction',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why does the speaker say, "we''re all going to be there with you"?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,91);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To express her excitement',0),(@test01_question,'B','To provide some reassurance',1),(@test01_question,'C','To suggest sharing transportation',0),(@test01_question,'D','To explain why an office will be closed',0);


-- p4-092-094, LC-TEST 1.pdf / 10
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, NULL, 'templates/uploads/mau/test-01-lr/p4-092-094.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,92);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the speaker say about Theresa Lombardi?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,92);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','She will attend a ceremony.',0),(@test01_question,'B','She is a famous painter.',0),(@test01_question,'C','She lent artwork to a museum.',1),(@test01_question,'D','She is the new director of an organization.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is on the first floor of the museum?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,93);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A café',1),(@test01_question,'B','A gift shop',0),(@test01_question,'C','A special gallery',0),(@test01_question,'D','An auditorium',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Which museum visitors can receive a discount?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,94);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Young children',0),(@test01_question,'B','University students',1),(@test01_question,'C','Membership holders',0),(@test01_question,'D','Local residents',0);


-- p4-095-097, LC-TEST 1.pdf / 11
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, 'templates/uploads/mau/test-01-lr/p4-095-097.jpg', 'templates/uploads/mau/test-01-lr/p4-095-097.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,95);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why has Ms. Simms requested a new ticket?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,95);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','She misplaced her original one.',0),(@test01_question,'B','She wants to bring a guest.',0),(@test01_question,'C','Her schedule has changed.',1),(@test01_question,'D','Her seat is in an unfavorable location.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Look at the graphic. Which piece of information has been entered incorrectly?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,96);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The account number',0),(@test01_question,'B','The show code',0),(@test01_question,'C','The ticket number',0),(@test01_question,'D','The transaction type',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What should the listener do after a process is completed?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,97);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Print some records',0),(@test01_question,'B','Return the speaker''s call',0),(@test01_question,'C','Restart a software program',0),(@test01_question,'D','Notify a patron',1);


-- p4-098-100, LC-TEST 1.pdf / 11
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (4, 'Listen to the talk and answer the three questions.', NULL, 'templates/uploads/mau/test-01-lr/p4-098-100.jpg', 'templates/uploads/mau/test-01-lr/p4-098-100.mp3');
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,98);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'According to the speaker, what did Keith Chapman do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,98);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','He designed a structure.',0),(@test01_question,'B','He made scientific discoveries.',1),(@test01_question,'C','He held a political office in the city.',0),(@test01_question,'D','He used to own a piece of land.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Look at the graphic. Which walking path will the listeners take first?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,99);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Lewis Walk',1),(@test01_question,'B','Moreno Walk',0),(@test01_question,'C','Huntley Walk',0),(@test01_question,'D','Warner Walk',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the speaker encourage the listeners to do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,100);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Use sun protection',0),(@test01_question,'B','Take a copy of a map',0),(@test01_question,'C','Enter photos in a contest',1),(@test01_question,'D','Join a gardening class',0);


-- Part 5
INSERT INTO test_sections (test_skill_id,part_id,position) VALUES (@test01_reading,5,5);
SET @test01_section=LAST_INSERT_ID();

-- p5-101, RC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,101);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Mr. Ellis needs a ticket for a new flight because ____ was canceled.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,101);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','him',0),(@test01_question,'B','he',0),(@test01_question,'C','his',1),(@test01_question,'D','himself',0);


-- p5-102, RC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,102);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Always wipe off the break room counters ____ preparing food on them.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,102);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','beside',0),(@test01_question,'B','over',0),(@test01_question,'C','after',1),(@test01_question,'D','with',0);


-- p5-103, RC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,103);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Ms. Ito will be unable to attend the banquet, ____ the seating plan must be revised.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,103);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','so',1),(@test01_question,'B','for',0),(@test01_question,'C','rather',0),(@test01_question,'D','or',0);


-- p5-104, RC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,104);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Place the parking pass on your vehicle''s dashboard so that it is clearly ____.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,104);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','display',0),(@test01_question,'B','displays',0),(@test01_question,'C','displaying',0),(@test01_question,'D','displayed',1);


-- p5-105, RC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,105);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Shipping containers that have been sealed should be sent to the port ____.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,105);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','directs',0),(@test01_question,'B','direction',0),(@test01_question,'C','directing',0),(@test01_question,'D','directly',1);


-- p5-106, RC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,106);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Some of the materials that would be needed for the renovation are in short ____.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,106);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','supply',1),(@test01_question,'B','distances',0),(@test01_question,'C','amounts',0),(@test01_question,'D','notice',0);


-- p5-107, RC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,107);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'The public relations department deserves praise for the perfect ____ of our expansion announcement.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,107);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','timer',0),(@test01_question,'B','times',0),(@test01_question,'C','timing',1),(@test01_question,'D','timed',0);


-- p5-108, RC-TEST 1.pdf / 1
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,108);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'All of the new items in the product line ____ at the trade fair.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,108);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','have demonstrated',0),(@test01_question,'B','will be demonstrating',0),(@test01_question,'C','were demonstrated',1),(@test01_question,'D','were demonstrating',0);


-- p5-109, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,109);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'____ a scheduling conflict, the marketing team meeting has been postponed.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,109);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Despite',0),(@test01_question,'B','Due to',1),(@test01_question,'C','Not only',0),(@test01_question,'D','Whenever',0);


-- p5-110, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,110);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'With this exhibition, one of Mr. Gu''s ____ is to highlight the beauty of his hometown.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,110);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','intention',0),(@test01_question,'B','intentions',1),(@test01_question,'C','intentional',0),(@test01_question,'D','intentionally',0);


-- p5-111, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,111);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'An individual''s health can be influenced ____ by environmental factors.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,111);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','overly',0),(@test01_question,'B','namely',0),(@test01_question,'C','immensely',1),(@test01_question,'D','permissibly',0);


-- p5-112, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,112);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'In certain cases, Holland Apartment Complex may allow tenants to move from one unit to ____.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,112);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','itself',0),(@test01_question,'B','another',1),(@test01_question,'C','all',0),(@test01_question,'D','each other',0);


-- p5-113, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,113);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'____ the weather improves, the workers will be unable to pour concrete for the building''s foundation.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,113);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Even',0),(@test01_question,'B','Whereas',0),(@test01_question,'C','Except',0),(@test01_question,'D','Until',1);


-- p5-114, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,114);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'To see your shift schedule and ____ any adjustments, you will have to download the company''s employee app.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,114);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','request',1),(@test01_question,'B','requests',0),(@test01_question,'C','requesting',0),(@test01_question,'D','requested',0);


-- p5-115, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,115);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Jinseong Museum members are ____ to free admission year-round.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,115);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','fortunate',0),(@test01_question,'B','entitled',1),(@test01_question,'C','beneficial',0),(@test01_question,'D','dependable',0);


-- p5-116, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,116);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Fortunately, the client agreed to the proposed second ____ on the deadline for his Web design project.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,116);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','extend',0),(@test01_question,'B','extension',1),(@test01_question,'C','extensive',0),(@test01_question,'D','extended',0);


-- p5-117, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,117);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'The confusion over which employee is responsible for each task must be ____ immediately.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,117);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','cleared up',1),(@test01_question,'B','carried out',0),(@test01_question,'C','turned away',0),(@test01_question,'D','called off',0);


-- p5-118, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,118);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'The prime minister accepted the ____ to join the international summit on ocean pollution.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,118);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','contribution',0),(@test01_question,'B','invitation',1),(@test01_question,'C','option',0),(@test01_question,'D','recognition',0);


-- p5-119, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,119);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Kamala Dhar, director of Planet Scope, will ____ a seminar on funding resources for aspiring filmmakers.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,119);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','nominate',0),(@test01_question,'B','convince',0),(@test01_question,'C','proceed',0),(@test01_question,'D','conduct',1);


-- p5-120, RC-TEST 1.pdf / 2
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,120);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'The study found that, ____ selling desirable products, location is the deciding factor in a physical store''s success.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,120);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','alongside',1),(@test01_question,'B','unlike',0),(@test01_question,'C','among',0),(@test01_question,'D','provided that',0);


-- p5-121, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,121);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'The white balloon in the mural is ____ of the painter''s optimism for the community''s future.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,121);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','symbol',0),(@test01_question,'B','symbolize',0),(@test01_question,'C','symbolized',0),(@test01_question,'D','symbolic',1);


-- p5-122, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,122);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'The Odetta neighborhood''s ____ paved sidewalks are difficult for people in wheelchairs to navigate.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,122);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','unevenly',1),(@test01_question,'B','heavily',0),(@test01_question,'C','abruptly',0),(@test01_question,'D','accidentally',0);


-- p5-123, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,123);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Thanks to ____ planning by the architect, the house is both striking and comfortable for everyday living.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,123);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','thought',0),(@test01_question,'B','thoughtful',1),(@test01_question,'C','thoughtfulness',0),(@test01_question,'D','thoughtfully',0);


-- p5-124, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,124);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Sorrell Company''s stock prices ____ steeply upon the news of its acquisition of Lytle Group.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,124);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','gained',0),(@test01_question,'B','declined',1),(@test01_question,'C','remained',0),(@test01_question,'D','performed',0);


-- p5-125, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,125);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Gallo Hospital will not disclose sensitive health information without prior ____ from the patient in question.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,125);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','compliance',0),(@test01_question,'B','consequence',0),(@test01_question,'C','treatment',0),(@test01_question,'D','authorization',1);


-- p5-126, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,126);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Widespread failures of wheat crops have caused ____ analysts are characterizing as a temporary rise in bread prices.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,126);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','that',0),(@test01_question,'B','those',0),(@test01_question,'C','whose',0),(@test01_question,'D','what',1);


-- p5-127, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,127);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'The Brill Transportation Department''s road resurfacing project is ____ to require 60,000 tons of asphalt.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,127);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','predicted',1),(@test01_question,'B','predict',0),(@test01_question,'C','prediction',0),(@test01_question,'D','predicting',0);


-- p5-128, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,128);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'____ 30 minutes of release, all tickets for the concert tour had sold out.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,128);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Around',0),(@test01_question,'B','Nearly',0),(@test01_question,'C','By',0),(@test01_question,'D','Within',1);


-- p5-129, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,129);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Recruiters working on a commission basis must search ____ for the best job candidates.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,129);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','strategy',0),(@test01_question,'B','strategize',0),(@test01_question,'C','strategically',1),(@test01_question,'D','strategic',0);


-- p5-130, RC-TEST 1.pdf / 3
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (5, 'Choose the word or phrase that best completes the sentence.', NULL, NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,130);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Readers are often surprised by how different the author''s debut novel is from her ____ works.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,130);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','relevant',0),(@test01_question,'B','eventual',0),(@test01_question,'C','subsequent',1),(@test01_question,'D','assorted',0);


-- Part 6
INSERT INTO test_sections (test_skill_id,part_id,position) VALUES (@test01_reading,6,6);
SET @test01_section=LAST_INSERT_ID();

-- p6-131-134, RC-TEST 1.pdf / 4
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (6, 'Read the text and choose the best answer for each blank.', 'MEMO
To: Perry Senior Care Home staff
From: Da-Hee Cheong, Executive Director
Subject: Cedric Gibson
Date: August 1

I am sorry to announce that Cedric Gibson (131) ____ from his position as director of nursing on August 13. He is leaving to become the assistant director of nursing at Abbott Health, (132) ____ he hopes to take on new challenges but continue to help those in need of care.

Mr. Gibson has worked here at Perry Senior Care Home for over 10 years in total, first performing and later overseeing the nursing services (133) ____ to our operations.

(134) ____ . Please take the time to say goodbye before his last day.', NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,131);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,131);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','will be resigning',1),(@test01_question,'B','was resigning',0),(@test01_question,'C','resigned',0),(@test01_question,'D','to resign',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,132);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','while',0),(@test01_question,'B','where',1),(@test01_question,'C','someday',0),(@test01_question,'D','once',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,133);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','critically',0),(@test01_question,'B','critical',1),(@test01_question,'C','criticize',0),(@test01_question,'D','criticism',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,134);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','He earned his nursing degree from Murphy College.',0),(@test01_question,'B','We will begin interviewing replacement candidates shortly.',0),(@test01_question,'C','This change may necessitate adjustments to everyone''s workflow.',0),(@test01_question,'D','His expertise and cheerful presence will certainly be missed.',1);


-- p6-135-138, RC-TEST 1.pdf / 5
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (6, 'Read the text and choose the best answer for each blank.', 'Lunch Soon Available

Starting on Monday, January 15, Arlene''s Kitchen will be open for lunch from 11 A.M. to 3 P.M. on weekdays, offering a separate menu of moderately (135) ____ soups, salads, and sandwiches. (136) ____ .

We will close for two hours in the afternoons to allow our employees to rest and prepare before opening for dinner at 5 P.M. (137) ____ . Please note that (138) ____ will not be available for lunch service, at least at first. We will be seating patrons on a first-come, first-served basis until further notice.

We hope you will stop by!

Arlene''s Kitchen Management', NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,135);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,135);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','prices',0),(@test01_question,'B','price',0),(@test01_question,'C','priced',1),(@test01_question,'D','pricing',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,136);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Part-time kitchen and serving positions are still open.',0),(@test01_question,'B','These changes will benefit diners with dietary restrictions.',0),(@test01_question,'C','As with our dinner menu, items will change seasonally.',1),(@test01_question,'D','The restaurant is now under new management.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,137);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','after all',0),(@test01_question,'B','instead',0),(@test01_question,'C','likewise',0),(@test01_question,'D','as always',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,138);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','waitstaff',0),(@test01_question,'B','reservations',1),(@test01_question,'C','discounts',0),(@test01_question,'D','delivery',0);


-- p6-139-142, RC-TEST 1.pdf / 6
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (6, 'Read the text and choose the best answer for each blank.', 'To: Stonelight employees
From: Alina Bashir
Subject: E-mail security
Date: July 2

Hello everyone,

The company''s latest e-mail security awareness test has been completed, and I am pleased to report a pass rate of 90%. (139) ____ , almost all of you demonstrated the ability to identify a suspicious e-mail. This is a significant improvement over our previous (140) ____ . (141) ____ . The trainings that IT has been providing are clearly bringing us ever closer to the goal of (142) ____ our security awareness. I appreciate that everyone has been taking the trainings seriously and hope that you will continue to be vigilant about keeping our company''s systems safe.

Sincerely,

Alina Bashir
Chief of Operations', NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,139);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,139);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Even so',0),(@test01_question,'B','As a result',0),(@test01_question,'C','On the contrary',0),(@test01_question,'D','In other words',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,140);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','assessment',1),(@test01_question,'B','incident',0),(@test01_question,'C','arrangement',0),(@test01_question,'D','prospect',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,141);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Congratulations are due to the information technology team.',1),(@test01_question,'B','Please do not respond to messages from unverified sources.',0),(@test01_question,'C','The committee will make additional results available shortly.',0),(@test01_question,'D','I am glad that the new e-mail program has better security features.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,142);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','perfect',0),(@test01_question,'B','perfectly',0),(@test01_question,'C','perfecting',1),(@test01_question,'D','perfection',0);


-- p6-143-146, RC-TEST 1.pdf / 7
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (6, 'Read the text and choose the best answer for each blank.', 'Boone Water Supply Company wants to make sure that our customers are prepared for the upcoming winter. Frozen pipes are inconvenient and can even cause flooding. (143) ____ . Check (144) ____ home''s outdoor or unheated spaces for water supply lines. (145) ____ pipes in these areas should be covered with a pipe sleeve or similar product before winter begins. In the case of severe cold weather, open faucets served by pipes that are at risk of freezing to allow a steady drip of water to pass through. (146) ____ heating is also important. If you will be away from home for a long period, set the thermostat to keep the temperature above 12° Celsius.', NULL, NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,143);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,143);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Unfortunately, they are sometimes unavoidable.',0),(@test01_question,'B','Insulation and other precautions are thus necessities.',1),(@test01_question,'C','Repairs should be attempted only by licensed plumbers.',0),(@test01_question,'D','Many customers use less water during the winter.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,144);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','their',0),(@test01_question,'B','every',0),(@test01_question,'C','which',0),(@test01_question,'D','your',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,145);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The exposure of',0),(@test01_question,'B','To be exposed',0),(@test01_question,'C','Exposed',1),(@test01_question,'D','Exposing',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Choose the option that completes this blank.',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,146);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Continuous',1),(@test01_question,'B','Inexpensive',0),(@test01_question,'C','Tolerable',0),(@test01_question,'D','Rapid',0);


-- Part 7
INSERT INTO test_sections (test_skill_id,part_id,position) VALUES (@test01_reading,7,7);
SET @test01_section=LAST_INSERT_ID();

-- p7-147-148, RC-TEST 1.pdf / 8
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-147-148.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,147);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What will happen on September 30?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,147);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A section of Hirsch Street will be closed for roadwork.',0),(@test01_question,'B','Galloway employees will be expected to commute via public transport.',0),(@test01_question,'C','A new parking policy will go into effect at Galloway Corporation.',0),(@test01_question,'D','A parking area improvement project will begin in Cassidy.',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the notice say staff members can do online?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,148);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Schedule some remote work days',0),(@test01_question,'B','Request reimbursement for payments',1),(@test01_question,'C','Reserve a spot in a parking structure',0),(@test01_question,'D','Submit feedback about a change',0);


-- p7-149-150, RC-TEST 1.pdf / 9
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-149-150.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,149);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Who most likely is Mr. Pearce?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,149);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A translator',0),(@test01_question,'B','A language teacher',1),(@test01_question,'C','An e-book publisher',0),(@test01_question,'D','A videographer',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is offered to Mr. Pearce?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,150);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A reduced membership fee',1),(@test01_question,'B','Free educational materials',0),(@test01_question,'C','The draft manuscript of a book',0),(@test01_question,'D','Access to personalized coaching',0);


-- p7-151-152, RC-TEST 1.pdf / 10
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-151-152.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,151);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What kind of event is being advertised?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,151);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A book publishers'' fair',0),(@test01_question,'B','A seasonal sale',0),(@test01_question,'C','A charity fund-raiser',1),(@test01_question,'D','A bookstore opening',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is indicated about the event?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,152);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','There will be books suitable for diverse ages.',1),(@test01_question,'B','Certain products will be available at half price.',0),(@test01_question,'C','Attendees are encouraged to bring their friends.',0),(@test01_question,'D','Live entertainment will be provided.',0);


-- p7-153-154, RC-TEST 1.pdf / 11
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-153-154.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,153);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why did Mr. Oakley contact customer support?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,153);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','He noticed incorrect information on a map.',0),(@test01_question,'B','He was asked to supply evidence of a problem.',0),(@test01_question,'C','He was unable to complete a registration process,',1),(@test01_question,'D','He received a message about a change to a Web site.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'At 3:35 P.M., what does Ms. Edwards most likely mean when she writes, "Give me a moment to pull that up"?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,154);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','She will find a location on a map.',0),(@test01_question,'B','She will search for a record of Mr. Oakley''s case.',1),(@test01_question,'C','She will revise the listing for Mr. Oakley''s business.',0),(@test01_question,'D','She will move a piece of equipment.',0);


-- p7-155-157, RC-TEST 1.pdf / 12
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-155-157.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,155);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why did Ms. Yoshida send the e-mail?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,155);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To explain how some investment funds will be used',0),(@test01_question,'B','To announce a change in business strategy',0),(@test01_question,'C','To ask for an opinion on a promotional idea',1),(@test01_question,'D','To arrange transportation to and from an event',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is NOT indicated about the event in September?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,156);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','It will feature some executives.',0),(@test01_question,'B','It will take place over several days.',1),(@test01_question,'C','It will be available for viewing online.',0),(@test01_question,'D','It will include a chance for journalists to ask questions.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is indicated about Mr. Mueller?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,157);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','He is involved in the development of some vehicles.',1),(@test01_question,'B','He works at Sommer Automotive''s headquarters.',0),(@test01_question,'C','He sometimes speaks publicly on behalf of the company.',0),(@test01_question,'D','He has expressed concern about some sales results.',0);


-- p7-158-160, RC-TEST 1.pdf / 13
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-158-160.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,158);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is the purpose of the e-mail?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,158);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To assign tasks related to a new project',0),(@test01_question,'B','To advertise a short-term job opening',0),(@test01_question,'C','To detail the effects of some budget cuts',0),(@test01_question,'D','To make plans for an employee''s absence',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'According to the e-mail, who will be responsible for filing in November?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,159);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Elena',1),(@test01_question,'B','June',0),(@test01_question,'C','Barney',0),(@test01_question,'D','Gary',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'The phrase "refer to" in paragraph 3, line 1, is closest in meaning to',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,160);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','concern',0),(@test01_question,'B','discuss',0),(@test01_question,'C','consult',1),(@test01_question,'D','describe',0);


-- p7-161-164, RC-TEST 1.pdf / 14
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-161-164.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,161);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What aspect of Navi Airlines is Ms. Malloy dissatisfied with?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,161);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The frequent flight delays',0),(@test01_question,'B','The poor customer service',1),(@test01_question,'C','The careless baggage handling',0),(@test01_question,'D','The badly designed plane seating',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'The word "rest" in paragraph 2, line 5, is closest in meaning to',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,162);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','downtime',0),(@test01_question,'B','holder',0),(@test01_question,'C','comfort',0),(@test01_question,'D','remainder',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'According to her e-mail, when did Ms. Malloy try to raise an issue with her domestic flight in November?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,163);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','At check-in',0),(@test01_question,'B','During boarding',0),(@test01_question,'C','During the flight',0),(@test01_question,'D','After disembarking',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What can be inferred about Hoyle Airport?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,164);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','It offers direct connections to Lofton,',1),(@test01_question,'B','It is the headquarters of Navi Airlines.',0),(@test01_question,'C','It is near Ms. Malloy''s home.',0),(@test01_question,'D','It was built 15 years ago.',0);


-- p7-165-167, RC-TEST 1.pdf / 15
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-165-167.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,165);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is suggested about Ms. Stephens?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,165);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','She currently has a contract with Campbell Office Solutions.',1),(@test01_question,'B','She recently visited a Campbell Office Solutions showroom.',0),(@test01_question,'C','She inquired about ways to lower a price.',0),(@test01_question,'D','She plans to relocate her business.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is mentioned as a free service of Campbell Office Solutions?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,166);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Cleaning of office spaces',0),(@test01_question,'B','Repairs of damaged items',0),(@test01_question,'C','Advising on interior design',0),(@test01_question,'D','Transport of furniture',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'In which of the positions marked [1], [2], [3], and [4] does the following sentence best belong? "Alternatively, you can purchase the items permanently for a total of $3,225."',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,167);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','[1]',0),(@test01_question,'B','[2]',0),(@test01_question,'C','[3]',1),(@test01_question,'D','[4]',0);


-- p7-168-171, RC-TEST 1.pdf / 16
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-168-171.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,168);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is suggested about Ms. Ham?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,168);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','She invented some new technology.',1),(@test01_question,'B','She attended Duncan University,',0),(@test01_question,'C','She is an employee of Malone Group.',0),(@test01_question,'D','She is the lawyer who drew up the contract.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the contract give Malone Group the right to do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,169);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Establish an overseas satellite campus of Duncan University',0),(@test01_question,'B','Commercialize a patent owned by Duncan University',1),(@test01_question,'C','Receive discounted educational services from Duncan University',0),(@test01_question,'D','Be the exclusive supplier of a product to Duncan University',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What might lead to the cancellation of the contract?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,170);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','If a project is not progressing at a pre-determined pace',1),(@test01_question,'B','If the profits from some sales do not reach a certain figure',0),(@test01_question,'C','If adequate amounts of necessary equipment cannot be procured',0),(@test01_question,'D','If a key worker is no longer available for consultation',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'In which of the positions marked [1], [2], [3], and [4] does the following sentence best belong? "Delayed or insufficiently detailed reporting may also be a legitimate reason."',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,171);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','[1]',0),(@test01_question,'B','[2]',0),(@test01_question,'C','[3]',0),(@test01_question,'D','[4]',1);


-- p7-172-175, RC-TEST 1.pdf / 17, 18
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-172-175.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,172);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Where do the writers most likely work?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,172);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','At a travel agency',0),(@test01_question,'B','At a real estate firm',1),(@test01_question,'C','At a photography studio',0),(@test01_question,'D','At a house-cleaning company',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is probably true about Mr. Hayashi?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,173);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','He recently purchased a house.',0),(@test01_question,'B','His family owns the writers'' company.',0),(@test01_question,'C','He is going out of town soon.',1),(@test01_question,'D','He wants to be present for a photo shoot.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is indicated about Burton Media?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,174);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Its prices have recently risen.',0),(@test01_question,'B','It has a long turnaround time for photographs.',0),(@test01_question,'C','Its appointments can be scheduled online.',0),(@test01_question,'D','It usually cannot be booked on short notice.',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'At 11:10 A.M., what does Ms. Rivera imply when she writes, "I''d appreciate that"?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,175);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','She is concerned about the cost of a service.',0),(@test01_question,'B','She will be too busy to complete a task herself.',0),(@test01_question,'C','She would prefer to hire a company they have used before.',1),(@test01_question,'D','She does not have access to some required information.',0);


-- p7-176-180, RC-TEST 1.pdf / 19, 20
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-176-180.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,176);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is one purpose of the application described in the advertisement?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,176);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To process retail transactions',1),(@test01_question,'B','To track employee working hours',0),(@test01_question,'C','To compare prices between vendors',0),(@test01_question,'D','To plan promotional campaigns',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What did users of the application most recently become able to do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,177);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Request to receive alerts about certain issues',0),(@test01_question,'B','Search for information in a user manual',0),(@test01_question,'C','Increase the security of important data',0),(@test01_question,'D','Obtain live technical support at any time',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does Mr. Quinn''s store sell?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,178);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Kitchen equipment',0),(@test01_question,'B','Gardening supplies',0),(@test01_question,'C','Sporting goods',1),(@test01_question,'D','Formal wear',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What aspect of the store does Mr. Quinn especially expect to improve?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,179);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The compatibility with new payment technologies',1),(@test01_question,'B','The reliable availability of the inventory',0),(@test01_question,'C','The matching of staffing levels with customer demand',0),(@test01_question,'D','The simplicity of its customer loyalty program',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'On what date are all staff expected to go to the store?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,180);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','March 6',0),(@test01_question,'B','March 7',1),(@test01_question,'C','March 8',0),(@test01_question,'D','April 1',0);


-- p7-181-185, RC-TEST 1.pdf / 21, 22
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-181-185.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,181);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is suggested about Ms. Boylan?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,181);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','She was charged €10 for shipping.',0),(@test01_question,'B','She likes to wear colorful clothing.',0),(@test01_question,'C','She is a member of the store''s loyalty program.',1),(@test01_question,'D','She used a gift card to pay for part of her order.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is indicated about the dress?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,182);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','It was sent separately.',0),(@test01_question,'B','It has been customized.',0),(@test01_question,'C','It is not eligible for return.',1),(@test01_question,'D','It is part of a limited-edition collection.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Why did Ms. Boylan fill out the form?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,183);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','She received a product she did not order.',0),(@test01_question,'B','She wishes to try an item in a different size.',0),(@test01_question,'C','She discovered a defect in some merchandise.',0),(@test01_question,'D','She does not want to keep some unflattering clothing.',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'How much will Ms. Boylan be refunded?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,184);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','€55.00',0),(@test01_question,'B','€61.00',0),(@test01_question,'C','€88.00',0),(@test01_question,'D','€94.00',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'In the form, what is Ms. Boylan NOT instructed to do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,185);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Cover a shipping cost',0),(@test01_question,'B','Re-use some packaging',0),(@test01_question,'C','Place a return label on a package',0),(@test01_question,'D','Pay a restocking fee',1);


-- p7-186-190, RC-TEST 1.pdf / 23, 24
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-186-190.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,186);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does Ms. Fletcher mention about August 21?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,186);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The library will be undergoing some renovations.',0),(@test01_question,'B','The library staff''s break schedule will be different than usual.',0),(@test01_question,'C','It will be the final date that seminar registrations are accepted.',0),(@test01_question,'D','Mr. Jo can choose whether to eat his lunch on-site.',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'In the first e-mail, what is indicated about Mr. Jo?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,187);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','He proposed other seminar topics to Ms. Fletcher,',0),(@test01_question,'B','He requested some presentation technology.',0),(@test01_question,'C','He has been to Merrick Library before.',1),(@test01_question,'D','He will be disappointed with the registration figures.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What are the seminar participants most likely interested in?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,188);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Writing a book',0),(@test01_question,'B','Finding employment',1),(@test01_question,'C','Applying for university',0),(@test01_question,'D','Starting a small business',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'How many people have signed up for the seminar that focuses on online resources?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,189);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','7',0),(@test01_question,'B','16',1),(@test01_question,'C','18',0),(@test01_question,'D','21',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What will Ms. Miles most likely do?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,190);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Administer a survey to participants',1),(@test01_question,'B','Assist with planning future seminars',0),(@test01_question,'C','Help Mr. Jo keep track of his allotted time',0),(@test01_question,'D','Collect some documents from participants via e-mail',0);


-- p7-191-195, RC-TEST 1.pdf / 25, 26
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-191-195.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,191);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is different about this year''s Sandel Marketing Awards?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,191);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The longer judging period',0),(@test01_question,'B','The new award category',1),(@test01_question,'C','The weekend ceremony',0),(@test01_question,'D','The qualifications required of nominators',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'According to the form, what most likely is one of Ellsworth Partners'' services?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,192);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Planning launch events',0),(@test01_question,'B','Designing creative billboards',0),(@test01_question,'C','Providing access to market research',0),(@test01_question,'D','Producing promotional films',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'In what industry does Gladney, Inc., most likely do business?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,193);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Financial services',1),(@test01_question,'B','Automotive',0),(@test01_question,'C','Telecommunications',0),(@test01_question,'D','Healthcare',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is one purpose of the e-mail?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,194);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','To accept an invitation to an event',0),(@test01_question,'B','To express appreciation for a nomination',0),(@test01_question,'C','To give justifications for an expense',1),(@test01_question,'D','To find out the winner of an award',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'Where do some of Mr. Greer''s relatives live?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,195);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','Shipham',0),(@test01_question,'B','Chadwick',1),(@test01_question,'C','Kenyon',0),(@test01_question,'D','Halcomb',0);


-- p7-196-200, RC-TEST 1.pdf / 27, 28
INSERT INTO question_groups (part_id, instruction, passage_text, image, audio) VALUES (7, 'Read the material and answer the questions for this set.', NULL, 'templates/uploads/mau/test-01-lr/p7-196-200.jpg', NULL);
SET @test01_material=LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id,question_group_id,position) VALUES (@test01_section,@test01_material,196);
SET @test01_group=LAST_INSERT_ID();
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'From whom did Ms. Chua learn about the discontinuation of Medley Ranch Dressing in Singapore?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,196);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','A store manager',0),(@test01_question,'B','A Medley Singapore employee',0),(@test01_question,'C','A friend from a study program',0),(@test01_question,'D','A restaurant server',1);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What feature of Medley Ranch Dressing is different in the USA?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,197);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','The graphics on the label',0),(@test01_question,'B','The shape of the bottle',1),(@test01_question,'C','The sharpness of the taste',0),(@test01_question,'D','The pricing relative to competitors',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does Mr. Tan indicate about some consumers in the USA?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,198);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','They use ranch dressing in a variety of dishes.',1),(@test01_question,'B','They suggested adjustments to a product''s recipe.',0),(@test01_question,'C','They prefer to make their own salad dressings.',0),(@test01_question,'D','They have spent significant time in other countries.',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What is the code of the product that Mr. Tan offers to send a sample of to Ms. Chua?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,199);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','DR02',0),(@test01_question,'B','DR03',0),(@test01_question,'C','DR04',1),(@test01_question,'D','DR05',0);
INSERT INTO questions (question_group_id, created_by, question_text, created_at) VALUES (@test01_material,@test01_teacher,'What does the order form indicate about Medley Soy & Sesame Oil Dressing?',UTC_TIMESTAMP(3));
SET @test01_question=LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position) VALUES (@test01_group,@test01_question,200);
INSERT INTO question_options (question_id, option_code, option_text, is_correct) VALUES (@test01_question,'A','It is currently available at a discount.',0),(@test01_question,'B','Its six-bottle cases are temporarily out of stock.',1),(@test01_question,'C','It is Medley Singapore''s most expensive product.',0),(@test01_question,'D','It can only be ordered in small quantities.',0);

-- Tạo đề bốn kỹ năng bằng chính 200 câu mới và 19 câu Nói, Viết của đề gốc.
INSERT INTO tests (title, created_by, created_at) VALUES ('TOEIC Test 01 · Bốn kỹ năng · 219 câu', @test01_teacher, UTC_TIMESTAMP(3));
SET @test01_four = LAST_INSERT_ID();
INSERT INTO test_skills (test_id,skill_id,position,limit_time)
SELECT @test01_four, skill_id, position, limit_time FROM test_skills
WHERE test_id=@test01_lr OR (test_id=@test01_base AND skill_id IN (3,4));

INSERT INTO test_sections (test_skill_id,part_id,position)
SELECT dest.id, p.part_id, p.position
FROM test_sections p JOIN test_skills src ON src.id=p.test_skill_id
JOIN test_skills dest ON dest.test_id=@test01_four AND dest.skill_id=src.skill_id
WHERE src.test_id=@test01_lr OR (src.test_id=@test01_base AND src.skill_id IN (3,4));

INSERT INTO test_groups (test_section_id,question_group_id,position)
SELECT dest_p.id, g.question_group_id, g.position
FROM test_groups g JOIN test_sections p ON p.id=g.test_section_id
JOIN test_skills src ON src.id=p.test_skill_id
JOIN test_skills dest ON dest.test_id=@test01_four AND dest.skill_id=src.skill_id
JOIN test_sections dest_p ON dest_p.test_skill_id=dest.id AND dest_p.part_id=p.part_id
WHERE src.test_id=@test01_lr OR (src.test_id=@test01_base AND src.skill_id IN (3,4));

INSERT INTO test_questions (group_id,question_id,position,criteria_set_id)
SELECT dest_g.id, tq.question_id, tq.position, tq.criteria_set_id
FROM test_questions tq JOIN test_groups g ON g.id=tq.group_id
JOIN test_sections p ON p.id=g.test_section_id JOIN test_skills src ON src.id=p.test_skill_id
JOIN test_skills dest ON dest.test_id=@test01_four AND dest.skill_id=src.skill_id
JOIN test_sections dest_p ON dest_p.test_skill_id=dest.id AND dest_p.part_id=p.part_id
JOIN test_groups dest_g ON dest_g.test_section_id=dest_p.id AND dest_g.position=g.position
WHERE src.test_id=@test01_lr OR (src.test_id=@test01_base AND src.skill_id IN (3,4));

-- Đề trung gian chỉ dùng để ghép 19 câu Nói và Viết vào đề 219 câu.
DELETE tq FROM test_questions tq JOIN test_groups g ON g.id = tq.group_id
JOIN test_sections sec ON sec.id = g.test_section_id JOIN test_skills sk ON sk.id = sec.test_skill_id
WHERE sk.test_id = @test01_base;
DELETE g FROM test_groups g JOIN test_sections sec ON sec.id = g.test_section_id
JOIN test_skills sk ON sk.id = sec.test_skill_id WHERE sk.test_id = @test01_base;
DELETE sec FROM test_sections sec JOIN test_skills sk ON sk.id = sec.test_skill_id WHERE sk.test_id = @test01_base;
DELETE FROM test_skills WHERE test_id = @test01_base;
DELETE FROM tests WHERE id = @test01_base;

-- Dữ liệu vận hành mẫu cho một kỳ thi sạch.
SET @test01_now = UTC_TIMESTAMP(3);
INSERT INTO exams (title, description, created_by, created_at)
VALUES ('TOEIC Test 01 · Tư liệu mới',
    'Hai ca thực hành Nghe–Đọc và bốn kỹ năng, cùng một bài Nói–Viết đã nộp để thực hành chấm.',
    @test01_teacher, @test01_now);
SET @test01_exam = LAST_INSERT_ID();

INSERT INTO exam_sessions (exam_id, name, room, start_join_time, end_join_time, published_at)
VALUES (@test01_exam, 'Ca Nghe và Đọc · 200 câu', 'Online',
    @test01_now - INTERVAL 1 MINUTE, @test01_now + INTERVAL 30 DAY, @test01_now - INTERVAL 2 MINUTE);
SET @test01_session_lr = LAST_INSERT_ID();
INSERT INTO exam_sessions (exam_id, name, room, start_join_time, end_join_time, published_at)
VALUES (@test01_exam, 'Ca bốn kỹ năng · 219 câu', 'Online',
    @test01_now - INTERVAL 1 MINUTE, @test01_now + INTERVAL 30 DAY, @test01_now - INTERVAL 2 MINUTE);
SET @test01_session_four = LAST_INSERT_ID();
INSERT INTO session_tests (session_id, test_id)
VALUES (@test01_session_lr, @test01_lr), (@test01_session_four, @test01_four);
INSERT INTO session_candidates (session_id, candidate_id, exam_code)
VALUES (@test01_session_lr, @test01_candidate, 'TEST01LR200'),
       (@test01_session_four, @test01_candidate, 'TEST01FULL219');
INSERT INTO exam_session_grader (exam_session_id, grader_id)
VALUES (@test01_session_four, @test01_teacher);

-- Dùng một câu Nói và một câu Viết của đề 219 câu để minh họa, không tạo thêm câu hỏi.
CREATE TEMPORARY TABLE nhom9_demo_questions AS
SELECT skill_id, part_id, question_group_id, question_id, criteria_set_id,
       CASE WHEN skill_id = 4 THEN 1 ELSE 2 END AS position
FROM (
    SELECT sk.skill_id, sec.part_id, grp.question_group_id, tq.question_id, tq.criteria_set_id,
           ROW_NUMBER() OVER (PARTITION BY sk.skill_id ORDER BY sec.position, grp.position, tq.position) AS item_number
    FROM test_skills sk JOIN test_sections sec ON sec.test_skill_id = sk.id
    JOIN test_groups grp ON grp.test_section_id = sec.id JOIN test_questions tq ON tq.group_id = grp.id
    WHERE sk.test_id = @test01_four AND sk.skill_id IN (3, 4)
) AS ordered_questions
WHERE item_number = 1;

INSERT INTO tests (title, created_by, created_at)
VALUES ('Bài mẫu Nói–Viết · 2 câu', @test01_teacher, @test01_now);
SET @demo_test = LAST_INSERT_ID();
INSERT INTO test_skills (test_id, skill_id, position, limit_time)
SELECT @demo_test, skill_id, position, CASE WHEN skill_id = 4 THEN 180 ELSE 300 END
FROM nhom9_demo_questions;
INSERT INTO test_sections (test_skill_id, part_id, position)
SELECT sk.id, q.part_id, 1
FROM nhom9_demo_questions q JOIN test_skills sk ON sk.test_id = @demo_test AND sk.skill_id = q.skill_id;
INSERT INTO test_groups (test_section_id, question_group_id, position)
SELECT sec.id, q.question_group_id, 1
FROM nhom9_demo_questions q JOIN test_skills sk ON sk.test_id = @demo_test AND sk.skill_id = q.skill_id
JOIN test_sections sec ON sec.test_skill_id = sk.id;
INSERT INTO test_questions (group_id, question_id, position, criteria_set_id)
SELECT grp.id, q.question_id, 1, q.criteria_set_id
FROM nhom9_demo_questions q JOIN test_skills sk ON sk.test_id = @demo_test AND sk.skill_id = q.skill_id
JOIN test_sections sec ON sec.test_skill_id = sk.id JOIN test_groups grp ON grp.test_section_id = sec.id;
DROP TEMPORARY TABLE nhom9_demo_questions;

INSERT INTO exam_sessions (exam_id, name, room, start_join_time, end_join_time, published_at)
VALUES (@test01_exam, 'Ca mẫu Nói–Viết đã nộp', 'Online',
    @test01_now - INTERVAL 2 DAY, @test01_now - INTERVAL 12 HOUR, @test01_now - INTERVAL 3 DAY);
SET @demo_session = LAST_INSERT_ID();
INSERT INTO session_tests (session_id, test_id) VALUES (@demo_session, @demo_test);
SET @demo_session_test = LAST_INSERT_ID();
INSERT INTO exam_session_grader (exam_session_id, grader_id) VALUES (@demo_session, @test01_teacher);
INSERT INTO session_candidates (session_id, candidate_id, exam_code)
VALUES (@demo_session, @test01_candidate, 'TEST01SWDEMO');
SET @demo_candidate = LAST_INSERT_ID();

SET @demo_start = @test01_now - INTERVAL 1 DAY;
SET @demo_writing_start = @demo_start + INTERVAL 45 SECOND;
SET @demo_end = @demo_start + INTERVAL 120 SECOND;
INSERT INTO submissions (session_candidate_id, session_test_id, status, started_at, deadline_at, submitted_at)
VALUES (@demo_candidate, @demo_session_test, 'submitted', @demo_start, @demo_start + INTERVAL 480 SECOND, @demo_end);
SET @demo_submission = LAST_INSERT_ID();
INSERT INTO submission_skills (submission_id, skill_id, status, started_at, deadline_at, ended_at)
SELECT @demo_submission, id, 'complete',
       IF(skill_id = 4, @demo_start, @demo_writing_start),
       DATE_ADD(IF(skill_id = 4, @demo_start, @demo_writing_start), INTERVAL limit_time SECOND),
       IF(skill_id = 4, @demo_writing_start, @demo_end)
FROM test_skills WHERE test_id = @demo_test;
INSERT INTO submission_items (submission_id, test_question_id, display_position)
SELECT @demo_submission, tq.id, sk.position
FROM test_skills sk JOIN test_sections sec ON sec.test_skill_id = sk.id
JOIN test_groups grp ON grp.test_section_id = sec.id JOIN test_questions tq ON tq.group_id = grp.id
WHERE sk.test_id = @demo_test;
INSERT INTO grades (submission_id, skill)
SELECT @demo_submission, skill_id FROM test_skills WHERE test_id = @demo_test;

-- Giọng đọc tổng hợp từ ngữ liệu của câu Nói, lưu dưới dạng WebM.
INSERT INTO answers (submission_item_id, audio, updated_at)
SELECT id, FROM_BASE64(CONCAT(
    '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'
)), @demo_writing_start
FROM submission_items WHERE submission_id = @demo_submission AND display_position = 1;
INSERT INTO answers (submission_item_id, text_answer, updated_at)
SELECT id, 'There is a chair near the table in the room.', @demo_end
FROM submission_items WHERE submission_id = @demo_submission AND display_position = 2;

COMMIT;
