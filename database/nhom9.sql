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

-- Đề và ca thực hành 219 câu.
SET @gv = (SELECT id FROM users WHERE username='giangvien' AND role='lecturer');
SET @ts = (SELECT id FROM users WHERE username='thisinh' AND role='candidate');
INSERT INTO tests(title,created_by,created_at) VALUES ('ExamHub · Practice 01 · 219 câu',@gv,UTC_TIMESTAMP(3));
SET @de = LAST_INSERT_ID();
INSERT INTO criteria_sets(set_code,name,max_raw) VALUES ('EH219-3','Chấm tổng thể · tối đa 3 điểm',3);
SET @bo3 = LAST_INSERT_ID();
INSERT INTO criteria_sets(set_code,name,max_raw) VALUES ('EH219-4','Chấm tổng thể · tối đa 4 điểm',4);
SET @bo4 = LAST_INSERT_ID();
INSERT INTO criteria_sets(set_code,name,max_raw) VALUES ('EH219-5','Chấm tổng thể · tối đa 5 điểm',5);
SET @bo5 = LAST_INSERT_ID();
INSERT INTO test_skills(test_id,skill_id,position,limit_time) VALUES (@de,1,1,2700);
SET @kn = LAST_INSERT_ID();

-- Part ID 1
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,1,1);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-02.jpg','templates/uploads/mau/track-001.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,1);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Several chairs are arranged around a table.',1),(@cau,'B','Boxes are stacked on a chair.',0),(@cau,'C','People are entering an elevator.',0),(@cau,'D','The windows are being washed.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-03.jpg','templates/uploads/mau/track-002.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,2);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A woman is washing dishes.',0),(@cau,'B','A cup has fallen on the floor.',0),(@cau,'C','People are holding cups of coffee.',1),(@cau,'D','A waiter is setting the table.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-04.jpg','templates/uploads/mau/track-003.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,3);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A bookcase is being moved.',0),(@cau,'B','A librarian is closing a door.',0),(@cau,'C','Books are lined up on shelves.',1),(@cau,'D','A man is reading a newspaper.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-08.jpg','templates/uploads/mau/track-004.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,4);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A screen is being cleaned.',0),(@cau,'B','A man is carrying a printer.',0),(@cau,'C','Someone is pointing at a laptop screen.',1),(@cau,'D','A computer is in a box.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-15.jpg','templates/uploads/mau/track-005.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,5);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A bus is passing a truck.',0),(@cau,'B','A man is repairing a bicycle.',0),(@cau,'C','A group is riding bicycles.',1),(@cau,'D','Cyclists are crossing a bridge on foot.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-16.jpg','templates/uploads/mau/track-006.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,6);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Passengers are boarding a train.',0),(@cau,'B','Workers are loading luggage.',0),(@cau,'C','A plane is parked by a gate.',0),(@cau,'D','An airplane wing can be seen above the clouds.',1);

-- Part ID 2
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,2,2);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-007.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,7);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','I met him yesterday.',0),(@cau,'B','On Friday.',0),(@cau,'C','In room twelve.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-008.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,8);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','In the mail room.',0),(@cau,'B','Tomorrow morning.',1),(@cau,'C','About ten pages.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-009.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,9);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','About five thousand dollars.',0),(@cau,'B','An annual report.',0),(@cau,'C','The finance director.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-010.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,10);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At the airport.',0),(@cau,'B','By train.',0),(@cau,'C','Twice a month.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-011.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,11);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At three thirty.',0),(@cau,'B','I like the team.',0),(@cau,'C','Yes, please.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-012.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,12);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','In the lobby.',0),(@cau,'B','At noon tomorrow.',0),(@cau,'C','To confirm my reservation.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-013.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,13);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Sure, give me a minute.',1),(@cau,'B','Across the street.',0),(@cau,'C','They cost ten dollars.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-014.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,14);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Number fifteen.',1),(@cau,'B','At the bus station.',0),(@cau,'C','Every hour.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-015.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,15);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Three boxes of paper.',0),(@cau,'B','A delivery truck.',0),(@cau,'C','Yes, I signed for it.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-016.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,16);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At six.',0),(@cau,'B','The door is open.',0),(@cau,'C','On your desk.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-017.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,17);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Twelve dollars.',1),(@cau,'B','Until midnight.',0),(@cau,'C','Only on weekdays.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-018.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,18);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Tomorrow works better.',1),(@cau,'B','Two sandwiches.',0),(@cau,'C','A meeting room.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-019.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,19);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Next Tuesday.',0),(@cau,'B','Our new designer.',1),(@cau,'C','At the design studio.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-020.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,20);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At nine tonight.',1),(@cau,'B','The manager does.',0),(@cau,'C','Behind the bank.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-021.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,21);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A large hotel.',0),(@cau,'B','By the window.',0),(@cau,'C','The guests have gone upstairs.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-022.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,22);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A pencil case.',0),(@cau,'B','The ink is blue.',0),(@cau,'C','Here you are.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-023.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,23);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A window seat.',0),(@cau,'B','To Chicago.',0),(@cau,'C','Six fifteen.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-024.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,24);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Just a short walk away.',1),(@cau,'B','The next train.',0),(@cau,'C','At eight exactly.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-025.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,25);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A full day.',0),(@cau,'B','Through a friend.',1),(@cau,'C','In the cafeteria.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-026.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,26);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Behind the building.',1),(@cau,'B','The blue car.',0),(@cau,'C','On Monday.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-027.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,27);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','In the conference room.',0),(@cau,'B','I emailed it this morning.',1),(@cau,'C','The voice was quiet.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-028.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,28);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A new sales proposal.',1),(@cau,'B','By bus.',0),(@cau,'C','Very often.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-029.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,29);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A table near the door.',0),(@cau,'B','Let''s wait for Sam.',1),(@cau,'C','My order number.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-030.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,30);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Call the maintenance team.',1),(@cau,'B','It weighs a lot.',0),(@cau,'C','At the factory.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-031.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,31);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At the reception desk.',0),(@cau,'B','A week from now.',0),(@cau,'C','Because of heavy rain.',1);

