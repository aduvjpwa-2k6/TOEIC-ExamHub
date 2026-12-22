-- Chạy một lần trên CSDL đã tạo bằng phiên bản database.sql cũ.
ALTER TABLE questions
    ADD COLUMN default_criteria_set_id BIGINT UNSIGNED NULL,
    ADD CONSTRAINT fk_questions_default_criteria
        FOREIGN KEY (default_criteria_set_id) REFERENCES criteria_sets(id);
