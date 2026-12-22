-- MySQL 8.0.16 trở lên. Chọn cơ sở dữ liệu trống trước khi nhập.
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('admin','lecturer','candidate') NOT NULL DEFAULT 'candidate',
    is_active TINYINT(1) NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
    created_at DATETIME(3) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE skills (
    id INT PRIMARY KEY AUTO_INCREMENT,
    skill_code ENUM('listening','reading','writing','speaking') NOT NULL UNIQUE,
    skill_name VARCHAR(100) NOT NULL,
    instruction TEXT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE parts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    skill_id INT NOT NULL,
    part_number SMALLINT UNSIGNED NOT NULL CHECK (part_number BETWEEN 1 AND 7),
    instruction TEXT NULL,
    FOREIGN KEY (skill_id) REFERENCES skills(id),
    UNIQUE (skill_id, part_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE question_groups (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    part_id INT NOT NULL,
    passage_text TEXT NULL,
    audio_url VARCHAR(2048) NULL,
    image_url VARCHAR(2048) NULL,
    instruction TEXT NULL,
    FOREIGN KEY (part_id) REFERENCES parts(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE criteria_sets (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    set_code VARCHAR(64) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    max_raw DECIMAL(7,2) NOT NULL CHECK (max_raw > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE questions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    question_group_id BIGINT UNSIGNED NOT NULL,
    created_by INT NOT NULL,
    created_at DATETIME(3) NOT NULL,
    question_text TEXT NULL,
    explanation TEXT NULL,
    edited_at DATETIME(3) NULL,
    default_criteria_set_id BIGINT UNSIGNED NULL,
    FOREIGN KEY (question_group_id) REFERENCES question_groups(id),
    FOREIGN KEY (created_by) REFERENCES users(id),
    CONSTRAINT fk_questions_default_criteria FOREIGN KEY (default_criteria_set_id) REFERENCES criteria_sets(id),
    CHECK (edited_at >= created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE question_options (
    question_id INT NOT NULL,
    option_text TEXT NULL,
    is_correct TINYINT(1) NOT NULL DEFAULT 0 CHECK (is_correct IN (0,1)),
    FOREIGN KEY (question_id) REFERENCES questions(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE criteria (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    set_id BIGINT UNSIGNED NOT NULL,
    position SMALLINT UNSIGNED NOT NULL CHECK (position > 0),
    name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    max_score DECIMAL(7,2) NOT NULL CHECK (max_score > 0),
    FOREIGN KEY (set_id) REFERENCES criteria_sets(id),
    UNIQUE (set_id, position)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE tests (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    created_by INT NOT NULL,
    created_at DATETIME(3) NOT NULL,
    FOREIGN KEY (created_by) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE test_skills (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    test_id INT NOT NULL,
    skill_id INT NOT NULL,
    position SMALLINT UNSIGNED NOT NULL CHECK (position > 0),
    limit_time INT UNSIGNED NOT NULL CHECK (limit_time > 0),
    FOREIGN KEY (test_id) REFERENCES tests(id),
    UNIQUE (test_id, skill_id),
    FOREIGN KEY (skill_id) REFERENCES skills(id),
    UNIQUE (test_id, position)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE test_sections (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    test_skill_id BIGINT UNSIGNED NOT NULL,
    part_id INT NOT NULL,
    position SMALLINT UNSIGNED NOT NULL CHECK (position > 0),
    FOREIGN KEY (test_skill_id) REFERENCES test_skills(id),
    UNIQUE (test_skill_id, part_id),
    FOREIGN KEY (part_id) REFERENCES parts(id),
    UNIQUE (test_skill_id, position)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE test_groups (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    test_section_id BIGINT UNSIGNED NOT NULL,
    question_group_id BIGINT UNSIGNED NOT NULL,
    position SMALLINT UNSIGNED NOT NULL CHECK (position > 0),
    FOREIGN KEY (test_section_id) REFERENCES test_sections(id),
    FOREIGN KEY (question_group_id) REFERENCES question_groups(id),
    UNIQUE (test_section_id, position)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE test_questions (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    group_id BIGINT UNSIGNED NOT NULL,
    question_id INT NOT NULL,
    position SMALLINT UNSIGNED NOT NULL CHECK (position > 0),
    criteria_set_id BIGINT UNSIGNED NULL,
    FOREIGN KEY (group_id) REFERENCES test_groups(id),
    FOREIGN KEY (question_id) REFERENCES questions(id),
    UNIQUE (group_id, question_id),
    UNIQUE (group_id, position),
    FOREIGN KEY (criteria_set_id) REFERENCES criteria_sets(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE exams (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    created_by INT NOT NULL,
    created_at DATETIME(3) NOT NULL,
    FOREIGN KEY (created_by) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE exam_sessions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    exam_id INT NOT NULL,
    name VARCHAR(150) NOT NULL,
    room VARCHAR(50) NULL,
    start_join_time DATETIME(3) NOT NULL,
    end_join_time DATETIME(3) NOT NULL,
    CHECK (end_join_time > start_join_time),
    published_at DATETIME(3) NULL,
    FOREIGN KEY (exam_id) REFERENCES exams(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE exam_session_grader (
    exam_session_id INT NOT NULL,
    grader_id INT NOT NULL,
    FOREIGN KEY (exam_session_id) REFERENCES exam_sessions(id),
    FOREIGN KEY (grader_id) REFERENCES users(id),
    PRIMARY KEY (exam_session_id, grader_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE session_tests (
    id INT PRIMARY KEY AUTO_INCREMENT,
    session_id INT NOT NULL,
    test_id INT NOT NULL,
    FOREIGN KEY (session_id) REFERENCES exam_sessions(id),
    FOREIGN KEY (test_id) REFERENCES tests(id),
    UNIQUE (session_id, test_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE session_candidates (
    id INT PRIMARY KEY AUTO_INCREMENT,
    session_id INT NOT NULL,
    candidate_id INT NOT NULL,
    exam_code VARCHAR(20) NOT NULL UNIQUE,
    FOREIGN KEY (session_id) REFERENCES exam_sessions(id),
    FOREIGN KEY (candidate_id) REFERENCES users(id),
    UNIQUE (session_id, candidate_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE submissions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    session_candidate_id INT NOT NULL,
    session_test_id INT NOT NULL,
    status ENUM('in_progress','submitted','expired') NOT NULL DEFAULT 'in_progress',
    started_at DATETIME(3) NOT NULL,
    deadline_at DATETIME(3) NULL,
    submitted_at DATETIME(3) NULL,
    FOREIGN KEY (session_candidate_id) REFERENCES session_candidates(id),
    FOREIGN KEY (session_test_id) REFERENCES session_tests(id),
    CHECK (deadline_at >= started_at),
    CHECK (submitted_at >= started_at),
    UNIQUE (session_candidate_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE submission_skills (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    submission_id INT NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    status ENUM('pending','active','complete','expired') NOT NULL DEFAULT 'pending',
    started_at DATETIME(3) NULL,
    deadline_at DATETIME(3) NULL,
    ended_at DATETIME(3) NULL,
    FOREIGN KEY (submission_id) REFERENCES submissions(id),
    FOREIGN KEY (skill_id) REFERENCES test_skills(id),
    UNIQUE (submission_id, skill_id),
    CHECK (deadline_at >= started_at),
    CHECK (ended_at >= started_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE submission_items (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    submission_id INT NOT NULL,
    test_question_id BIGINT UNSIGNED NOT NULL,
    display_position SMALLINT UNSIGNED NOT NULL CHECK (display_position > 0),
    FOREIGN KEY (submission_id) REFERENCES submissions(id),
    FOREIGN KEY (test_question_id) REFERENCES test_questions(id),
    UNIQUE (submission_id, test_question_id),
    UNIQUE (submission_id, display_position)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE answers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    submission_item_id BIGINT UNSIGNED NOT NULL UNIQUE,
    chosen_option CHAR(1) NULL CHECK (chosen_option IN ('A','B','C','D')),
    text_answer TEXT NULL,
    audio_asset_id BIGINT UNSIGNED NULL,
    updated_at DATETIME(3) NOT NULL,
    FOREIGN KEY (submission_item_id) REFERENCES submission_items(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE attempt_item_grades (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    submission_item_id BIGINT UNSIGNED NOT NULL,
    criteria_set_id BIGINT UNSIGNED NOT NULL,
    grader_id INT NOT NULL,
    raw_score DECIMAL(7,2) NOT NULL CHECK (raw_score >= 0),
    comment TEXT NULL,
    graded_at DATETIME(3) NOT NULL,
    FOREIGN KEY (submission_item_id) REFERENCES submission_items(id),
    FOREIGN KEY (criteria_set_id) REFERENCES criteria_sets(id),
    FOREIGN KEY (grader_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE grade_details (
    item_grade_id BIGINT UNSIGNED NOT NULL,
    criterion_id BIGINT UNSIGNED NOT NULL,
    score DECIMAL(7,2) NOT NULL CHECK (score >= 0),
    comment TEXT NULL,
    FOREIGN KEY (item_grade_id) REFERENCES attempt_item_grades(id),
    FOREIGN KEY (criterion_id) REFERENCES criteria(id),
    PRIMARY KEY (item_grade_id, criterion_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE grades (
    id INT PRIMARY KEY AUTO_INCREMENT,
    submission_id INT NOT NULL,
    skill INT NOT NULL,
    status ENUM('pending','final') NOT NULL DEFAULT 'pending',
    raw_score DECIMAL(8,2) NULL,
    max_score DECIMAL(8,2) NULL CHECK (max_score > 0),
    raw_score_scaled DECIMAL(8,2) NULL,
    max_score_scaled DECIMAL(8,2) NULL CHECK (max_score_scaled > 0),
    grader_id INT NULL,
    comment TEXT NULL,
    graded_at DATETIME(3) NULL,
    published_at DATETIME(3) NULL,
    FOREIGN KEY (submission_id) REFERENCES submissions(id),
    FOREIGN KEY (skill) REFERENCES skills(id),
    CHECK (raw_score >= 0 AND raw_score <= max_score),
    CHECK (raw_score_scaled >= 0 AND raw_score_scaled <= max_score_scaled),
    FOREIGN KEY (grader_id) REFERENCES users(id),
    CHECK (published_at >= graded_at),
    UNIQUE (submission_id, skill)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO skills (skill_code, skill_name) VALUES
('listening','Nghe'), ('reading','Đọc'), ('writing','Viết'), ('speaking','Nói');
INSERT INTO parts (skill_id, part_number, instruction) VALUES
(1,1,'Mô tả tranh'), (1,2,'Hỏi đáp'), (1,3,'Hội thoại'), (1,4,'Bài nói ngắn'),
(2,5,'Hoàn thành câu'), (2,6,'Hoàn thành đoạn'), (2,7,'Đọc hiểu'),
(3,1,'Viết câu theo tranh'), (3,2,'Phản hồi email'), (3,3,'Viết luận'),
(4,1,'Đọc thành tiếng'), (4,2,'Mô tả tranh'), (4,3,'Trả lời câu hỏi'),
(4,4,'Dùng thông tin cho sẵn'), (4,5,'Nêu quan điểm');
