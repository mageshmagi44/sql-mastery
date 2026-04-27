-- ============================================================
-- CHAPTER 8: DISTINCT & NULL HANDLING
-- ============================================================

-- 1. DISTINCT — unique values
SELECT DISTINCT city    FROM customers;
SELECT DISTINCT category FROM products;

-- 2. DISTINCT with multiple columns (unique combinations)
SELECT DISTINCT city, country FROM customers;

-- 3. COUNT DISTINCT
SELECT
    COUNT(*)            AS total_customers,
    COUNT(DISTINCT city) AS unique_cities,
    COUNT(email)        AS have_email,
    COUNT(*) - COUNT(email) AS no_email_count
FROM customers;

-- 4. NULL check — IS NULL / IS NOT NULL
SELECT name, email FROM customers WHERE email IS NULL;
SELECT name, email FROM customers WHERE email IS NOT NULL;

-- WRONG (never works):
-- SELECT * FROM customers WHERE email = NULL;   -- returns 0 rows always!

-- 5. NULL in arithmetic
SELECT
    10 + NULL    AS result1,   -- NULL (anything + NULL = NULL)
    10 * NULL    AS result2,   -- NULL
    NULL = NULL  AS result3;   -- NULL (not TRUE!)

-- 6. COALESCE — first non-NULL value
SELECT
    name,
    COALESCE(email, 'no-email@example.com') AS contact_email,
    COALESCE(city, 'Unknown City')           AS location
FROM customers;

-- 7. COALESCE with multiple fallbacks
SELECT
    name,
    COALESCE(email, 'not provided') AS primary_contact
FROM customers;

-- 8. IFNULL (MySQL shorthand for COALESCE with 2 args)
SELECT name, IFNULL(email, 'N/A') AS email_display FROM customers;

-- 9. NULLIF — return NULL if values are equal (avoid division by zero!)
CREATE TABLE sales (id INT, revenue DECIMAL(10,2), target DECIMAL(10,2));
INSERT INTO sales VALUES (1, 50000, 40000), (2, 0, 30000), (3, 20000, 0);

SELECT
    id,
    revenue,
    target,
    NULLIF(target, 0)                    AS safe_target,
    revenue / NULLIF(target, 0)          AS achievement_ratio,  -- safe division
    ROUND(revenue / NULLIF(target, 0) * 100, 1) AS pct_of_target
FROM sales;

-- 10. NULL in aggregate functions
SELECT
    COUNT(*)      AS all_rows,
    COUNT(email)  AS non_null_emails,   -- NULLs excluded
    COUNT(city)   AS non_null_cities,
    SUM(salary)   AS sum_salary,        -- NULLs excluded from sum
    AVG(salary)   AS avg_salary         -- NULLs excluded from average
FROM customers;

-- 11. Sorting with NULLs
SELECT name, email FROM customers ORDER BY email;           -- NULLs last (MySQL default)
SELECT name, email FROM customers ORDER BY email IS NULL DESC, email; -- NULLs first

-- 12. DISTINCT in subquery
SELECT COUNT(*) AS distinct_customer_orders
FROM (SELECT DISTINCT customer_id FROM orders) AS uniq;

-- Cleanup
DROP TABLE IF EXISTS sales;
