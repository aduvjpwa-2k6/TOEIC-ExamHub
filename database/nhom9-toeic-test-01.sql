-- Bổ sung bộ tư liệu TOEIC Test 01 vào nhom9. Chạy một lần.
-- Nguồn đối soát nằm trong docs/toeic-test-01-du-lieu.json.
-- Tệp này thêm đề và ca mới, giữ nguyên các đề và lượt thi đã tồn tại.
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

INSERT INTO exams (title,description,created_by,created_at)
VALUES ('TOEIC Test 01 · Tư liệu mới','Hai ca thực hành dùng cùng bộ Nghe và Đọc mới. Ca 219 câu bổ sung 19 câu Nói và Viết từ đề mẫu trước.',@test01_teacher,UTC_TIMESTAMP(3));
SET @test01_exam=LAST_INSERT_ID();
SET @test01_now=UTC_TIMESTAMP(3);
INSERT INTO exam_sessions (exam_id,name,room,start_join_time,end_join_time,published_at)
VALUES (@test01_exam,'Ca Nghe và Đọc · 200 câu','Online',@test01_now-INTERVAL 1 MINUTE,@test01_now+INTERVAL 30 DAY,@test01_now-INTERVAL 2 MINUTE);
SET @test01_session_lr=LAST_INSERT_ID();
INSERT INTO exam_sessions (exam_id,name,room,start_join_time,end_join_time,published_at)
VALUES (@test01_exam,'Ca bốn kỹ năng · 219 câu','Online',@test01_now-INTERVAL 1 MINUTE,@test01_now+INTERVAL 30 DAY,@test01_now-INTERVAL 2 MINUTE);
SET @test01_session_four=LAST_INSERT_ID();
INSERT INTO session_tests(session_id,test_id) VALUES (@test01_session_lr,@test01_lr),(@test01_session_four,@test01_four);
INSERT INTO session_candidates(session_id,candidate_id,exam_code)
VALUES (@test01_session_lr,@test01_candidate,'TEST01LR200'),(@test01_session_four,@test01_candidate,'TEST01FULL219');
INSERT INTO exam_session_grader(exam_session_id,grader_id) VALUES (@test01_session_four,@test01_teacher);
COMMIT;
