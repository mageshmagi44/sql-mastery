-- ============================================================
-- CHAPTER 14: SELF JOIN & CROSS JOIN
-- ============================================================

-- 1. SELF JOIN — employee with their manager
SELECT
    e.id,
    e.name        AS employee,
    e.salary,
    m.name        AS manager,
    m.salary      AS manager_salary
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.id
ORDER BY m.name NULLS LAST, e.name;

-- 2. Employees who earn more than their manager
SELECT
    e.name        AS employee,
    e.salary      AS emp_salary,
    m.name        AS manager,
    m.salary      AS mgr_salary,
    e.salary - m.salary AS difference
FROM employees e
JOIN employees m ON e.manager_id = m.id
WHERE e.salary > m.salary;

-- 3. CROSS JOIN — generate all size × color combinations
CREATE TABLE sizes  (id INT, name VARCHAR(20));
CREATE TABLE colors (id INT, name VARCHAR(20));
INSERT INTO sizes  VALUES (1,'Small'), (2,'Medium'), (3,'Large');
INSERT INTO colors VALUES (1,'Red'), (2,'Blue'), (3,'Green'), (4,'Black');

SELECT s.name AS size, c.name AS color,
       CONCAT(s.name, ' / ', c.name) AS variant
FROM sizes s CROSS JOIN colors c
ORDER BY s.name, c.name;

-- Count combinations
SELECT COUNT(*) AS total_combinations FROM sizes CROSS JOIN colors;

-- 4. CROSS JOIN — generate a date-hour grid
CREATE TABLE hours (h INT);
INSERT INTO hours VALUES (8),(9),(10),(11),(12),(13),(14),(15),(16),(17);

SELECT
    DATE_ADD('2024-01-01', INTERVAL d.day_num DAY) AS work_date,
    h.h AS hour,
    CONCAT(DATE_ADD('2024-01-01', INTERVAL d.day_num DAY), ' ', LPAD(h.h,2,'0'), ':00') AS slot
FROM (SELECT 0 day_num UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) d
CROSS JOIN hours h
ORDER BY work_date, hour;

-- 5. SELF JOIN — find pairs of customers from the same city
SELECT
    c1.name AS customer1,
    c2.name AS customer2,
    c1.city
FROM customers c1
JOIN customers c2 ON c1.city = c2.city AND c1.id < c2.id  -- avoid duplicates
ORDER BY c1.city, c1.name;

-- Cleanup
DROP TABLE IF EXISTS sizes, colors, hours;
