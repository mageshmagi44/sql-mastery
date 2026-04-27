-- ============================================================
-- CHAPTER 3: CREATE TABLE & SCHEMA DESIGN
-- ============================================================

-- 1. Simple table
CREATE TABLE categories (
    id   INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Table with all constraint types
CREATE TABLE users (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    username     VARCHAR(50) UNIQUE NOT NULL,
    email        VARCHAR(150) UNIQUE NOT NULL,
    full_name    VARCHAR(100),
    age          INT CHECK (age >= 13 AND age <= 120),
    gender       CHAR(1) CHECK (gender IN ('M','F','O')),
    balance      DECIMAL(12,2) DEFAULT 0.00,
    is_active    BOOLEAN DEFAULT TRUE,
    role         VARCHAR(20) DEFAULT 'user',
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 3. Table with foreign key (parent must exist first)
CREATE TABLE posts (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT NOT NULL,
    title       VARCHAR(200) NOT NULL,
    content     TEXT,
    views       INT DEFAULT 0,
    published   BOOLEAN DEFAULT FALSE,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    -- ON DELETE CASCADE: if user is deleted, their posts are deleted too
    -- ON DELETE RESTRICT: prevents deleting user if they have posts
    -- ON DELETE SET NULL: sets user_id to NULL when user is deleted
);

-- 4. Table with composite primary key
CREATE TABLE likes (
    user_id  INT,
    post_id  INT,
    liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id),  -- one user can like each post once
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
);

-- 5. INSERT some data
INSERT INTO users (username, email, full_name, age) VALUES
('magesh',  'magesh@ex.com', 'Magesh V',  28),
('ravi',    'ravi@ex.com',   'Ravi K',    34),
('priya',   'priya@ex.com',  'Priya R',   26);

INSERT INTO posts (user_id, title, content, published) VALUES
(1, 'My First Post',  'Hello world!',      TRUE),
(1, 'Learning SQL',   'SQL is awesome!',   TRUE),
(2, 'Node.js Tips',   'Use async/await.',  FALSE);

-- 6. ALTER TABLE demo
ALTER TABLE users ADD COLUMN phone VARCHAR(20);
ALTER TABLE users ADD COLUMN city VARCHAR(50) DEFAULT 'Unknown';
-- ALTER TABLE users DROP COLUMN gender;  -- uncomment to run

-- 7. Show table structure
DESCRIBE users;   -- MySQL
-- \d users       -- PostgreSQL

-- 8. Copy table structure + data
CREATE TABLE users_backup AS SELECT * FROM users;
SELECT 'Backup rows:', COUNT(*) FROM users_backup;

-- Cleanup
DROP TABLE IF EXISTS likes, posts, users_backup, users, categories;