-- Part ID 3
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,3,3);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-032.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,32);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Training session',1),(@cau,'B','A building renovation',0),(@cau,'C','A holiday cruise',0),(@cau,'D','A safety inspection',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The elevator',0),(@cau,'B','The emergency exit',0),(@cau,'C','The projector',1),(@cau,'D','The air conditioner',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A delivery truck',0),(@cau,'B','More invitations',0),(@cau,'C','A larger room',1),(@cau,'D','A floor plan',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-033.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,33);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A safety inspection',0),(@cau,'B','A holiday cruise',0),(@cau,'C','A building renovation',0),(@cau,'D','Product launch',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The microphone',1),(@cau,'B','The elevator',0),(@cau,'C','The air conditioner',0),(@cau,'D','The emergency exit',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Extra chairs',1),(@cau,'B','A floor plan',0),(@cau,'C','A delivery truck',0),(@cau,'D','More invitations',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-034.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,34);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A building renovation',0),(@cau,'B','Client meeting',1),(@cau,'C','A safety inspection',0),(@cau,'D','A holiday cruise',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The air conditioner',0),(@cau,'B','The emergency exit',0),(@cau,'C','The laptop',1),(@cau,'D','The elevator',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A delivery truck',0),(@cau,'B','More invitations',0),(@cau,'C','A floor plan',0),(@cau,'D','A taxi',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-035.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,35);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A holiday cruise',0),(@cau,'B','A safety inspection',0),(@cau,'C','Art exhibition',1),(@cau,'D','A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The elevator',0),(@cau,'B','The emergency exit',0),(@cau,'C','The camera',1),(@cau,'D','The air conditioner',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','More invitations',0),(@cau,'B','A delivery truck',0),(@cau,'C','A floor plan',0),(@cau,'D','A lighting kit',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-036.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,36);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A holiday cruise',0),(@cau,'B','Cooking class',1),(@cau,'C','A safety inspection',0),(@cau,'D','A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The elevator',0),(@cau,'B','The air conditioner',0),(@cau,'C','The emergency exit',0),(@cau,'D','The oven',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A box of aprons',1),(@cau,'B','More invitations',0),(@cau,'C','A floor plan',0),(@cau,'D','A delivery truck',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-037.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,37);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Sales conference',1),(@cau,'B','A safety inspection',0),(@cau,'C','A holiday cruise',0),(@cau,'D','A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The elevator',0),(@cau,'B','The printer',1),(@cau,'C','The emergency exit',0),(@cau,'D','The air conditioner',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A delivery truck',0),(@cau,'B','A floor plan',0),(@cau,'C','More invitations',0),(@cau,'D','Printed programs',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-038.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,38);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Charity concert',1),(@cau,'B','A safety inspection',0),(@cau,'C','A building renovation',0),(@cau,'D','A holiday cruise',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The air conditioner',0),(@cau,'B','The guitar',1),(@cau,'C','The emergency exit',0),(@cau,'D','The elevator',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','More invitations',0),(@cau,'B','A sound technician',1),(@cau,'C','A floor plan',0),(@cau,'D','A delivery truck',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-039.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,39);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A holiday cruise',0),(@cau,'B','Job fair',1),(@cau,'C','A safety inspection',0),(@cau,'D','A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The air conditioner',0),(@cau,'B','The display screen',1),(@cau,'C','The emergency exit',0),(@cau,'D','The elevator',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A delivery truck',0),(@cau,'B','Name tags',1),(@cau,'C','A floor plan',0),(@cau,'D','More invitations',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-040.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,40);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A building renovation',0),(@cau,'B','A safety inspection',0),(@cau,'C','Team picnic',1),(@cau,'D','A holiday cruise',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The elevator',0),(@cau,'B','The air conditioner',0),(@cau,'C','The emergency exit',0),(@cau,'D','The cooler',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A picnic table',1),(@cau,'B','A delivery truck',0),(@cau,'C','More invitations',0),(@cau,'D','A floor plan',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-041.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,41);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A holiday cruise',0),(@cau,'B','Board meeting',1),(@cau,'C','A safety inspection',0),(@cau,'D','A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The speakerphone',1),(@cau,'B','The air conditioner',0),(@cau,'C','The emergency exit',0),(@cau,'D','The elevator',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','More invitations',0),(@cau,'B','A quiet office',1),(@cau,'C','A floor plan',0),(@cau,'D','A delivery truck',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-042.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,42);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A safety inspection',0),(@cau,'B','A holiday cruise',0),(@cau,'C','Fitness workshop',1),(@cau,'D','A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The emergency exit',0),(@cau,'B','The air conditioner',0),(@cau,'C','The elevator',0),(@cau,'D','The timer',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','More invitations',0),(@cau,'B','A delivery truck',0),(@cau,'C','Ten yoga mats',1),(@cau,'D','A floor plan',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-043.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,43);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A safety inspection',0),(@cau,'B','Award ceremony',1),(@cau,'C','A holiday cruise',0),(@cau,'D','A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The elevator',0),(@cau,'B','The emergency exit',0),(@cau,'C','The air conditioner',0),(@cau,'D','The video camera',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A delivery truck',0),(@cau,'B','A photographer',1),(@cau,'C','A floor plan',0),(@cau,'D','More invitations',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-044.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,44);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A holiday cruise',0),(@cau,'B','Staff lunch',1),(@cau,'C','A safety inspection',0),(@cau,'D','A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The elevator',0),(@cau,'B','The coffee machine',1),(@cau,'C','The emergency exit',0),(@cau,'D','The air conditioner',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','More invitations',0),(@cau,'B','A delivery truck',0),(@cau,'C','A floor plan',0),(@cau,'D','A vegetarian menu',1);

-- Part ID 4
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,4,4);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-045.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,45);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a museum',1),(@cau,'B','At a bank',0),(@cau,'C','At a factory',0),(@cau,'D','At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the west entrance closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','An exhibition',0),(@cau,'B','Repairs',1),(@cau,'C','A fire drill',0),(@cau,'D','A trade fair',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Four p.m.',1),(@cau,'B','Nine p.m.',0),(@cau,'C','Ten a.m.',0),(@cau,'D','Noon',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-046.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,46);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a farm',0),(@cau,'B','At a factory',0),(@cau,'C','At a station',1),(@cau,'D','At a bank',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the ticket office closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A fire drill',0),(@cau,'B','A trade fair',0),(@cau,'C','Staff training',1),(@cau,'D','An exhibition',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Noon',0),(@cau,'B','Nine p.m.',0),(@cau,'C','Ten a.m.',0),(@cau,'D','Six p.m.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-047.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,47);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a sports center',1),(@cau,'B','At a farm',0),(@cau,'C','At a factory',0),(@cau,'D','At a bank',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the swimming pool closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Maintenance',1),(@cau,'B','A fire drill',0),(@cau,'C','An exhibition',0),(@cau,'D','A trade fair',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Nine p.m.',0),(@cau,'B','Two p.m.',1),(@cau,'C','Ten a.m.',0),(@cau,'D','Noon',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-048.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,48);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a factory',0),(@cau,'B','At a library',1),(@cau,'C','At a farm',0),(@cau,'D','At a bank',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the reading room closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A private event',1),(@cau,'B','An exhibition',0),(@cau,'C','A trade fair',0),(@cau,'D','A fire drill',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Nine p.m.',0),(@cau,'B','Three p.m.',1),(@cau,'C','Noon',0),(@cau,'D','Ten a.m.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-049.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,49);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a hotel',1),(@cau,'B','At a bank',0),(@cau,'C','At a factory',0),(@cau,'D','At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the rooftop terrace closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','An exhibition',0),(@cau,'B','A trade fair',0),(@cau,'C','Strong winds',1),(@cau,'D','A fire drill',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Noon',0),(@cau,'B','Five p.m.',1),(@cau,'C','Ten a.m.',0),(@cau,'D','Nine p.m.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-050.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,50);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a bank',0),(@cau,'B','At a farm',0),(@cau,'C','At an airport',1),(@cau,'D','At a factory',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the business lounge closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A fire drill',0),(@cau,'B','An exhibition',0),(@cau,'C','A trade fair',0),(@cau,'D','Cleaning',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Seven p.m.',1),(@cau,'B','Nine p.m.',0),(@cau,'C','Noon',0),(@cau,'D','Ten a.m.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-051.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,51);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a factory',0),(@cau,'B','At a shopping mall',1),(@cau,'C','At a bank',0),(@cau,'D','At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the food court closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','An exhibition',0),(@cau,'B','A power outage',1),(@cau,'C','A fire drill',0),(@cau,'D','A trade fair',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Ten a.m.',0),(@cau,'B','Nine p.m.',0),(@cau,'C','One p.m.',1),(@cau,'D','Noon',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-052.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,52);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a theater',1),(@cau,'B','At a bank',0),(@cau,'C','At a factory',0),(@cau,'D','At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the main hall closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A trade fair',0),(@cau,'B','A rehearsal',1),(@cau,'C','An exhibition',0),(@cau,'D','A fire drill',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Nine p.m.',0),(@cau,'B','Ten a.m.',0),(@cau,'C','Eight p.m.',1),(@cau,'D','Noon',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-053.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,53);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a farm',0),(@cau,'B','At a college',1),(@cau,'C','At a bank',0),(@cau,'D','At a factory',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the computer lab closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','An equipment upgrade',1),(@cau,'B','A fire drill',0),(@cau,'C','A trade fair',0),(@cau,'D','An exhibition',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Nine p.m.',0),(@cau,'B','Noon',0),(@cau,'C','Ten a.m.',0),(@cau,'D','Four p.m.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-054.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,54);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','At a hospital',1),(@cau,'B','At a factory',0),(@cau,'C','At a bank',0),(@cau,'D','At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the visitor parking area closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','An exhibition',0),(@cau,'B','A trade fair',0),(@cau,'C','Construction work',1),(@cau,'D','A fire drill',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Noon',0),(@cau,'B','Nine p.m.',0),(@cau,'C','Six p.m.',1),(@cau,'D','Ten a.m.',0);
INSERT INTO test_skills(test_id,skill_id,position,limit_time) VALUES (@de,2,2,4500);
SET @kn = LAST_INSERT_ID();

