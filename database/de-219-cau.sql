-- Seed lưu trữ của đề cũ. Phần Nghe cần gói tư liệu cũ từ lịch sử Git.
-- Để cài bộ mẫu đang dùng, nhập nhom9.sql.
-- Tạo ca mới, không cập nhật hay xóa đề cũ.
SET NAMES utf8mb4;
START TRANSACTION;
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
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-02.jpg','templates/uploads/mau/track-001.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,1);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Several chairs are arranged around a table.',1),(@cau,'B. Boxes are stacked on a chair.',0),(@cau,'C. People are entering an elevator.',0),(@cau,'D. The windows are being washed.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-03.jpg','templates/uploads/mau/track-002.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,2);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A woman is washing dishes.',0),(@cau,'B. A cup has fallen on the floor.',0),(@cau,'C. People are holding cups of coffee.',1),(@cau,'D. A waiter is setting the table.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-04.jpg','templates/uploads/mau/track-003.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,3);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A bookcase is being moved.',0),(@cau,'B. A librarian is closing a door.',0),(@cau,'C. Books are lined up on shelves.',1),(@cau,'D. A man is reading a newspaper.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-08.jpg','templates/uploads/mau/track-004.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,4);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A screen is being cleaned.',0),(@cau,'B. A man is carrying a printer.',0),(@cau,'C. Someone is pointing at a laptop screen.',1),(@cau,'D. A computer is in a box.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-15.jpg','templates/uploads/mau/track-005.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,5);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A bus is passing a truck.',0),(@cau,'B. A man is repairing a bicycle.',0),(@cau,'C. A group is riding bicycles.',1),(@cau,'D. Cyclists are crossing a bridge on foot.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (1,'Look at the photograph. Listen to four statements and select the best description.','','templates/uploads/mau/photo-16.jpg','templates/uploads/mau/track-006.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,6);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which statement best describes the photograph?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Passengers are boarding a train.',0),(@cau,'B. Workers are loading luggage.',0),(@cau,'C. A plane is parked by a gate.',0),(@cau,'D. An airplane wing can be seen above the clouds.',1);

-- Part ID 2
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,2,2);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-007.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,7);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. I met him yesterday.',0),(@cau,'B. On Friday.',0),(@cau,'C. In room twelve.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-008.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,8);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. In the mail room.',0),(@cau,'B. Tomorrow morning.',1),(@cau,'C. About ten pages.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-009.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,9);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. About five thousand dollars.',0),(@cau,'B. An annual report.',0),(@cau,'C. The finance director.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-010.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,10);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At the airport.',0),(@cau,'B. By train.',0),(@cau,'C. Twice a month.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-011.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,11);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At three thirty.',0),(@cau,'B. I like the team.',0),(@cau,'C. Yes, please.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-012.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,12);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. In the lobby.',0),(@cau,'B. At noon tomorrow.',0),(@cau,'C. To confirm my reservation.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-013.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,13);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Sure, give me a minute.',1),(@cau,'B. Across the street.',0),(@cau,'C. They cost ten dollars.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-014.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,14);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Number fifteen.',1),(@cau,'B. At the bus station.',0),(@cau,'C. Every hour.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-015.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,15);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Three boxes of paper.',0),(@cau,'B. A delivery truck.',0),(@cau,'C. Yes, I signed for it.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-016.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,16);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At six.',0),(@cau,'B. The door is open.',0),(@cau,'C. On your desk.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-017.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,17);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Twelve dollars.',1),(@cau,'B. Until midnight.',0),(@cau,'C. Only on weekdays.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-018.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,18);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Tomorrow works better.',1),(@cau,'B. Two sandwiches.',0),(@cau,'C. A meeting room.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-019.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,19);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Next Tuesday.',0),(@cau,'B. Our new designer.',1),(@cau,'C. At the design studio.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-020.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,20);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At nine tonight.',1),(@cau,'B. The manager does.',0),(@cau,'C. Behind the bank.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-021.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,21);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A large hotel.',0),(@cau,'B. By the window.',0),(@cau,'C. The guests have gone upstairs.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-022.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,22);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A pencil case.',0),(@cau,'B. The ink is blue.',0),(@cau,'C. Here you are.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-023.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,23);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A window seat.',0),(@cau,'B. To Chicago.',0),(@cau,'C. Six fifteen.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-024.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,24);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Just a short walk away.',1),(@cau,'B. The next train.',0),(@cau,'C. At eight exactly.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-025.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,25);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A full day.',0),(@cau,'B. Through a friend.',1),(@cau,'C. In the cafeteria.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-026.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,26);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Behind the building.',1),(@cau,'B. The blue car.',0),(@cau,'C. On Monday.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-027.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,27);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. In the conference room.',0),(@cau,'B. I emailed it this morning.',1),(@cau,'C. The voice was quiet.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-028.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,28);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A new sales proposal.',1),(@cau,'B. By bus.',0),(@cau,'C. Very often.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-029.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,29);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A table near the door.',0),(@cau,'B. Let''s wait for Sam.',1),(@cau,'C. My order number.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-030.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,30);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Call the maintenance team.',1),(@cau,'B. It weighs a lot.',0),(@cau,'C. At the factory.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (2,'Listen to the question or statement and the three responses. Choose A, B or C.','',NULL,'templates/uploads/mau/track-031.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,31);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Select the best response.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At the reception desk.',0),(@cau,'B. A week from now.',0),(@cau,'C. Because of heavy rain.',1);

