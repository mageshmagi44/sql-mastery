-- ============================================================
-- CHAPTER 20: INDEXES
-- ============================================================

-- 1. See existing indexes on our tables
SHOW INDEX FROM customers;
SHOW INDEX FROM employees;
SHOW INDEX FROM orders;

-- 2. EXPLAIN a query BEFORE adding indexes
EXPLAIN SELECT * FROM customers WHERE city = 'Chennai';
-- Look for: type=ALL (full scan), rows=10 (scans all 10 rows)

-- 3. Add an index on city
CREATE INDEX idx_customer_city ON customers(city);
SHOW INDEX FROM customers;

-- 4. EXPLAIN same query AFTER index
EXPLAIN SELECT * FROM customers WHERE city = 'Chennai';
-- Now: type=ref, key=idx_customer_city, rows=1-3 (much better!)

-- 5. Composite index (department + salary)
EXPLAIN SELECT * FROM employees WHERE department_id = 1 AND salary > 70000;
CREATE INDEX idx_emp_dept_salary ON employees(department_id, salary);
EXPLAIN SELECT * FROM employees WHERE department_id = 1 AND salary > 70000;

-- 6. Index on foreign key columns (should always be indexed)
CREATE INDEX idx_order_customer ON orders(customer_id);
CREATE INDEX idx_orderitem_order   ON order_items(order_id);
CREATE INDEX idx_orderitem_product ON order_items(product_id);
CREATE INDEX idx_emp_dept ON employees(department_id);
CREATE INDEX idx_emp_manager ON employees(manager_id);

-- 7. EXPLAIN a JOIN query
EXPLAIN
SELECT c.name, o.total
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE c.city = 'Chennai';

-- 8. Unique index
CREATE UNIQUE INDEX idx_unique_email ON customers(email);
-- Unique index = both fast lookups AND data integrity

-- 9. FULLTEXT index for searching (MySQL)
CREATE TABLE articles (
    id      INT AUTO_INCREMENT PRIMARY KEY,
    title   VARCHAR(200),
    content TEXT,
    FULLTEXT idx_search (title, content)
);
INSERT INTO articles (title, content) VALUES
('MySQL Tutorial',    'Learn MySQL from scratch. MySQL is a popular database.'),
('Node.js Guide',     'Node.js backend development with Express and MongoDB.'),
('SQL Performance',   'Query optimization, indexes, and EXPLAIN in MySQL.');

-- Full-text search
SELECT id, title
FROM articles
WHERE MATCH(title, content) AGAINST('MySQL database' IN NATURAL LANGUAGE MODE);

-- Boolean mode full-text search
SELECT id, title
FROM articles
WHERE MATCH(title, content) AGAINST('+MySQL -Node' IN BOOLEAN MODE);

-- 10. Show all indexes
SELECT
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    NON_UNIQUE,
    INDEX_TYPE
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_NAME, INDEX_NAME;

-- 11. Drop an index
DROP INDEX idx_customer_city ON customers;
-- ALTER TABLE customers DROP INDEX idx_customer_city;  -- alternative syntax

-- Cleanup
DROP TABLE IF EXISTS articles;
