-- ============================================================
-- CHAPTER 5: SELECT BASICS
-- Run Chapter 1 setup first!
-- ============================================================

-- 1. Select all columns and rows
SELECT * FROM customers;

-- 2. Select specific columns
SELECT name, email, city FROM customers;

-- 3. Select with arithmetic expressions
SELECT
    name,
    salary,
    salary * 12             AS annual_salary,
    salary * 1.15           AS with_15pct_raise,
    ROUND(salary / 22, 2)   AS daily_rate,
    ROUND(salary / 160, 2)  AS hourly_rate
FROM employees;

-- 4. String concatenation
SELECT
    CONCAT(name, ' (', city, ')') AS name_city,
    CONCAT('Email: ', email)      AS email_display
FROM customers;

-- 5. Conditional expression inline
SELECT
    name,
    salary,
    IF(salary > 80000, 'High', 'Standard') AS salary_band  -- MySQL
FROM employees;

-- 6. Select constants and functions
SELECT
    'SQL Mastery' AS course_name,
    42            AS lucky_number,
    CURDATE()     AS today,
    NOW()         AS current_datetime,
    PI()          AS pi_value,
    VERSION()     AS db_version;

-- 7. DISTINCT — unique values
SELECT DISTINCT city    FROM customers;
SELECT DISTINCT category FROM products;
SELECT DISTINCT city, country FROM customers;  -- unique city+country combos

-- 8. Column aliases (AS — can skip 'AS' keyword)
SELECT
    name    full_name,        -- AS is optional
    salary  AS monthly_salary,
    city    AS location
FROM employees;

-- 9. Select calculated column
SELECT
    name,
    price,
    stock,
    price * stock AS total_inventory_value
FROM products
ORDER BY total_inventory_value DESC;

-- 10. Using IFNULL to handle NULLs in output
SELECT
    name,
    IFNULL(email, 'No email provided') AS email_display,
    IFNULL(city,  'Unknown city')      AS city_display
FROM customers;

-- 11. SELECT with LIMIT preview (Chapter 7)
SELECT name, salary FROM employees LIMIT 5;

-- 12. Count rows
SELECT COUNT(*) AS total_customers FROM customers;
SELECT COUNT(*) AS total_products  FROM products;
SELECT COUNT(*) AS total_orders    FROM orders;