-- Part ID 3
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,3,3);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-032.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,32);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Training session',1),(@cau,'B. A building renovation',0),(@cau,'C. A holiday cruise',0),(@cau,'D. A safety inspection',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The elevator',0),(@cau,'B. The emergency exit',0),(@cau,'C. The projector',1),(@cau,'D. The air conditioner',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A delivery truck',0),(@cau,'B. More invitations',0),(@cau,'C. A larger room',1),(@cau,'D. A floor plan',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-033.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,33);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A safety inspection',0),(@cau,'B. A holiday cruise',0),(@cau,'C. A building renovation',0),(@cau,'D. Product launch',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The microphone',1),(@cau,'B. The elevator',0),(@cau,'C. The air conditioner',0),(@cau,'D. The emergency exit',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Extra chairs',1),(@cau,'B. A floor plan',0),(@cau,'C. A delivery truck',0),(@cau,'D. More invitations',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-034.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,34);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A building renovation',0),(@cau,'B. Client meeting',1),(@cau,'C. A safety inspection',0),(@cau,'D. A holiday cruise',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The air conditioner',0),(@cau,'B. The emergency exit',0),(@cau,'C. The laptop',1),(@cau,'D. The elevator',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A delivery truck',0),(@cau,'B. More invitations',0),(@cau,'C. A floor plan',0),(@cau,'D. A taxi',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-035.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,35);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A holiday cruise',0),(@cau,'B. A safety inspection',0),(@cau,'C. Art exhibition',1),(@cau,'D. A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The elevator',0),(@cau,'B. The emergency exit',0),(@cau,'C. The camera',1),(@cau,'D. The air conditioner',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. More invitations',0),(@cau,'B. A delivery truck',0),(@cau,'C. A floor plan',0),(@cau,'D. A lighting kit',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-036.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,36);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A holiday cruise',0),(@cau,'B. Cooking class',1),(@cau,'C. A safety inspection',0),(@cau,'D. A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The elevator',0),(@cau,'B. The air conditioner',0),(@cau,'C. The emergency exit',0),(@cau,'D. The oven',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A box of aprons',1),(@cau,'B. More invitations',0),(@cau,'C. A floor plan',0),(@cau,'D. A delivery truck',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-037.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,37);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Sales conference',1),(@cau,'B. A safety inspection',0),(@cau,'C. A holiday cruise',0),(@cau,'D. A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The elevator',0),(@cau,'B. The printer',1),(@cau,'C. The emergency exit',0),(@cau,'D. The air conditioner',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A delivery truck',0),(@cau,'B. A floor plan',0),(@cau,'C. More invitations',0),(@cau,'D. Printed programs',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-038.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,38);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Charity concert',1),(@cau,'B. A safety inspection',0),(@cau,'C. A building renovation',0),(@cau,'D. A holiday cruise',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The air conditioner',0),(@cau,'B. The guitar',1),(@cau,'C. The emergency exit',0),(@cau,'D. The elevator',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. More invitations',0),(@cau,'B. A sound technician',1),(@cau,'C. A floor plan',0),(@cau,'D. A delivery truck',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-039.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,39);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A holiday cruise',0),(@cau,'B. Job fair',1),(@cau,'C. A safety inspection',0),(@cau,'D. A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The air conditioner',0),(@cau,'B. The display screen',1),(@cau,'C. The emergency exit',0),(@cau,'D. The elevator',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A delivery truck',0),(@cau,'B. Name tags',1),(@cau,'C. A floor plan',0),(@cau,'D. More invitations',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-040.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,40);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A building renovation',0),(@cau,'B. A safety inspection',0),(@cau,'C. Team picnic',1),(@cau,'D. A holiday cruise',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The elevator',0),(@cau,'B. The air conditioner',0),(@cau,'C. The emergency exit',0),(@cau,'D. The cooler',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A picnic table',1),(@cau,'B. A delivery truck',0),(@cau,'C. More invitations',0),(@cau,'D. A floor plan',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-041.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,41);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A holiday cruise',0),(@cau,'B. Board meeting',1),(@cau,'C. A safety inspection',0),(@cau,'D. A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The speakerphone',1),(@cau,'B. The air conditioner',0),(@cau,'C. The emergency exit',0),(@cau,'D. The elevator',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. More invitations',0),(@cau,'B. A quiet office',1),(@cau,'C. A floor plan',0),(@cau,'D. A delivery truck',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-042.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,42);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A safety inspection',0),(@cau,'B. A holiday cruise',0),(@cau,'C. Fitness workshop',1),(@cau,'D. A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The emergency exit',0),(@cau,'B. The air conditioner',0),(@cau,'C. The elevator',0),(@cau,'D. The timer',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. More invitations',0),(@cau,'B. A delivery truck',0),(@cau,'C. Ten yoga mats',1),(@cau,'D. A floor plan',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-043.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,43);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A safety inspection',0),(@cau,'B. Award ceremony',1),(@cau,'C. A holiday cruise',0),(@cau,'D. A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The elevator',0),(@cau,'B. The emergency exit',0),(@cau,'C. The air conditioner',0),(@cau,'D. The video camera',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A delivery truck',0),(@cau,'B. A photographer',1),(@cau,'C. A floor plan',0),(@cau,'D. More invitations',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (3,'Listen to the conversation and answer the three questions.','',NULL,'templates/uploads/mau/track-044.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,44);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What are the speakers preparing for?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A holiday cruise',0),(@cau,'B. Staff lunch',1),(@cau,'C. A safety inspection',0),(@cau,'D. A building renovation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What has the woman already checked?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The elevator',0),(@cau,'B. The coffee machine',1),(@cau,'C. The emergency exit',0),(@cau,'D. The air conditioner',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is still needed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. More invitations',0),(@cau,'B. A delivery truck',0),(@cau,'C. A floor plan',0),(@cau,'D. A vegetarian menu',1);