-- Part ID 5
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,5,5);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,55);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please submit your expense report ____ Friday at the latest.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','by',1),(@cau,'B','between',0),(@cau,'C','while',0),(@cau,'D','onto',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,56);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The new software processes requests more ____ than before.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','efficiency',0),(@cau,'B','efficiencies',0),(@cau,'C','efficiently',1),(@cau,'D','efficient',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,57);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'All employees must ____ their identification cards at the gate.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','showing',0),(@cau,'B','show',1),(@cau,'C','shown',0),(@cau,'D','shows',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,58);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The office has been in this building ____ 2015.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','since',1),(@cau,'B','for',0),(@cau,'C','on',0),(@cau,'D','during',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,59);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Sales increased ____ the company launched its new website.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','after',1),(@cau,'B','despite',0),(@cau,'C','during',0),(@cau,'D','unless',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,60);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The director thanked everyone for ____ support.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','they',0),(@cau,'B','their',1),(@cau,'C','theirs',0),(@cau,'D','them',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,61);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'We need a larger room to ____ all the guests.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','accommodating',0),(@cau,'B','accommodation',0),(@cau,'C','accommodate',1),(@cau,'D','accommodated',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,62);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The main entrance will be closed ____ the renovations.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','while',0),(@cau,'B','until after they',0),(@cau,'C','once',0),(@cau,'D','during',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,63);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please call the front desk if you need further ____.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','assist',0),(@cau,'B','assisted',0),(@cau,'C','assisting',0),(@cau,'D','assistance',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,64);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'This is the ____ popular item in our catalog.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','most',1),(@cau,'B','many',0),(@cau,'C','much',0),(@cau,'D','more',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,65);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Our manager is responsible ____ hiring new staff.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','to',0),(@cau,'B','by',0),(@cau,'C','from',0),(@cau,'D','for',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,66);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'A confirmation email will ____ to every applicant.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','sending',0),(@cau,'B','be sending it',0),(@cau,'C','send',0),(@cau,'D','be sent',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,67);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Visitors can park in ____ of the two lots.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','either',1),(@cau,'B','every',0),(@cau,'C','another',0),(@cau,'D','both of',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,68);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The safety committee ____ once a month.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','meets',1),(@cau,'B','to meet',0),(@cau,'C','meeting',0),(@cau,'D','meetings',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,69);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The delivery was delayed ____ heavy traffic.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','in case',0),(@cau,'B','because of',1),(@cau,'C','although',0),(@cau,'D','since it',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,70);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Our accounting team works ____ with the purchasing department.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','closing',0),(@cau,'B','closeness',0),(@cau,'C','closely',1),(@cau,'D','closed',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,71);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The instructions are available in both English ____ Spanish.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','but',0),(@cau,'B','and',1),(@cau,'C','or',0),(@cau,'D','nor',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,72);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Ms. Jones looks forward to ____ the new team.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','meeting',1),(@cau,'B','met',0),(@cau,'C','meets',0),(@cau,'D','meet',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,73);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The shipment arrived two days ____ than expected.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','earlier',1),(@cau,'B','early',0),(@cau,'C','more early',0),(@cau,'D','earliest',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,74);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The company offers a discount to customers ____ order online.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','who',1),(@cau,'B','whose',0),(@cau,'C','which they',0),(@cau,'D','where',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,75);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please remember ____ the conference room after use.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','locks',0),(@cau,'B','to lock',1),(@cau,'C','lock',0),(@cau,'D','locked',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,76);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The library will extend ____ opening hours in June.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','it''s',0),(@cau,'B','its',1),(@cau,'C','itself',0),(@cau,'D','it',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,77);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Several changes were ____ at the meeting yesterday.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','proposal',0),(@cau,'B','propose',0),(@cau,'C','proposing',0),(@cau,'D','proposed',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,78);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The technician tested the machine to ensure it was working ____.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','properly',1),(@cau,'B','properties',0),(@cau,'C','proper',0),(@cau,'D','property',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,79);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The store is located ____ the bank and the post office.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','among',0),(@cau,'B','across',0),(@cau,'C','between',1),(@cau,'D','inside',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,80);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Mr. Lee has ____ finished the annual report.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','already',1),(@cau,'B','soon will',0),(@cau,'C','every',0),(@cau,'D','yet to',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,81);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'We cannot process the order ____ we receive payment.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','during',0),(@cau,'B','until',1),(@cau,'C','despite',0),(@cau,'D','without',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,82);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'A new branch is scheduled ____ next spring.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','opens',0),(@cau,'B','to open',1),(@cau,'C','opened',0),(@cau,'D','opening',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,83);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'This product is designed for ____ use.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','day',0),(@cau,'B','daily',1),(@cau,'C','days',0),(@cau,'D','a day of',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,84);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please read the contract ____ before signing it.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','carefully',1),(@cau,'B','cares',0),(@cau,'C','care',0),(@cau,'D','careful',0);

