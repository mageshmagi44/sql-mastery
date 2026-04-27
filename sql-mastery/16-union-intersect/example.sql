-- ============================================================
-- CHAPTER 16: UNION, INTERSECT, EXCEPT
-- ============================================================

-- 1. UNION (removes duplicates)
SELECT name, 'customer' AS type FROM customers WHERE city = 'Chennai'
UNION
SELECT name, 'employee' AS type FROM employees WHERE salary > 90000;

-- 2. UNION ALL (keeps duplicates, faster)
SELECT name, city FROM customers WHERE age < 28
UNION ALL
SELECT name, city FROM customers WHERE city = 'Chennai';  -- Chennai + age<28 overlap will show twice

-- 3. UNION for combining different periods
SELECT 'Q1' AS quarter, COUNT(*) AS orders, SUM(total) AS revenue
FROM orders WHERE order_date BETWEEN '2024-01-01' AND '2024-03-31'
UNION ALL
SELECT 'Q2', COUNT(*), SUM(total)
FROM orders WHERE order_date BETWEEN '2024-04-01' AND '2024-06-30';

-- 4. UNION to combine high/low earners with labels
SELECT name, salary, 'High Earner' AS category FROM employees WHERE salary > 85000
UNION
SELECT name, salary, 'Low Earner'  AS category FROM employees WHERE salary < 60000
ORDER BY salary DESC;

-- 5. INTERSECT simulation in MySQL (using JOIN)
-- Products in Electronics category that have been ordered
SELECT DISTINCT p.id, p.name FROM products p
JOIN order_items oi ON p.id = oi.product_id
WHERE p.category = 'Electronics';

-- 6. EXCEPT simulation in MySQL (using NOT IN / NOT EXISTS)
-- Customers who never ordered
SELECT id, name FROM customers
WHERE id NOT IN (
    SELECT customer_id FROM orders WHERE customer_id IS NOT NULL
);

-- 7. Union of employees and managers in one list
SELECT e.name AS person, 'Employee' AS role, e.salary
FROM employees e WHERE e.manager_id IS NOT NULL
UNION ALL
SELECT e.name, 'Manager', e.salary
FROM employees e WHERE e.manager_id IS NULL
ORDER BY role, salary DESC;

-- 8. UNION with ORDER BY (only at the end)
SELECT name, salary, 'Engineering' AS dept FROM employees WHERE department_id = 1
UNION ALL
SELECT name, salary, 'Marketing'   AS dept FROM employees WHERE department_id = 2
ORDER BY salary DESC;   -- ORDER BY applies to the combined result