-- Part ID 4
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,4,4);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-045.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,45);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a museum',1),(@cau,'B. At a bank',0),(@cau,'C. At a factory',0),(@cau,'D. At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the west entrance closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. An exhibition',0),(@cau,'B. Repairs',1),(@cau,'C. A fire drill',0),(@cau,'D. A trade fair',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Four p.m.',1),(@cau,'B. Nine p.m.',0),(@cau,'C. Ten a.m.',0),(@cau,'D. Noon',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-046.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,46);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a farm',0),(@cau,'B. At a factory',0),(@cau,'C. At a station',1),(@cau,'D. At a bank',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the ticket office closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A fire drill',0),(@cau,'B. A trade fair',0),(@cau,'C. Staff training',1),(@cau,'D. An exhibition',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Noon',0),(@cau,'B. Nine p.m.',0),(@cau,'C. Ten a.m.',0),(@cau,'D. Six p.m.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-047.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,47);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a sports center',1),(@cau,'B. At a farm',0),(@cau,'C. At a factory',0),(@cau,'D. At a bank',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the swimming pool closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Maintenance',1),(@cau,'B. A fire drill',0),(@cau,'C. An exhibition',0),(@cau,'D. A trade fair',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Nine p.m.',0),(@cau,'B. Two p.m.',1),(@cau,'C. Ten a.m.',0),(@cau,'D. Noon',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-048.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,48);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a factory',0),(@cau,'B. At a library',1),(@cau,'C. At a farm',0),(@cau,'D. At a bank',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the reading room closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A private event',1),(@cau,'B. An exhibition',0),(@cau,'C. A trade fair',0),(@cau,'D. A fire drill',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Nine p.m.',0),(@cau,'B. Three p.m.',1),(@cau,'C. Noon',0),(@cau,'D. Ten a.m.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-049.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,49);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a hotel',1),(@cau,'B. At a bank',0),(@cau,'C. At a factory',0),(@cau,'D. At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the rooftop terrace closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. An exhibition',0),(@cau,'B. A trade fair',0),(@cau,'C. Strong winds',1),(@cau,'D. A fire drill',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Noon',0),(@cau,'B. Five p.m.',1),(@cau,'C. Ten a.m.',0),(@cau,'D. Nine p.m.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-050.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,50);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a bank',0),(@cau,'B. At a farm',0),(@cau,'C. At an airport',1),(@cau,'D. At a factory',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the business lounge closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A fire drill',0),(@cau,'B. An exhibition',0),(@cau,'C. A trade fair',0),(@cau,'D. Cleaning',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Seven p.m.',1),(@cau,'B. Nine p.m.',0),(@cau,'C. Noon',0),(@cau,'D. Ten a.m.',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-051.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,51);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a factory',0),(@cau,'B. At a shopping mall',1),(@cau,'C. At a bank',0),(@cau,'D. At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the food court closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. An exhibition',0),(@cau,'B. A power outage',1),(@cau,'C. A fire drill',0),(@cau,'D. A trade fair',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Ten a.m.',0),(@cau,'B. Nine p.m.',0),(@cau,'C. One p.m.',1),(@cau,'D. Noon',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-052.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,52);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a theater',1),(@cau,'B. At a bank',0),(@cau,'C. At a factory',0),(@cau,'D. At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the main hall closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A trade fair',0),(@cau,'B. A rehearsal',1),(@cau,'C. An exhibition',0),(@cau,'D. A fire drill',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Nine p.m.',0),(@cau,'B. Ten a.m.',0),(@cau,'C. Eight p.m.',1),(@cau,'D. Noon',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-053.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,53);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a farm',0),(@cau,'B. At a college',1),(@cau,'C. At a bank',0),(@cau,'D. At a factory',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the computer lab closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. An equipment upgrade',1),(@cau,'B. A fire drill',0),(@cau,'C. A trade fair',0),(@cau,'D. An exhibition',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Nine p.m.',0),(@cau,'B. Noon',0),(@cau,'C. Ten a.m.',0),(@cau,'D. Four p.m.',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (4,'Listen to the announcement and answer the three questions.','',NULL,'templates/uploads/mau/track-054.mp3');
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,54);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Where is the announcement being made?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. At a hospital',1),(@cau,'B. At a factory',0),(@cau,'C. At a bank',0),(@cau,'D. At a farm',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is the visitor parking area closed?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. An exhibition',0),(@cau,'B. A trade fair',0),(@cau,'C. Construction work',1),(@cau,'D. A fire drill',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'When will it reopen?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Noon',0),(@cau,'B. Nine p.m.',0),(@cau,'C. Six p.m.',1),(@cau,'D. Ten a.m.',0);
INSERT INTO test_skills(test_id,skill_id,position,limit_time) VALUES (@de,2,2,4500);
SET @kn = LAST_INSERT_ID();

