-- Chỉ nhập một lần sau database.sql trong cơ sở dữ liệu học tập mới.
-- Ba tài khoản mẫu dùng cùng mật khẩu Toeic123!
SET NAMES utf8mb4;
START TRANSACTION;
SET @mat_khau = '$2y$10$lTs9tHeGdNyVEMHac0vKdeK1reU0FO/t6unAAp0tsyF1V/fR9HLia';
INSERT INTO users (id, username, password_hash, full_name, role, created_at) VALUES
(1,'admin',@mat_khau,'Quản trị hệ thống','admin',UTC_TIMESTAMP(3)),
(2,'giangvien',@mat_khau,'Nguyễn Minh Anh','lecturer',UTC_TIMESTAMP(3)),
(3,'thisinh',@mat_khau,'Trần Hoàng Nam','candidate',UTC_TIMESTAMP(3));

COMMIT;
-- Nhập de-219-cau.sql để tạo TOEIC · Practice Test 01.
