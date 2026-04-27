-- ============================================================
-- CHAPTER 18: DELETE & TRUNCATE
-- ============================================================

-- Setup test data
CREATE TABLE test_data (id INT PRIMARY KEY, name VARCHAR(50), score INT);
INSERT INTO test_data VALUES (1,'A',50),(2,'B',80),(3,'C',30),(4,'D',90),(5,'E',20);

-- 1. DELETE with WHERE — specific rows
SELECT * FROM test_data;
DELETE FROM test_data WHERE id = 3;
SELECT * FROM test_data;

-- 2. DELETE with condition
DELETE FROM test_data WHERE score < 50;
SELECT * FROM test_data;

-- 3. DELETE with LIMIT (MySQL) — delete only first N matches
INSERT INTO test_data VALUES (6,'F',10),(7,'G',15),(8,'H',5);
DELETE FROM test_data WHERE score < 20 LIMIT 2;  -- delete at most 2 rows
SELECT * FROM test_data;

-- 4. DELETE with subquery
CREATE TABLE inactive_logs (id INT PRIMARY KEY, user_id INT, created_at DATE);
INSERT INTO inactive_logs VALUES (1,1,'2020-01-01'),(2,2,'2021-05-01'),(3,3,'2024-01-01');

-- Delete logs older than 3 years
DELETE FROM inactive_logs
WHERE created_at < DATE_SUB(CURDATE(), INTERVAL 3 YEAR);
SELECT * FROM inactive_logs;

-- 5. DELETE with JOIN (MySQL) — delete based on related table
CREATE TABLE temp_orders (id INT PRIMARY KEY, customer_id INT, total DECIMAL(10,2));
INSERT INTO temp_orders VALUES (1,1,100),(2,2,200),(3,99,300); -- id 99 doesn't exist in customers

-- Delete orders for non-existent customers
DELETE t FROM temp_orders t
LEFT JOIN customers c ON t.customer_id = c.id
WHERE c.id IS NULL;
SELECT * FROM temp_orders;

-- 6. TRUNCATE vs DELETE
-- TRUNCATE: removes all rows, resets AUTO_INCREMENT, cannot be rolled back (in MySQL)
-- DELETE:   can be filtered, can be rolled back, slower for full table wipes

CREATE TABLE big_temp LIKE customers;
INSERT INTO big_temp SELECT * FROM customers;
SELECT COUNT(*) AS before_truncate FROM big_temp;
TRUNCATE TABLE big_temp;
SELECT COUNT(*) AS after_truncate FROM big_temp;

-- 7. Safe DELETE pattern
-- Always SELECT first to see what you're about to delete!
SELECT id, name FROM customers WHERE city = 'Unknown';
-- DELETE FROM customers WHERE city = 'Unknown';  -- uncomment when sure

-- 8. Cascade delete (if FK constraint has ON DELETE CASCADE)
-- Deleting a customer will automatically delete their orders
-- (our schema has this set up)

-- Cleanup
DROP TABLE IF EXISTS test_data, inactive_logs, temp_orders, big_temp;