-- Part ID 5
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,5,5);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,55);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please submit your expense report ____ Friday at the latest.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. by',1),(@cau,'B. between',0),(@cau,'C. while',0),(@cau,'D. onto',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,56);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The new software processes requests more ____ than before.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. efficiency',0),(@cau,'B. efficiencies',0),(@cau,'C. efficiently',1),(@cau,'D. efficient',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,57);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'All employees must ____ their identification cards at the gate.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. showing',0),(@cau,'B. show',1),(@cau,'C. shown',0),(@cau,'D. shows',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,58);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The office has been in this building ____ 2015.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. since',1),(@cau,'B. for',0),(@cau,'C. on',0),(@cau,'D. during',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,59);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Sales increased ____ the company launched its new website.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. after',1),(@cau,'B. despite',0),(@cau,'C. during',0),(@cau,'D. unless',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,60);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The director thanked everyone for ____ support.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. they',0),(@cau,'B. their',1),(@cau,'C. theirs',0),(@cau,'D. them',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,61);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'We need a larger room to ____ all the guests.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. accommodating',0),(@cau,'B. accommodation',0),(@cau,'C. accommodate',1),(@cau,'D. accommodated',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,62);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The main entrance will be closed ____ the renovations.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. while',0),(@cau,'B. until after they',0),(@cau,'C. once',0),(@cau,'D. during',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,63);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please call the front desk if you need further ____.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. assist',0),(@cau,'B. assisted',0),(@cau,'C. assisting',0),(@cau,'D. assistance',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,64);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'This is the ____ popular item in our catalog.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. most',1),(@cau,'B. many',0),(@cau,'C. much',0),(@cau,'D. more',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,65);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Our manager is responsible ____ hiring new staff.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. to',0),(@cau,'B. by',0),(@cau,'C. from',0),(@cau,'D. for',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,66);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'A confirmation email will ____ to every applicant.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. sending',0),(@cau,'B. be sending it',0),(@cau,'C. send',0),(@cau,'D. be sent',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,67);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Visitors can park in ____ of the two lots.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. either',1),(@cau,'B. every',0),(@cau,'C. another',0),(@cau,'D. both of',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,68);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The safety committee ____ once a month.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. meets',1),(@cau,'B. to meet',0),(@cau,'C. meeting',0),(@cau,'D. meetings',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,69);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The delivery was delayed ____ heavy traffic.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. in case',0),(@cau,'B. because of',1),(@cau,'C. although',0),(@cau,'D. since it',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,70);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Our accounting team works ____ with the purchasing department.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. closing',0),(@cau,'B. closeness',0),(@cau,'C. closely',1),(@cau,'D. closed',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,71);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The instructions are available in both English ____ Spanish.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. but',0),(@cau,'B. and',1),(@cau,'C. or',0),(@cau,'D. nor',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,72);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Ms. Jones looks forward to ____ the new team.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. meeting',1),(@cau,'B. met',0),(@cau,'C. meets',0),(@cau,'D. meet',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,73);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The shipment arrived two days ____ than expected.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. earlier',1),(@cau,'B. early',0),(@cau,'C. more early',0),(@cau,'D. earliest',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,74);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The company offers a discount to customers ____ order online.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. who',1),(@cau,'B. whose',0),(@cau,'C. which they',0),(@cau,'D. where',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,75);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please remember ____ the conference room after use.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. locks',0),(@cau,'B. to lock',1),(@cau,'C. lock',0),(@cau,'D. locked',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,76);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The library will extend ____ opening hours in June.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. it''s',0),(@cau,'B. its',1),(@cau,'C. itself',0),(@cau,'D. it',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,77);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Several changes were ____ at the meeting yesterday.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. proposal',0),(@cau,'B. propose',0),(@cau,'C. proposing',0),(@cau,'D. proposed',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,78);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The technician tested the machine to ensure it was working ____.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. properly',1),(@cau,'B. properties',0),(@cau,'C. proper',0),(@cau,'D. property',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,79);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'The store is located ____ the bank and the post office.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. among',0),(@cau,'B. across',0),(@cau,'C. between',1),(@cau,'D. inside',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,80);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Mr. Lee has ____ finished the annual report.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. already',1),(@cau,'B. soon will',0),(@cau,'C. every',0),(@cau,'D. yet to',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,81);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'We cannot process the order ____ we receive payment.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. during',0),(@cau,'B. until',1),(@cau,'C. despite',0),(@cau,'D. without',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,82);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'A new branch is scheduled ____ next spring.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. opens',0),(@cau,'B. to open',1),(@cau,'C. opened',0),(@cau,'D. opening',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,83);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'This product is designed for ____ use.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. day',0),(@cau,'B. daily',1),(@cau,'C. days',0),(@cau,'D. a day of',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (5,'Choose the word or phrase that best completes the sentence.','',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,84);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Please read the contract ____ before signing it.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. carefully',1),(@cau,'B. cares',0),(@cau,'C. care',0),(@cau,'D. careful',0);