-- Part ID 6
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,6,6);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (6,'Read the text. Choose the best answer for each blank.','Staff notice · Longer hours

Our café will (131) ____ its opening hours in July. Employees can now enjoy (132) ____ evening meals on site. The kitchen has added new dishes. (133) ____ Please send us your comments (134) ____ the end of July.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,85);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 131.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','extend',1),(@cau,'B','extension',0),(@cau,'C','extends',0),(@cau,'D','extended',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 132.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','theirs',0),(@cau,'B','them',0),(@cau,'C','their',1),(@cau,'D','they',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best sentence for blank 133.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The café has no kitchen.',0),(@cau,'B','All meals have been cancelled.',0),(@cau,'C','The menu has never changed.',0),(@cau,'D','These include salads and sandwiches.',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 134.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','until of',0),(@cau,'B','from at',0),(@cau,'C','at to',0),(@cau,'D','by',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (6,'Read the text. Choose the best answer for each blank.','Customer service · Order confirmation

Thank you for (135) ____ our store. Your order has been (136) ____. (137) ____ A tracking number is included so that you can follow your package (138) ____.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,86);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 135.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','choosing',1),(@cau,'B','choose',0),(@cau,'C','choice',0),(@cau,'D','chose',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 136.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','ships',0),(@cau,'B','ship',0),(@cau,'C','shipping it',0),(@cau,'D','shipped',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best sentence for blank 137.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','It should arrive within three days.',1),(@cau,'B','The café will close soon.',0),(@cau,'C','Please place your first order.',0),(@cau,'D','We have closed your account.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 138.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','online',1),(@cau,'B','a website',0),(@cau,'C','online of',0),(@cau,'D','to online',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (6,'Read the text. Choose the best answer for each blank.','Invitation · Open day

The college is pleased (139) ____ you to its open day. Visitors will (140) ____ a tour of the campus. Space is limited. (141) ____ We look forward to (142) ____ you on Saturday.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,87);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 139.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','invites',0),(@cau,'B','invitation',0),(@cau,'C','to invite',1),(@cau,'D','inviting to',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 140.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','receiving',0),(@cau,'B','receive',1),(@cau,'C','received',0),(@cau,'D','receives',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best sentence for blank 141.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Please register in advance.',1),(@cau,'B','The campus has closed permanently.',0),(@cau,'C','All tours have been cancelled.',0),(@cau,'D','No registration will ever be accepted.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 142.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','seeing',1),(@cau,'B','saw',0),(@cau,'C','see',0),(@cau,'D','sees',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (6,'Read the text. Choose the best answer for each blank.','Facilities · Elevator maintenance

The main elevator will be (143) ____ on Tuesday. Please (144) ____ the stairs near reception. (145) ____ We apologize for any inconvenience this work may (146) ____.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,88);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 143.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','unavailable',1),(@cau,'B','availability',0),(@cau,'C','unavailability of',0),(@cau,'D','avail',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 144.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','using',0),(@cau,'B','used',0),(@cau,'C','use',1),(@cau,'D','uses',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best sentence for blank 145.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','We are hiring accountants.',0),(@cau,'B','The cafeteria has a new chef.',0),(@cau,'C','A second elevator is available near the rear entrance.',1),(@cau,'D','The meeting starts at noon.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 146.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','causing',0),(@cau,'B','cause',1),(@cau,'C','caused',0),(@cau,'D','causes',0);

-- Part ID 7
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,7,7);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','Harbor Arts Center  /  Open House

