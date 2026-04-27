-- ============================================================
-- CHAPTER 15: SUBQUERIES
-- ============================================================

-- 1. Scalar subquery in WHERE
SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- 2. Find most expensive product
SELECT name, price FROM products
WHERE price = (SELECT MAX(price) FROM products);

-- 3. IN subquery
SELECT name, city FROM customers
WHERE id IN (SELECT DISTINCT customer_id FROM orders);

-- 4. NOT IN subquery (customers with no orders)
SELECT name FROM customers
WHERE id NOT IN (
    SELECT customer_id FROM orders WHERE customer_id IS NOT NULL
);

-- 5. EXISTS (preferred over IN for large tables — stops at first match)
SELECT c.name, c.email
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.id
);

-- 6. NOT EXISTS (customers with no orders)
SELECT c.name, c.city
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.id
);

-- 7. Derived table in FROM
SELECT dept_name, headcount, avg_salary
FROM (
    SELECT
        d.name          AS dept_name,
        COUNT(e.id)     AS headcount,
        ROUND(AVG(e.salary), 2) AS avg_salary
    FROM departments d
    JOIN employees e ON d.id = e.department_id
    GROUP BY d.id, d.name
) AS dept_stats
WHERE headcount >= 2
ORDER BY avg_salary DESC;

-- 8. Scalar subquery in SELECT column
SELECT
    name,
    salary,
    ROUND((SELECT AVG(salary) FROM employees), 2) AS company_avg,
    ROUND(salary - (SELECT AVG(salary) FROM employees), 2) AS diff
FROM employees
ORDER BY diff DESC;

-- 9. Correlated subquery — employees above their dept avg
SELECT e.name, e.salary, d.name AS dept
FROM employees e
JOIN departments d ON e.department_id = d.id
WHERE e.salary > (
    SELECT AVG(e2.salary) FROM employees e2
    WHERE e2.department_id = e.department_id
)
ORDER BY e.department_id, e.salary DESC;

-- 10. Subquery in SELECT — order rank by customer total
SELECT
    c.name,
    (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.id)   AS order_count,
    (SELECT COALESCE(SUM(total), 0) FROM orders o WHERE o.customer_id = c.id) AS total_spent
FROM customers c
ORDER BY total_spent DESC;

-- 11. ANY / ALL operators
-- Products more expensive than ANY electronics product
SELECT name, price FROM products
WHERE price > ANY (SELECT price FROM products WHERE category = 'Electronics')
  AND category != 'Electronics';

-- Products more expensive than ALL furniture
SELECT name, price FROM products
WHERE price > ALL (SELECT price FROM products WHERE category = 'Furniture');