-- Part ID 6
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,6,6);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (6,'Read the text. Choose the best answer for each blank.','Staff notice · Longer hours

Our café will (131) ____ its opening hours in July. Employees can now enjoy (132) ____ evening meals on site. The kitchen has added new dishes. (133) ____ Please send us your comments (134) ____ the end of July.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,85);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 131.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. extend',1),(@cau,'B. extension',0),(@cau,'C. extends',0),(@cau,'D. extended',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 132.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. theirs',0),(@cau,'B. them',0),(@cau,'C. their',1),(@cau,'D. they',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best sentence for blank 133.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The café has no kitchen.',0),(@cau,'B. All meals have been cancelled.',0),(@cau,'C. The menu has never changed.',0),(@cau,'D. These include salads and sandwiches.',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 134.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. until of',0),(@cau,'B. from at',0),(@cau,'C. at to',0),(@cau,'D. by',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (6,'Read the text. Choose the best answer for each blank.','Customer service · Order confirmation

Thank you for (135) ____ our store. Your order has been (136) ____. (137) ____ A tracking number is included so that you can follow your package (138) ____.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,86);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 135.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. choosing',1),(@cau,'B. choose',0),(@cau,'C. choice',0),(@cau,'D. chose',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 136.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. ships',0),(@cau,'B. ship',0),(@cau,'C. shipping it',0),(@cau,'D. shipped',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best sentence for blank 137.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. It should arrive within three days.',1),(@cau,'B. The café will close soon.',0),(@cau,'C. Please place your first order.',0),(@cau,'D. We have closed your account.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 138.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. online',1),(@cau,'B. a website',0),(@cau,'C. online of',0),(@cau,'D. to online',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (6,'Read the text. Choose the best answer for each blank.','Invitation · Open day

The college is pleased (139) ____ you to its open day. Visitors will (140) ____ a tour of the campus. Space is limited. (141) ____ We look forward to (142) ____ you on Saturday.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,87);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 139.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. invites',0),(@cau,'B. invitation',0),(@cau,'C. to invite',1),(@cau,'D. inviting to',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 140.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. receiving',0),(@cau,'B. receive',1),(@cau,'C. received',0),(@cau,'D. receives',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best sentence for blank 141.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Please register in advance.',1),(@cau,'B. The campus has closed permanently.',0),(@cau,'C. All tours have been cancelled.',0),(@cau,'D. No registration will ever be accepted.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 142.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. seeing',1),(@cau,'B. saw',0),(@cau,'C. see',0),(@cau,'D. sees',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (6,'Read the text. Choose the best answer for each blank.','Facilities · Elevator maintenance

The main elevator will be (143) ____ on Tuesday. Please (144) ____ the stairs near reception. (145) ____ We apologize for any inconvenience this work may (146) ____.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,88);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 143.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. unavailable',1),(@cau,'B. availability',0),(@cau,'C. unavailability of',0),(@cau,'D. avail',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 144.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. using',0),(@cau,'B. used',0),(@cau,'C. use',1),(@cau,'D. uses',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best sentence for blank 145.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. We are hiring accountants.',0),(@cau,'B. The cafeteria has a new chef.',0),(@cau,'C. A second elevator is available near the rear entrance.',1),(@cau,'D. The meeting starts at noon.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Choose the best completion for blank 146.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. causing',0),(@cau,'B. cause',1),(@cau,'C. caused',0),(@cau,'D. causes',0);

-- Part ID 7
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,7,7);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','Harbor Arts Center  /  Open House

