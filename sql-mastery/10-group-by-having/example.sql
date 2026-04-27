-- ============================================================
-- CHAPTER 10: GROUP BY & HAVING
-- ============================================================

-- 1. GROUP BY basics — count per category
SELECT category, COUNT(*) AS product_count FROM products GROUP BY category;

-- 2. Multiple aggregates per group
SELECT
    category,
    COUNT(*)              AS product_count,
    ROUND(AVG(price), 2)  AS avg_price,
    MIN(price)            AS min_price,
    MAX(price)            AS max_price,
    SUM(stock)            AS total_stock
FROM products
GROUP BY category
ORDER BY avg_price DESC;

-- 3. GROUP BY employees
SELECT
    department_id,
    COUNT(*)              AS headcount,
    ROUND(AVG(salary), 2) AS avg_salary,
    SUM(salary)           AS total_payroll,
    MAX(salary)           AS highest_salary
FROM employees
GROUP BY department_id
ORDER BY total_payroll DESC;

-- 4. GROUP BY orders per customer
SELECT
    customer_id,
    COUNT(*)              AS num_orders,
    SUM(total)            AS total_spent,
    ROUND(AVG(total), 2)  AS avg_order,
    MIN(order_date)       AS first_order,
    MAX(order_date)       AS last_order
FROM orders
GROUP BY customer_id
ORDER BY total_spent DESC;

-- 5. HAVING — filter GROUPS (not rows)
-- Departments with avg salary above 75000
SELECT department_id, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
GROUP BY department_id
HAVING avg_salary > 75000;

-- Categories with more than 3 products
SELECT category, COUNT(*) AS cnt
FROM products
GROUP BY category
HAVING cnt > 3;

-- Customers who placed more than 1 order
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING order_count > 1;

-- 6. WHERE + GROUP BY + HAVING together
-- Among delivered orders, customers who spent > 10000
SELECT customer_id, SUM(total) AS delivered_total
FROM orders
WHERE status = 'delivered'          -- filter rows first
GROUP BY customer_id
HAVING delivered_total > 10000     -- then filter groups
ORDER BY delivered_total DESC;

-- 7. GROUP BY multiple columns
SELECT
    department_id,
    YEAR(hire_date) AS hire_year,
    COUNT(*)        AS hired_count
FROM employees
GROUP BY department_id, hire_year
ORDER BY department_id, hire_year;

-- 8. Order status summary
SELECT
    status,
    COUNT(*)              AS count,
    ROUND(SUM(total), 2)  AS total_revenue,
    ROUND(AVG(total), 2)  AS avg_order_value
FROM orders
GROUP BY status
ORDER BY count DESC;

-- 9. Monthly order totals
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(*)                          AS orders,
    ROUND(SUM(total), 2)              AS revenue
FROM orders
GROUP BY month
ORDER BY month;

-- 10. WITH ROLLUP — adds grand total row (MySQL)
SELECT
    COALESCE(category, '--- TOTAL ---') AS category,
    COUNT(*)                             AS count,
    ROUND(SUM(price * stock), 2)         AS inventory_value
FROM products
GROUP BY category WITH ROLLUP;
