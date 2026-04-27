-- ============================================================
-- CHAPTER 4: INSERT — Adding Data
-- Uses the tables created in Chapter 1 setup
-- ============================================================

-- 1. Basic INSERT — with all columns in order
INSERT INTO categories VALUES (1, 'Electronics'), (2, 'Furniture'), (3, 'Stationery');

-- 2. INSERT with named columns (RECOMMENDED — order doesn't matter)
INSERT INTO customers (id, name, email, city, age, joined_at)
VALUES (11, 'Test User', 'test@example.com', 'Chennai', 25, '2024-04-01');

-- 3. Insert multiple rows in ONE statement (faster)
INSERT INTO customers (id, name, email, city, age, joined_at) VALUES
(12, 'Alpha', 'alpha@ex.com', 'Pune',      30, '2024-04-10'),
(13, 'Beta',  'beta@ex.com',  'Kochi',     22, '2024-04-11'),
(14, 'Gamma', 'gamma@ex.com', 'Jaipur',    28, '2024-04-12');

SELECT 'After batch insert:' AS msg, COUNT(*) AS total FROM customers;

-- 4. Insert with DEFAULT values
CREATE TABLE tasks (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    title      VARCHAR(200) NOT NULL,
    status     VARCHAR(20)  DEFAULT 'pending',
    priority   VARCHAR(10)  DEFAULT 'medium',
    created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO tasks (title) VALUES ('Fix login bug');         -- uses all defaults
INSERT INTO tasks (title, priority) VALUES ('Deploy API', 'high'); -- override one
INSERT INTO tasks (title, status, priority) VALUES ('Write tests', 'in-progress', 'low');

SELECT * FROM tasks;

-- 5. INSERT ... SELECT (copy data between tables)
CREATE TABLE new_customers AS SELECT * FROM customers WHERE 1=0; -- empty copy

INSERT INTO new_customers SELECT * FROM customers WHERE age < 30;
SELECT 'Young customers copied:', COUNT(*) FROM new_customers;

-- 6. ON DUPLICATE KEY UPDATE (MySQL) — upsert pattern
INSERT INTO customers (id, name, email, city)
VALUES (11, 'Test Updated', 'updated@ex.com', 'Mumbai')
ON DUPLICATE KEY UPDATE name = VALUES(name), email = VALUES(email), city = VALUES(city);

SELECT id, name, email, city FROM customers WHERE id = 11;

-- 7. INSERT IGNORE — skip if duplicate key error
INSERT IGNORE INTO customers (id, name, email) VALUES (1, 'Will be skipped', 'dup@test.com');
-- This is silently skipped because id=1 already exists

-- 8. NULL values
INSERT INTO customers (id, name, email) VALUES (15, 'No Email', NULL);
-- email is NULL, city defaults to NULL too
SELECT id, name, email, city FROM customers WHERE id = 15;

-- Cleanup extras
DELETE FROM customers WHERE id IN (11,12,13,14,15);
DROP TABLE IF EXISTS tasks, new_customers, categories;