Join us on April 12 from 10 a.m. to 4 p.m. for our annual open house. In the morning, visitors can explore the new studios. After a short lunch break, participants will work in small groups.

To attend, please reserve a seat online at least two days in advance. We will provide art supplies at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,89);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To hire a manager',0),(@cau,'B. To announce a relocation',0),(@cau,'C. To invite people to an open house',1),(@cau,'D. To report a delay',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Buy a monthly pass',0),(@cau,'B. Reserve a seat online',1),(@cau,'C. Visit the city hall',0),(@cau,'D. Send a bank statement',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Art supplies',1),(@cau,'B. Accommodation',0),(@cau,'C. Lunch',0),(@cau,'D. Transportation',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','Elm Street Library  /  Writing Workshop

Join us on March 18 from 10 a.m. to 4 p.m. for our annual writing workshop. In the morning, authors will discuss their first novels. After a short lunch break, participants will work in small groups.

To attend, please email the library at least two days in advance. We will provide notebooks at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,90);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To report a delay',0),(@cau,'B. To invite people to a writing workshop',1),(@cau,'C. To hire a manager',0),(@cau,'D. To announce a relocation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Buy a monthly pass',0),(@cau,'B. Visit the city hall',0),(@cau,'C. Email the library',1),(@cau,'D. Send a bank statement',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Lunch',0),(@cau,'B. Accommodation',0),(@cau,'C. Transportation',0),(@cau,'D. Notebooks',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','West Park Club  /  Cycling Event

Join us on May 20 from 10 a.m. to 4 p.m. for our annual cycling event. In the morning, a coach will lead a ride through the park. After a short lunch break, participants will work in small groups.

To attend, please complete a safety form at least two days in advance. We will provide helmets at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,91);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To invite people to a cycling event',1),(@cau,'B. To hire a manager',0),(@cau,'C. To report a delay',0),(@cau,'D. To announce a relocation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Complete a safety form',1),(@cau,'B. Visit the city hall',0),(@cau,'C. Send a bank statement',0),(@cau,'D. Buy a monthly pass',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Helmets',1),(@cau,'B. Transportation',0),(@cau,'C. Accommodation',0),(@cau,'D. Lunch',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','Oakwood Hotel  /  Cooking Demonstration

Join us on June 8 from 10 a.m. to 4 p.m. for our annual cooking demonstration. In the morning, the head chef will prepare three dishes. After a short lunch break, participants will work in small groups.

To attend, please call the front desk at least two days in advance. We will provide recipe cards at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,92);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To announce a relocation',0),(@cau,'B. To report a delay',0),(@cau,'C. To invite people to a cooking demonstration',1),(@cau,'D. To hire a manager',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Visit the city hall',0),(@cau,'B. Send a bank statement',0),(@cau,'C. Call the front desk',1),(@cau,'D. Buy a monthly pass',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Recipe cards',1),(@cau,'B. Accommodation',0),(@cau,'C. Lunch',0),(@cau,'D. Transportation',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','City Museum  /  Guided Tour

Join us on May 24 from 10 a.m. to 4 p.m. for our annual guided tour. In the morning, a historian will explain the new exhibit. After a short lunch break, participants will work in small groups.

To attend, please book at reception at least two days in advance. We will provide audio guides at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,93);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To announce a relocation',0),(@cau,'B. To report a delay',0),(@cau,'C. To hire a manager',0),(@cau,'D. To invite people to a guided tour',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Buy a monthly pass',0),(@cau,'B. Book at reception',1),(@cau,'C. Visit the city hall',0),(@cau,'D. Send a bank statement',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Accommodation',0),(@cau,'B. Lunch',0),(@cau,'C. Transportation',0),(@cau,'D. Audio guides',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','North Pier Studio  /  Photography Class

Join us on July 15 from 10 a.m. to 4 p.m. for our annual photography class. In the morning, a photographer will demonstrate outdoor lighting. After a short lunch break, participants will work in small groups.

To attend, please register by phone at least two days in advance. We will provide tripods at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,94);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To announce a relocation',0),(@cau,'B. To invite people to a photography class',1),(@cau,'C. To hire a manager',0),(@cau,'D. To report a delay',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Visit the city hall',0),(@cau,'B. Register by phone',1),(@cau,'C. Send a bank statement',0),(@cau,'D. Buy a monthly pass',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Accommodation',0),(@cau,'B. Lunch',0),(@cau,'C. Transportation',0),(@cau,'D. Tripods',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','Lakeview College  /  Career Fair

Join us on August 19 from 10 a.m. to 4 p.m. for our annual career fair. In the morning, local employers will meet graduates. After a short lunch break, participants will work in small groups.

To attend, please send a résumé at least two days in advance. We will provide name tags at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,95);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To report a delay',0),(@cau,'B. To hire a manager',0),(@cau,'C. To invite people to a career fair',1),(@cau,'D. To announce a relocation',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Send a bank statement',0),(@cau,'B. Buy a monthly pass',0),(@cau,'C. Visit the city hall',0),(@cau,'D. Send a résumé',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Accommodation',0),(@cau,'B. Name tags',1),(@cau,'C. Transportation',0),(@cau,'D. Lunch',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','Green Lane Nursery  /  Gardening Seminar

Join us on March 11 from 10 a.m. to 4 p.m. for our annual gardening seminar. In the morning, a specialist will discuss indoor plants. After a short lunch break, participants will work in small groups.

To attend, please sign up at the store at least two days in advance. We will provide seeds at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,96);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To announce a relocation',0),(@cau,'B. To invite people to a gardening seminar',1),(@cau,'C. To hire a manager',0),(@cau,'D. To report a delay',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Sign up at the store',1),(@cau,'B. Send a bank statement',0),(@cau,'C. Buy a monthly pass',0),(@cau,'D. Visit the city hall',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Transportation',0),(@cau,'B. Lunch',0),(@cau,'C. Accommodation',0),(@cau,'D. Seeds',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','Central Theater  /  Acting Workshop

Join us on April 6 from 10 a.m. to 4 p.m. for our annual acting workshop. In the morning, cast members will share rehearsal techniques. After a short lunch break, participants will work in small groups.

To attend, please contact the director at least two days in advance. We will provide scripts at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,97);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To invite people to an acting workshop',1),(@cau,'B. To announce a relocation',0),(@cau,'C. To report a delay',0),(@cau,'D. To hire a manager',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Buy a monthly pass',0),(@cau,'B. Contact the director',1),(@cau,'C. Visit the city hall',0),(@cau,'D. Send a bank statement',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is provided free of charge?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Accommodation',0),(@cau,'B. Lunch',0),(@cau,'C. Scripts',1),(@cau,'D. Transportation',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the notice and answer the questions.','Riverside Office  /  Training Day

Join us on July 2 from 10 a.m. to 4 p.m. for our annual training day. In the morning, team leaders will explain the new software. After a short lunch break, participants will work in small groups.

To attend, please notify a supervisor at least two days in advance. We will provide laptops at no extra charge. Lunch is not included.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,98);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why was the notice written?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. To announce a relocation',0),(@cau,'B. To hire a manager',0),(@cau,'C. To report a delay',0),(@cau,'D. To invite people to a training day',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'How can someone take part?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Visit the city hall',0),(@cau,'B. Notify a supervisor',1),(@cau,'C. Buy a monthly pass',0),(@cau,'D. Send a bank statement',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the documents together and answer the questions.','From: Kim Park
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
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Wooden tables',0),(@cau,'B. Carpets',0),(@cau,'C. Office chairs',1),(@cau,'D. Phone chargers',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A driver is ill.',0),(@cau,'B. The price has increased.',0),(@cau,'C. A shipment was lost.',0),(@cau,'D. The floor is under repair.',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Tuesday',0),(@cau,'B. Monday',0),(@cau,'C. Thursday',0),(@cau,'D. Wednesday',1);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Arrange for a signature',1),(@cau,'B. Return a package',0),(@cau,'C. Pick up the order',0),(@cau,'D. Pay an extra fee',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. West Road',1),(@cau,'B. East Drive',0),(@cau,'C. Garden Row',0),(@cau,'D. York Boulevard',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the documents together and answer the questions.','From: John Park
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
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Phone chargers',0),(@cau,'B. Wooden tables',0),(@cau,'C. Desk lamps',1),(@cau,'D. Carpets',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A shipment was lost.',0),(@cau,'B. The price has increased.',0),(@cau,'C. The floor is under repair.',1),(@cau,'D. A driver is ill.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Monday',0),(@cau,'B. Saturday',0),(@cau,'C. Thursday',1),(@cau,'D. Tuesday',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Arrange for a signature',1),(@cau,'B. Pick up the order',0),(@cau,'C. Return a package',0),(@cau,'D. Pay an extra fee',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. East Drive',0),(@cau,'B. York Boulevard',0),(@cau,'C. Garden Row',0),(@cau,'D. Harbor Lane',1);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the documents together and answer the questions.','From: Mary Park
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
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Filing cabinets',1),(@cau,'B. Carpets',0),(@cau,'C. Wooden tables',0),(@cau,'D. Phone chargers',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A shipment was lost.',0),(@cau,'B. The floor is under repair.',1),(@cau,'C. The price has increased.',0),(@cau,'D. A driver is ill.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Thursday',0),(@cau,'B. Friday',1),(@cau,'C. Tuesday',0),(@cau,'D. Monday',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Pick up the order',0),(@cau,'B. Arrange for a signature',1),(@cau,'C. Pay an extra fee',0),(@cau,'D. Return a package',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Hill Street',1),(@cau,'B. Garden Row',0),(@cau,'C. York Boulevard',0),(@cau,'D. East Drive',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the documents together and answer the questions.','From: Alex Park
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
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Carpets',0),(@cau,'B. Display stands',1),(@cau,'C. Wooden tables',0),(@cau,'D. Phone chargers',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. A shipment was lost.',0),(@cau,'B. The price has increased.',0),(@cau,'C. The floor is under repair.',1),(@cau,'D. A driver is ill.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Thursday',0),(@cau,'B. Saturday',1),(@cau,'C. Tuesday',0),(@cau,'D. Monday',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Arrange for a signature',1),(@cau,'B. Pay an extra fee',0),(@cau,'C. Pick up the order',0),(@cau,'D. Return a package',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. East Drive',0),(@cau,'B. River Avenue',1),(@cau,'C. York Boulevard',0),(@cau,'D. Garden Row',0);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (7,'Read the documents together and answer the questions.','From: Lee Park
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
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Laptop computers',1),(@cau,'B. Phone chargers',0),(@cau,'C. Carpets',0),(@cau,'D. Wooden tables',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Why is a change necessary?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,2,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. The floor is under repair.',1),(@cau,'B. The price has increased.',0),(@cau,'C. A driver is ill.',0),(@cau,'D. A shipment was lost.',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'On which day will the order most likely arrive?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,3,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Tuesday',0),(@cau,'B. Sunday',1),(@cau,'C. Monday',0),(@cau,'D. Thursday',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'What is the customer asked to do?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,4,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Return a package',0),(@cau,'B. Pay an extra fee',0),(@cau,'C. Arrange for a signature',1),(@cau,'D. Pick up the order',0);
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Which entrance should the driver use?','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,5,NULL);
INSERT INTO question_options(question_id,option_text,is_correct) VALUES (@cau,'A. Garden Row',0),(@cau,'B. Market Street',1),(@cau,'C. East Drive',0),(@cau,'D. York Boulevard',0);
INSERT INTO test_skills(test_id,skill_id,position,limit_time) VALUES (@de,4,3,1200);
SET @kn = LAST_INSERT_ID();

