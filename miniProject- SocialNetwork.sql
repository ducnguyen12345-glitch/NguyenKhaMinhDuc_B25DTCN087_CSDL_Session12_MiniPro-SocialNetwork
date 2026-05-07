CREATE DATABASE social_network_db;
USE social_network_db;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
	FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE friends (
    user_id INT NOT NULL,
    friend_id INT NOT NULL,
    status VARCHAR(20) CHECK (status IN ('pending', 'accepted')),
    PRIMARY KEY (user_id, friend_id),
	CHECK (user_id != friend_id),
	FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
	FOREIGN KEY (friend_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE likes (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    PRIMARY KEY (user_id, post_id),
	FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
	FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

INSERT INTO users(username, password, email)
VALUES
('user01', '123', 'user01@gmail.com'),
('user02', '123', 'user02@gmail.com'),
('user03', '123', 'user03@gmail.com');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Hello everyone'),
(2, 'My first post'),
(3, 'Good morning');

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Hay qua'),
(1, 3, 'Tuyet voi'),
(2, 1, 'Chuc mung');

INSERT INTO likes(user_id, post_id)
VALUES
(1, 2),
(2, 1),
(3, 1);

INSERT INTO friends(user_id, friend_id, status)
VALUES
(1, 2, 'accepted'),
(1, 3, 'accepted'),
(2, 3, 'pending');

-- REQ-06: Tối ưu hóa Newsfeed
CREATE INDEX idx_post_created_at
ON posts(created_at);

-- REQ-07: Xóa dữ liệu phân tầng (Cascade Delete)
DELETE FROM users
WHERE user_id = 1;

-- REQ-01: Hiển thị hồ sơ người dùng an toàn
-- Điều kiện ràng buộc: Khung nhìn này tuyệt đối không được chứa cột password. 
-- Chỉ bao gồm: user_id, username, email, created_at.
CREATE VIEW vw_userinfo AS
SELECT
    user_id,
    username,
    email,
    created_at
FROM users;

SELECT * FROM vw_userinfo;

-- REQ-02: Báo cáo tương tác bài viết
CREATE VIEW vw_poststatistics AS
SELECT
    p.post_id,
    p.content,
    u.username,
    COUNT(DISTINCT l.user_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments
FROM posts p
JOIN users u ON p.user_id = u.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
GROUP BY
    p.post_id,
    p.content,
    u.username;

SELECT * FROM vw_poststatistics;

-- REQ-03: Đăng ký người dùng mới
DELIMITER $$
CREATE PROCEDURE RegisterUser(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    DECLARE email_count INT;

    SELECT COUNT(*)
    INTO email_count
    FROM users
    WHERE email = p_email;

    IF email_count > 0 THEN
        SET MESSAGE_TEXT = 'Email da duoc su dung';
    ELSE
        INSERT INTO users(username, password, email)
        VALUES(p_username, p_password, p_email);
    END IF;

END $$
DELIMITER ;

CALL RegisterUser('nguyenvana', '123456', 'vana@gmail.com');

DELIMITER $$

CREATE PROCEDURE CreatePost(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_post_id INT
)
BEGIN
    INSERT INTO posts(user_id, content)
    VALUES(p_user_id, p_content);

    SET p_post_id = LAST_INSERT_ID();
END $$

DELIMITER ;

CALL CreatePost(1, 'Xin chao moi nguoi', @new_post_id);

SELECT @new_post_id;

-- REQ-05: Lấy danh sách bạn bè phân trang 
DELIMITER $$

CREATE PROCEDURE GetFriendList(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN

    SELECT
        u.username,
        u.email
    FROM friends f
    JOIN users u ON f.friend_id = u.user_id
    WHERE f.user_id = p_user_id AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;

END $$

DELIMITER ;

CALL GetFriendList(1, 5, 0);