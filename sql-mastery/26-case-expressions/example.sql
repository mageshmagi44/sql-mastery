-- ============================================================
-- CHAPTER 26: CASE EXPRESSIONS
-- ============================================================

-- 1. Simple CASE
SELECT name, department_id,
       CASE department_id
           WHEN 1 THEN 'Engineering'
           WHEN 2 THEN 'Marketing'
           WHEN 3 THEN 'HR'
           WHEN 4 THEN 'Sales'
           WHEN 5 THEN 'Finance'
           ELSE 'Unknown'
       END AS department_name
FROM employees;

-- 2. Searched CASE — salary band
SELECT name, salary,
       CASE
           WHEN salary >= 100000 THEN 'Executive'
           WHEN salary >= 80000  THEN 'Senior'
           WHEN salary >= 60000  THEN 'Mid-Level'
           ELSE 'Junior'
       END AS band
FROM employees
ORDER BY salary DESC;

-- 3. CASE in aggregate — conditional counting
SELECT
    COUNT(*)                                            AS total,
    COUNT(CASE WHEN salary >= 80000 THEN 1 END)         AS high_earners,
    COUNT(CASE WHEN salary < 60000  THEN 1 END)         AS low_earners,
    SUM(CASE WHEN department_id = 1 THEN salary ELSE 0 END) AS eng_payroll
FROM employees;

-- 4. CASE in ORDER BY — custom sort order
SELECT id, status, total, order_date
FROM orders
ORDER BY
    CASE status
        WHEN 'pending'   THEN 1
        WHEN 'shipped'   THEN 2
        WHEN 'delivered' THEN 3
        WHEN 'cancelled' THEN 4
        ELSE 5
    END,
    order_date;

-- 5. CASE for age grouping
SELECT
    CASE
        WHEN age < 25 THEN 'Under 25'
        WHEN age < 35 THEN '25-34'
        WHEN age < 45 THEN '35-44'
        ELSE '45+'
    END AS age_group,
    COUNT(*) AS count,
    ROUND(AVG(age), 1) AS avg_age
FROM customers
GROUP BY age_group
ORDER BY MIN(age);

-- 6. Pivot table — orders by status per month
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    SUM(CASE WHEN status = 'delivered' THEN total ELSE 0 END) AS delivered_revenue,
    SUM(CASE WHEN status = 'pending'   THEN total ELSE 0 END) AS pending_revenue,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END)     AS cancellations,
    SUM(total) AS total_revenue
FROM orders
GROUP BY month
ORDER BY month;

-- 7. CASE in WHERE clause
SELECT name, category, price
FROM products
WHERE CASE category
    WHEN 'Electronics' THEN price > 5000
    WHEN 'Furniture'   THEN price > 5000
    ELSE price > 0
END;

-- 8. Nested CASE
SELECT name, salary, department_id,
    CASE
        WHEN department_id IN (1,4) THEN
            CASE WHEN salary > 80000 THEN 'Top Tech/Sales'
                 ELSE 'Regular Tech/Sales' END
        ELSE
            CASE WHEN salary > 70000 THEN 'High Other'
                 ELSE 'Regular Other' END
    END AS classification
FROM employees;

-- 9. CASE with NULL handling
SELECT name,
       CASE
           WHEN email IS NULL THEN 'No email'
           WHEN email LIKE '%gmail%' THEN 'Gmail user'
           ELSE 'Other email'
       END AS email_type
FROM customers;
