-- ============================================================
-- CHAPTER 9: AGGREGATE FUNCTIONS
-- ============================================================

-- 1. COUNT
SELECT COUNT(*)             AS total_customers FROM customers;
SELECT COUNT(email)         AS have_email      FROM customers;  -- excludes NULLs
SELECT COUNT(DISTINCT city) AS unique_cities   FROM customers;

-- 2. SUM
SELECT SUM(salary)         AS total_payroll        FROM employees;
SELECT SUM(total)          AS total_revenue         FROM orders;
SELECT SUM(price * stock)  AS inventory_value       FROM products;

-- 3. AVG
SELECT ROUND(AVG(salary),2) AS avg_salary  FROM employees;
SELECT ROUND(AVG(price), 2) AS avg_price   FROM products;
SELECT ROUND(AVG(age),   1) AS avg_age     FROM customers;

-- 4. MIN and MAX
SELECT
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary,
    MAX(salary) - MIN(salary) AS salary_range
FROM employees;

SELECT
    MIN(price) AS cheapest,
    MAX(price) AS most_expensive
FROM products;

SELECT
    MIN(order_date) AS first_order,
    MAX(order_date) AS latest_order
FROM orders;

-- 5. All aggregates together — employee stats
SELECT
    COUNT(*)                   AS total_employees,
    COUNT(DISTINCT department_id) AS departments_with_staff,
    SUM(salary)                AS total_payroll,
    ROUND(AVG(salary), 2)      AS avg_salary,
    MIN(salary)                AS min_salary,
    MAX(salary)                AS max_salary,
    MAX(salary) - MIN(salary)  AS salary_range
FROM employees;

-- 6. Aggregates with WHERE
SELECT
    COUNT(*) AS electronics_count,
    SUM(stock) AS total_stock,
    ROUND(AVG(price), 2) AS avg_price,
    MIN(price) AS min_price,
    MAX(price) AS max_price
FROM products
WHERE category = 'Electronics';

-- 7. Aggregates on orders
SELECT
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN status = 'delivered' THEN 1 END) AS delivered,
    COUNT(CASE WHEN status = 'pending'   THEN 1 END) AS pending,
    COUNT(CASE WHEN status = 'cancelled' THEN 1 END) AS cancelled,
    ROUND(SUM(total), 2) AS total_revenue,
    ROUND(AVG(total), 2) AS avg_order_value
FROM orders;

-- 8. Conditional COUNT (count only rows matching condition)
SELECT
    COUNT(*) AS total,
    COUNT(CASE WHEN age >= 30 THEN 1 END) AS aged_30_plus,
    COUNT(CASE WHEN age <  30 THEN 1 END) AS aged_under_30,
    COUNT(CASE WHEN city = 'Chennai' THEN 1 END) AS from_chennai
FROM customers;

-- 9. SUM of a conditional (same as COUNT but gives sum)
SELECT
    SUM(IF(salary > 80000, 1, 0)) AS high_earners,
    SUM(IF(salary <= 80000, 1, 0)) AS regular_earners
FROM employees;

-- 10. String aggregation (group_concat)
SELECT GROUP_CONCAT(name ORDER BY name SEPARATOR ', ') AS all_customer_names
FROM customers;