Join us on April 12 from 10 a.m. to 4 p.m. for our annual open house. In the morning, visitors can explore the new studios. After a short lunch break, participants will work in small groups.

To attend, please reserve a seat online at least two days in advance. We will provide art supplies at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,89);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To hire a manager',0),(@cau,'B','To announce a relocation',0),(@cau,'C','To invite people to an open house',1),(@cau,'D','To report a delay',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Buy a monthly pass',0),(@cau,'B','Reserve a seat online',1),(@cau,'C','Visit the city hall',0),(@cau,'D','Send a bank statement',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Art supplies',1),(@cau,'B','Accommodation',0),(@cau,'C','Lunch',0),(@cau,'D','Transportation',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','Elm Street Library  /  Writing Workshop

Join us on March 18 from 10 a.m. to 4 p.m. for our annual writing workshop. In the morning, authors will discuss their first novels. After a short lunch break, participants will work in small groups.

To attend, please email the library at least two days in advance. We will provide notebooks at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,90);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To report a delay',0),(@cau,'B','To invite people to a writing workshop',1),(@cau,'C','To hire a manager',0),(@cau,'D','To announce a relocation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Buy a monthly pass',0),(@cau,'B','Visit the city hall',0),(@cau,'C','Email the library',1),(@cau,'D','Send a bank statement',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Lunch',0),(@cau,'B','Accommodation',0),(@cau,'C','Transportation',0),(@cau,'D','Notebooks',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','West Park Club  /  Cycling Event

Join us on May 20 from 10 a.m. to 4 p.m. for our annual cycling event. In the morning, a coach will lead a ride through the park. After a short lunch break, participants will work in small groups.

To attend, please complete a safety form at least two days in advance. We will provide helmets at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,91);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To invite people to a cycling event',1),(@cau,'B','To hire a manager',0),(@cau,'C','To report a delay',0),(@cau,'D','To announce a relocation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Complete a safety form',1),(@cau,'B','Visit the city hall',0),(@cau,'C','Send a bank statement',0),(@cau,'D','Buy a monthly pass',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Helmets',1),(@cau,'B','Transportation',0),(@cau,'C','Accommodation',0),(@cau,'D','Lunch',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','Oakwood Hotel  /  Cooking Demonstration

Join us on June 8 from 10 a.m. to 4 p.m. for our annual cooking demonstration. In the morning, the head chef will prepare three dishes. After a short lunch break, participants will work in small groups.

To attend, please call the front desk at least two days in advance. We will provide recipe cards at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,92);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To announce a relocation',0),(@cau,'B','To report a delay',0),(@cau,'C','To invite people to a cooking demonstration',1),(@cau,'D','To hire a manager',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Visit the city hall',0),(@cau,'B','Send a bank statement',0),(@cau,'C','Call the front desk',1),(@cau,'D','Buy a monthly pass',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Recipe cards',1),(@cau,'B','Accommodation',0),(@cau,'C','Lunch',0),(@cau,'D','Transportation',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','City Museum  /  Guided Tour

Join us on May 24 from 10 a.m. to 4 p.m. for our annual guided tour. In the morning, a historian will explain the new exhibit. After a short lunch break, participants will work in small groups.

To attend, please book at reception at least two days in advance. We will provide audio guides at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,93);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To announce a relocation',0),(@cau,'B','To report a delay',0),(@cau,'C','To hire a manager',0),(@cau,'D','To invite people to a guided tour',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Buy a monthly pass',0),(@cau,'B','Book at reception',1),(@cau,'C','Visit the city hall',0),(@cau,'D','Send a bank statement',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Accommodation',0),(@cau,'B','Lunch',0),(@cau,'C','Transportation',0),(@cau,'D','Audio guides',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','North Pier Studio  /  Photography Class

Join us on July 15 from 10 a.m. to 4 p.m. for our annual photography class. In the morning, a photographer will demonstrate outdoor lighting. After a short lunch break, participants will work in small groups.

To attend, please register by phone at least two days in advance. We will provide tripods at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,94);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To announce a relocation',0),(@cau,'B','To invite people to a photography class',1),(@cau,'C','To hire a manager',0),(@cau,'D','To report a delay',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Visit the city hall',0),(@cau,'B','Register by phone',1),(@cau,'C','Send a bank statement',0),(@cau,'D','Buy a monthly pass',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Accommodation',0),(@cau,'B','Lunch',0),(@cau,'C','Transportation',0),(@cau,'D','Tripods',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','Lakeview College  /  Career Fair

Join us on August 19 from 10 a.m. to 4 p.m. for our annual career fair. In the morning, local employers will meet graduates. After a short lunch break, participants will work in small groups.

To attend, please send a résumé at least two days in advance. We will provide name tags at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,95);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To report a delay',0),(@cau,'B','To hire a manager',0),(@cau,'C','To invite people to a career fair',1),(@cau,'D','To announce a relocation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Send a bank statement',0),(@cau,'B','Buy a monthly pass',0),(@cau,'C','Visit the city hall',0),(@cau,'D','Send a résumé',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Accommodation',0),(@cau,'B','Name tags',1),(@cau,'C','Transportation',0),(@cau,'D','Lunch',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','Green Lane Nursery  /  Gardening Seminar

Join us on March 11 from 10 a.m. to 4 p.m. for our annual gardening seminar. In the morning, a specialist will discuss indoor plants. After a short lunch break, participants will work in small groups.

To attend, please sign up at the store at least two days in advance. We will provide seeds at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,96);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To announce a relocation',0),(@cau,'B','To invite people to a gardening seminar',1),(@cau,'C','To hire a manager',0),(@cau,'D','To report a delay',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Sign up at the store',1),(@cau,'B','Send a bank statement',0),(@cau,'C','Buy a monthly pass',0),(@cau,'D','Visit the city hall',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Transportation',0),(@cau,'B','Lunch',0),(@cau,'C','Accommodation',0),(@cau,'D','Seeds',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','Central Theater  /  Acting Workshop

Join us on April 6 from 10 a.m. to 4 p.m. for our annual acting workshop. In the morning, cast members will share rehearsal techniques. After a short lunch break, participants will work in small groups.

To attend, please contact the director at least two days in advance. We will provide scripts at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,97);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To invite people to an acting workshop',1),(@cau,'B','To announce a relocation',0),(@cau,'C','To report a delay',0),(@cau,'D','To hire a manager',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Buy a monthly pass',0),(@cau,'B','Contact the director',1),(@cau,'C','Visit the city hall',0),(@cau,'D','Send a bank statement',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Accommodation',0),(@cau,'B','Lunch',0),(@cau,'C','Scripts',1),(@cau,'D','Transportation',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the notice and answer the questions.','Riverside Office  /  Training Day

Join us on July 2 from 10 a.m. to 4 p.m. for our annual training day. In the morning, team leaders will explain the new software. After a short lunch break, participants will work in small groups.

To attend, please notify a supervisor at least two days in advance. We will provide laptops at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,98);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','To announce a relocation',0),(@cau,'B','To hire a manager',0),(@cau,'C','To report a delay',0),(@cau,'D','To invite people to a training day',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Visit the city hall',0),(@cau,'B','Notify a supervisor',1),(@cau,'C','Buy a monthly pass',0),(@cau,'D','Send a bank statement',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the documents together and answer the questions.','From: Kim Park
To: Summit Supply
Subject: Order 530

We ordered twelve office chairs for our training room. The original delivery was scheduled for Monday, but the floor is being repaired. Could you bring the order on Wednesday instead?
---
From: Summit Supply
To: Kim Park
Subject: Re: Order 530

We have arranged the new date you requested. The driver will arrive at 9 a.m. Please have someone available to sign for the order. We will use the entrance on West Road.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,99);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What did Mr. or Ms. Park order?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Wooden tables',0),(@cau,'B','Carpets',0),(@cau,'C','Office chairs',1),(@cau,'D','Phone chargers',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A driver is ill.',0),(@cau,'B','The price has increased.',0),(@cau,'C','A shipment was lost.',0),(@cau,'D','The floor is under repair.',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Tuesday',0),(@cau,'B','Monday',0),(@cau,'C','Thursday',0),(@cau,'D','Wednesday',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Arrange for a signature',1),(@cau,'B','Return a package',0),(@cau,'C','Pick up the order',0),(@cau,'D','Pay an extra fee',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','West Road',1),(@cau,'B','East Drive',0),(@cau,'C','Garden Row',0),(@cau,'D','York Boulevard',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the documents together and answer the questions.','From: John Park
To: Summit Supply
Subject: Order 531

We ordered twelve desk lamps for our design studio. The original delivery was scheduled for Tuesday, but the floor is being repaired. Could you bring the order on Thursday instead?
---
From: Summit Supply
To: John Park
Subject: Re: Order 531

We have arranged the new date you requested. The driver will arrive at 9 a.m. Please have someone available to sign for the order. We will use the entrance on Harbor Lane.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,100);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What did Mr. or Ms. Park order?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Phone chargers',0),(@cau,'B','Wooden tables',0),(@cau,'C','Desk lamps',1),(@cau,'D','Carpets',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A shipment was lost.',0),(@cau,'B','The price has increased.',0),(@cau,'C','The floor is under repair.',1),(@cau,'D','A driver is ill.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Monday',0),(@cau,'B','Saturday',0),(@cau,'C','Thursday',1),(@cau,'D','Tuesday',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Arrange for a signature',1),(@cau,'B','Pick up the order',0),(@cau,'C','Return a package',0),(@cau,'D','Pay an extra fee',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','East Drive',0),(@cau,'B','York Boulevard',0),(@cau,'C','Garden Row',0),(@cau,'D','Harbor Lane',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the documents together and answer the questions.','From: Mary Park
To: Summit Supply
Subject: Order 532

We ordered twelve filing cabinets for our records department. The original delivery was scheduled for Wednesday, but the floor is being repaired. Could you bring the order on Friday instead?
---
From: Summit Supply
To: Mary Park
Subject: Re: Order 532

We have arranged the new date you requested. The driver will arrive at 9 a.m. Please have someone available to sign for the order.
---
Driver instructions  /  Order 532

Use the entrance on Hill Street. Contact Mary Park if the gate is locked.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,101);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What did Mr. or Ms. Park order?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Filing cabinets',1),(@cau,'B','Carpets',0),(@cau,'C','Wooden tables',0),(@cau,'D','Phone chargers',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A shipment was lost.',0),(@cau,'B','The floor is under repair.',1),(@cau,'C','The price has increased.',0),(@cau,'D','A driver is ill.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Thursday',0),(@cau,'B','Friday',1),(@cau,'C','Tuesday',0),(@cau,'D','Monday',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Pick up the order',0),(@cau,'B','Arrange for a signature',1),(@cau,'C','Pay an extra fee',0),(@cau,'D','Return a package',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Hill Street',1),(@cau,'B','Garden Row',0),(@cau,'C','York Boulevard',0),(@cau,'D','East Drive',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the documents together and answer the questions.','From: Alex Park
To: Summit Supply
Subject: Order 533

We ordered twelve display stands for our exhibition hall. The original delivery was scheduled for Thursday, but the floor is being repaired. Could you bring the order on Saturday instead?
---
From: Summit Supply
To: Alex Park
Subject: Re: Order 533

We have arranged the new date you requested. The driver will arrive at 9 a.m. Please have someone available to sign for the order.
---
Driver instructions  /  Order 533

Use the entrance on River Avenue. Contact Alex Park if the gate is locked.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,102);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What did Mr. or Ms. Park order?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Carpets',0),(@cau,'B','Display stands',1),(@cau,'C','Wooden tables',0),(@cau,'D','Phone chargers',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','A shipment was lost.',0),(@cau,'B','The price has increased.',0),(@cau,'C','The floor is under repair.',1),(@cau,'D','A driver is ill.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Thursday',0),(@cau,'B','Saturday',1),(@cau,'C','Tuesday',0),(@cau,'D','Monday',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Arrange for a signature',1),(@cau,'B','Pay an extra fee',0),(@cau,'C','Pick up the order',0),(@cau,'D','Return a package',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','East Drive',0),(@cau,'B','River Avenue',1),(@cau,'C','York Boulevard',0),(@cau,'D','Garden Row',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (7,'Read the documents together and answer the questions.','From: Lee Park
To: Summit Supply
Subject: Order 534

We ordered twelve laptop computers for our sales office. The original delivery was scheduled for Friday, but the floor is being repaired. Could you bring the order on Sunday instead?
---
From: Summit Supply
To: Lee Park
Subject: Re: Order 534

We have arranged the new date you requested. The driver will arrive at 9 a.m. Please have someone available to sign for the order.
---
Driver instructions  /  Order 534

Use the entrance on Market Street. Contact Lee Park if the gate is locked.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,103);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What did Mr. or Ms. Park order?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Laptop computers',1),(@cau,'B','Phone chargers',0),(@cau,'C','Carpets',0),(@cau,'D','Wooden tables',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','The floor is under repair.',1),(@cau,'B','The price has increased.',0),(@cau,'C','A driver is ill.',0),(@cau,'D','A shipment was lost.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Tuesday',0),(@cau,'B','Sunday',1),(@cau,'C','Monday',0),(@cau,'D','Thursday',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Return a package',0),(@cau,'B','Pay an extra fee',0),(@cau,'C','Arrange for a signature',1),(@cau,'D','Pick up the order',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_code,option_text,is_correct) VALUES (@cau,'A','Garden Row',0),(@cau,'B','Market Street',1),(@cau,'C','East Drive',0),(@cau,'D','York Boulevard',0);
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
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (11,'Read the text aloud as clearly as possible.','Thank you for calling Green Valley Books. Our store is open daily until eight in the evening. To ask about an order, press one. To speak to a member of our events team, please press two.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,105);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Read the passage aloud.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);

-- Part ID 12
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,12,12);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (12,'Describe what you see in the picture in as much detail as you can.','','templates/uploads/mau/photo-09.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,106);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Describe the picture.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (12,'Describe what you see in the picture in as much detail as you can.','','templates/uploads/mau/photo-14.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,107);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Describe the picture.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);

