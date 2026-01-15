-- =========================================
-- KHÁ 1: ĐĂNG BÀI VIẾT MỚI TRÊN MẠNG XÃ HỘI
-- =========================================

CREATE DATABASE IF NOT EXISTS social_network;
USE social_network;

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    posts_count INT DEFAULT 0
);

CREATE TABLE posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

INSERT INTO users (username) VALUES
('linhptit'),
('anhcoder');

START TRANSACTION;

INSERT INTO posts (user_id, content)
VALUES (1, 'Đây là bài viết đầu tiên của Linh');

UPDATE users
SET posts_count = posts_count + 1
WHERE user_id = 1;

COMMIT;

-- Kiểm tra kết quả
SELECT * FROM users;
SELECT * FROM posts;

START TRANSACTION;

INSERT INTO posts (user_id, content)
VALUES (99, 'Bài viết gây lỗi');

UPDATE users
SET posts_count = posts_count + 1
WHERE user_id = 99;

-- Nếu có lỗi xảy ra → rollback
ROLLBACK;

-- Kiểm tra lại dữ liệu (không thay đổi)
SELECT * FROM users;
SELECT * FROM posts;
