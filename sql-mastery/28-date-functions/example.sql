-- ============================================================
-- CHAPTER 28: DATE & TIME FUNCTIONS
-- ============================================================

-- 1. CURRENT DATE AND TIME
SELECT
    NOW()               AS now_datetime,
    CURDATE()           AS today_date,
    CURTIME()           AS current_time,
    CURRENT_TIMESTAMP   AS current_ts,
    SYSDATE()           AS sys_time;

-- 2. EXTRACTING DATE PARTS
SELECT
    hire_date,
    YEAR(hire_date)         AS hire_year,
    MONTH(hire_date)        AS hire_month,
    DAY(hire_date)          AS hire_day,
    DAYOFWEEK(hire_date)    AS day_of_week,   -- 1=Sun, 7=Sat
    DAYOFYEAR(hire_date)    AS day_of_year,
    WEEK(hire_date)         AS week_number,
    EXTRACT(YEAR FROM hire_date)  AS extract_year,
    EXTRACT(MONTH FROM hire_date) AS extract_month
FROM employees;

-- 3. DATE FORMATTING
SELECT
    name,
    hire_date,
    DATE_FORMAT(hire_date, '%Y-%m-%d')        AS iso_format,
    DATE_FORMAT(hire_date, '%d/%m/%Y')        AS uk_format,
    DATE_FORMAT(hire_date, '%W, %M %d, %Y')  AS full_format,
    DATE_FORMAT(hire_date, '%b %Y')           AS month_year
FROM employees
ORDER BY hire_date;

-- 4. DATE ARITHMETIC — ADD & SUBTRACT
SELECT
    name,
    hire_date,
    DATE_ADD(hire_date, INTERVAL 90 DAY)   AS probation_end,
    DATE_ADD(hire_date, INTERVAL 1 YEAR)   AS one_year_anniversary,
    DATE_SUB(hire_date, INTERVAL 1 MONTH)  AS month_before_hire,
    DATE_ADD(hire_date, INTERVAL 6 MONTH)  AS six_month_mark
FROM employees;

-- 5. DATEDIFF — DAYS BETWEEN DATES
SELECT
    name,
    hire_date,
    DATEDIFF(CURDATE(), hire_date)          AS days_employed,
    ROUND(DATEDIFF(CURDATE(), hire_date) / 365.25, 1) AS years_employed
FROM employees
ORDER BY days_employed DESC;

-- 6. TIMESTAMPDIFF — FLEXIBLE UNIT DIFFERENCES
SELECT
    name,
    hire_date,
    TIMESTAMPDIFF(DAY,   hire_date, CURDATE()) AS days_in,
    TIMESTAMPDIFF(MONTH, hire_date, CURDATE()) AS months_in,
    TIMESTAMPDIFF(YEAR,  hire_date, CURDATE()) AS years_in
FROM employees;

-- 7. FILTERING: ORDERS FROM LAST 30 DAYS
SELECT id, customer_id, order_date, total, status
FROM orders
WHERE order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
ORDER BY order_date DESC;

-- 8. FILTERING: THIS YEAR'S ORDERS
SELECT id, order_date, total
FROM orders
WHERE YEAR(order_date) = YEAR(CURDATE());

-- 9. FILTERING: SPECIFIC MONTH
SELECT id, order_date, total
FROM orders
WHERE YEAR(order_date)  = YEAR(CURDATE())
  AND MONTH(order_date) = MONTH(CURDATE());

-- 10. FILTERING: DATE RANGE (BETWEEN)
SELECT id, order_date, status, total
FROM orders
WHERE order_date BETWEEN '2024-01-01' AND '2024-06-30'
ORDER BY order_date;

-- 11. GROUP SALES BY MONTH
SELECT
    DATE_FORMAT(order_date, '%Y-%m')  AS month,
    COUNT(*)                          AS order_count,
    SUM(total)                        AS monthly_revenue,
    ROUND(AVG(total), 2)              AS avg_order_value
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- 12. GROUP SALES BY YEAR AND QUARTER
SELECT
    YEAR(order_date)                  AS year,
    QUARTER(order_date)               AS quarter,
    COUNT(*)                          AS orders,
    SUM(total)                        AS revenue
FROM orders
GROUP BY YEAR(order_date), QUARTER(order_date)
ORDER BY year, quarter;

-- 13. EMPLOYEES HIRED IN A SPECIFIC MONTH
SELECT name, hire_date
FROM employees
WHERE MONTH(hire_date) = 3;  -- March hires

-- 14. ORDERS BY DAY OF WEEK (which day has most orders?)
SELECT
    DAYNAME(order_date)    AS day_name,
    DAYOFWEEK(order_date)  AS day_num,
    COUNT(*)               AS order_count
FROM orders
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date)
ORDER BY day_num;

-- 15. AGE / TENURE BUCKETS
SELECT
    name,
    hire_date,
    TIMESTAMPDIFF(YEAR, hire_date, CURDATE()) AS years_in,
    CASE
        WHEN TIMESTAMPDIFF(YEAR, hire_date, CURDATE()) < 1  THEN 'New Hire'
        WHEN TIMESTAMPDIFF(YEAR, hire_date, CURDATE()) < 3  THEN 'Junior'
        WHEN TIMESTAMPDIFF(YEAR, hire_date, CURDATE()) < 7  THEN 'Mid-level'
        ELSE 'Senior'
    END AS tenure_category
FROM employees
ORDER BY years_in DESC;