-- Part ID 13
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,13,13);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (13,'Imagine that you are taking part in a survey about commuting.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,108);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How do you usually get to work or school?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How long does the trip take, and what do you do during it?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,@bo3);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What change would improve travel in your area? Give a reason.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,@bo3);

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
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'I heard lunch starts at eleven. Is that correct?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,@bo3);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please tell me about both afternoon sessions.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,@bo3);

-- Part ID 15
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,15,15);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (15,'State your opinion and support it with specific reasons and examples.','Consider your daily routine, the needs of your team and the time you spend traveling.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,110);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Would you prefer flexible working hours or a fixed daily schedule? Why?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo5);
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
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-12.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,112);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'map / on','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-11.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,113);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'table / arrange','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-01.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,114);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'office / glass','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-13.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,115);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'buildings / city','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);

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
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo4);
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
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo4);

-- Part ID 10
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,10,10);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image,audio) VALUES (10,'Write an essay. Support your opinion with reasons and examples. Aim for at least 300 words.','Some employers pay for professional training courses, while others give employees extra time to study independently. Which approach is more helpful for developing new skills?',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,118);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which approach do you prefer, and why?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo5);
INSERT INTO exams(title,description,created_by,created_at) VALUES ('TOEIC · Practice Test 01','219 câu · 4 kỹ năng · 200 phút. Đề minh họa, audio tổng hợp.',@gv,UTC_TIMESTAMP(3));
SET @ky = LAST_INSERT_ID();
INSERT INTO exam_sessions(exam_id,name,room,start_join_time,end_join_time,published_at)
VALUES (@ky,'Ca thực hành 219 câu','Online',UTC_TIMESTAMP(3) - INTERVAL 1 MINUTE,UTC_TIMESTAMP(3) + INTERVAL 30 DAY,UTC_TIMESTAMP(3) - INTERVAL 2 MINUTE);
SET @ca = LAST_INSERT_ID();
INSERT INTO session_tests(session_id,test_id) VALUES (@ca,@de);
INSERT INTO session_candidates(session_id,candidate_id,exam_code) VALUES (@ca,@ts,'EH21901');
INSERT INTO exam_session_grader(exam_session_id,grader_id) VALUES (@ca,@gv);