-- Part ID 11
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,11,11);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (11,'Read the text aloud as clearly as possible.','Good morning, and welcome to the Riverside Hotel. Breakfast is served each morning from six to ten in the dining room. If you need a taxi to the airport, please speak to a member of our reception team the evening before you travel.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,104);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Read the passage aloud.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (11,'Read the text aloud as clearly as possible.','Thank you for calling Green Valley Books. Our store is open daily until eight in the evening. To ask about an order, press one. To speak to a member of our events team, please press two.',NULL,NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,105);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Read the passage aloud.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);

-- Part ID 12
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,12,12);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (12,'Describe what you see in the picture in as much detail as you can.','','templates/uploads/mau/photo-09.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,106);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Describe the picture.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (12,'Describe what you see in the picture in as much detail as you can.','','templates/uploads/mau/photo-14.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,107);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'Describe the picture.','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);

-- Part ID 13
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,13,13);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (13,'Imagine that you are taking part in a survey about commuting.','',NULL,NULL);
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
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (14,'Use the schedule to answer the caller’s questions.','Design Forum  /  June 14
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
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (15,'State your opinion and support it with specific reasons and examples.','Consider your daily routine, the needs of your team and the time you spend traveling.',NULL,NULL);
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
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-07.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,111);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'chair / near','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-12.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,112);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'map / on','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-11.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,113);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'table / arrange','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-01.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,114);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'office / glass','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (8,'Write one sentence about the picture using both words. You may change their forms or order.','','templates/uploads/mau/photo-13.jpg',NULL);
SET @nl = LAST_INSERT_ID();
INSERT INTO test_groups(test_section_id,question_group_id,position) VALUES (@part,@nl,115);
SET @nhom = LAST_INSERT_ID();
INSERT INTO questions(question_group_id,created_by,created_at,question_text,explanation) VALUES (@nl,@gv,UTC_TIMESTAMP(3),'buildings / city','');
SET @cau = LAST_INSERT_ID();
INSERT INTO test_questions(group_id,question_id,position,criteria_set_id) VALUES (@nhom,@cau,1,@bo3);

-- Part ID 9
INSERT INTO test_sections(test_skill_id,part_id,position) VALUES (@kn,9,9);
SET @part = LAST_INSERT_ID();
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (9,'Read the email and write a reply. You have 10 minutes.','From: Sara Green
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
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (9,'Read the email and write a reply. You have 10 minutes.','From: Andy Liu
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
INSERT INTO question_groups(part_id,instruction,passage_text,image_url,audio_url) VALUES (10,'Write an essay. Support your opinion with reasons and examples. Aim for at least 300 words.','Some employers pay for professional training courses, while others give employees extra time to study independently. Which approach is more helpful for developing new skills?',NULL,NULL);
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
COMMIT;