-- Bộ chấm của câu trong đề mẫu cũng là gợi ý khi chọn câu từ ngân hàng.
UPDATE questions q JOIN test_questions tq ON tq.question_id = q.id
SET q.criteria_set_id = tq.criteria_set_id
WHERE tq.criteria_set_id IS NOT NULL;

-- Bài Nói đã nộp và công bố điểm. Bản ghi là âm thanh tổng hợp từ micro giả.
-- Ca này tách riêng để tài khoản thí sinh vẫn làm được đề 219 câu từ đầu.
SET @cau_noi = (SELECT q.id FROM questions q JOIN question_groups g ON g.id = q.question_group_id
    JOIN parts p ON p.id = g.part_id WHERE p.skill_id = 4 ORDER BY q.id LIMIT 1);
SET @nhom_noi = (SELECT question_group_id FROM questions WHERE id = @cau_noi);
SET @part_noi = (SELECT part_id FROM question_groups WHERE id = @nhom_noi);
SET @bo_noi = (SELECT criteria_set_id FROM questions WHERE id = @cau_noi);
INSERT INTO tests (title, created_by, created_at) VALUES ('Kiểm tra ghi âm phần Nói', @gv, UTC_TIMESTAMP(3));
SET @de_noi = LAST_INSERT_ID();
INSERT INTO test_skills (test_id, skill_id, position, limit_time) VALUES (@de_noi, 4, 1, 120);
SET @kn_noi = LAST_INSERT_ID();
INSERT INTO test_sections (test_skill_id, part_id, position) VALUES (@kn_noi, @part_noi, 1);
SET @phan_noi = LAST_INSERT_ID();
INSERT INTO test_groups (test_section_id, question_group_id, position) VALUES (@phan_noi, @nhom_noi, 1);
SET @cum_noi = LAST_INSERT_ID();
INSERT INTO test_questions (group_id, question_id, position, criteria_set_id) VALUES (@cum_noi, @cau_noi, 1, @bo_noi);
SET @vi_tri_noi = LAST_INSERT_ID();
INSERT INTO exam_sessions (exam_id, name, room, start_join_time, end_join_time, published_at)
VALUES (@ky, 'Ca kiểm tra bản ghi đã nộp', 'Online', UTC_TIMESTAMP(3)-INTERVAL 3 DAY,
    UTC_TIMESTAMP(3)-INTERVAL 1 DAY, UTC_TIMESTAMP(3)-INTERVAL 4 DAY);
SET @ca_noi = LAST_INSERT_ID();
INSERT INTO session_tests (session_id, test_id) VALUES (@ca_noi, @de_noi);
SET @ca_de_noi = LAST_INSERT_ID();
INSERT INTO exam_session_grader (exam_session_id, grader_id) VALUES (@ca_noi, @gv);
INSERT INTO session_candidates (session_id, candidate_id, exam_code) VALUES (@ca_noi, @ts, 'EH219AUDIO');
SET @ca_ts_noi = LAST_INSERT_ID();
SET @mo_noi = UTC_TIMESTAMP(3)-INTERVAL 2 DAY;
SET @nop_noi = @mo_noi+INTERVAL 60 SECOND;
INSERT INTO submissions (session_candidate_id, session_test_id, status, started_at, deadline_at, submitted_at)
VALUES (@ca_ts_noi, @ca_de_noi, 'submitted', @mo_noi, @mo_noi+INTERVAL 120 SECOND, @nop_noi);
SET @luot_noi = LAST_INSERT_ID();
INSERT INTO submission_skills (submission_id, skill_id, status, started_at, deadline_at, ended_at)
VALUES (@luot_noi, @kn_noi, 'complete', @mo_noi, @mo_noi+INTERVAL 120 SECOND, @nop_noi);
INSERT INTO submission_items (submission_id, test_question_id, display_position) VALUES (@luot_noi, @vi_tri_noi, 1);
SET @item_noi = LAST_INSERT_ID();
INSERT INTO answers (submission_item_id, audio, updated_at)
VALUES (@item_noi, FROM_BASE64(CONCAT(
    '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',
    't4b3gQHxgdc='
)), @nop_noi);
INSERT INTO attempt_item_grades (submission_item_id, criteria_set_id, grader_id, raw_score, comment, graded_at)
VALUES (@item_noi, @bo_noi, @gv, 2, 'Điểm và âm thanh dùng để kiểm tra chức năng phát lại.', @nop_noi);
INSERT INTO grades (submission_id, skill, status, raw_score, max_score, grader_id, graded_at, published_at)
SELECT @luot_noi, 4, 'final', 2, max_raw, @gv, @nop_noi, @nop_noi FROM criteria_sets WHERE id = @bo_noi;

COMMIT;
