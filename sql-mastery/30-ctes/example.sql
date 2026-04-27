-- ============================================================
-- CHAPTER 30: CTEs (WITH CLAUSE)
-- ============================================================

-- 1. BASIC CTE — top-spending customers
WITH top_customers AS (
    SELECT customer_id, SUM(total) AS total_spent
    FROM orders
    GROUP BY customer_id
    HAVING total_spent > 500
)
SELECT c.name, c.email, tc.total_spent
FROM top_customers tc
JOIN customers c ON tc.customer_id = c.id
ORDER BY tc.total_spent DESC;

-- 2. MULTIPLE CHAINED CTEs — dept stats vs company average
WITH dept_salary AS (
    SELECT
        department_id,
        COUNT(*)        AS headcount,
        AVG(salary)     AS avg_salary,
        MAX(salary)     AS max_salary,
        MIN(salary)     AS min_salary
    FROM employees
    GROUP BY department_id
),
company_stats AS (
    SELECT AVG(salary) AS company_avg, COUNT(*) AS total_employees
    FROM employees
)
SELECT
    d.name                          AS department,
    ds.headcount,
    ROUND(ds.avg_salary, 2)         AS dept_avg,
    ROUND(cs.company_avg, 2)        AS company_avg,
    ROUND(ds.avg_salary - cs.company_avg, 2) AS above_or_below,
    ds.max_salary,
    ds.min_salary
FROM dept_salary ds
JOIN departments d ON ds.department_id = d.id
CROSS JOIN company_stats cs
ORDER BY ds.avg_salary DESC;

-- 3. CTE REUSE — reference same CTE twice in one query
WITH order_totals AS (
    SELECT customer_id, COUNT(*) AS order_count, SUM(total) AS lifetime_value
    FROM orders
    GROUP BY customer_id
)
SELECT
    c.name,
    ot.order_count,
    ot.lifetime_value,
    ROUND(ot.lifetime_value / ot.order_count, 2) AS avg_order_value,
    -- compare against the CTE's own aggregate
    ROUND(100.0 * ot.lifetime_value / SUM(ot.lifetime_value) OVER (), 2) AS pct_of_revenue
FROM order_totals ot
JOIN customers c ON ot.customer_id = c.id
ORDER BY ot.lifetime_value DESC;

-- 4. CTE + WINDOW FUNCTION — ranked products by revenue
WITH product_revenue AS (
    SELECT
        p.id,
        p.name                  AS product,
        p.category,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON p.id = oi.product_id
    GROUP BY p.id, p.name, p.category
),
ranked_products AS (
    SELECT
        product,
        category,
        revenue,
        RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rank_in_category
    FROM product_revenue
)
SELECT * FROM ranked_products
WHERE rank_in_category <= 2
ORDER BY category, rank_in_category;

-- 5. CTE to REPLACE a complex subquery (same result, more readable)
-- Without CTE (hard to read):
SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- With CTE (clearly states intent):
WITH avg_salary AS (
    SELECT AVG(salary) AS avg_sal FROM employees
)
SELECT e.name, e.salary, ROUND(a.avg_sal, 2) AS company_avg
FROM employees e
CROSS JOIN avg_salary a
WHERE e.salary > a.avg_sal
ORDER BY e.salary DESC;

-- 6. RECURSIVE CTE — employee org chart (hierarchy)
WITH RECURSIVE org_chart AS (
    -- Anchor: find the top-level manager (no manager_id)
    SELECT
        id, name, manager_id,
        0 AS level,
        CAST(name AS CHAR(1000)) AS path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive: find employees whose manager is already in the CTE
    SELECT
        e.id, e.name, e.manager_id,
        oc.level + 1,
        CONCAT(oc.path, ' → ', e.name)
    FROM employees e
    JOIN org_chart oc ON e.manager_id = oc.id
)
SELECT
    REPEAT('  ', level) AS indent,
    name,
    level,
    path AS reporting_chain
FROM org_chart
ORDER BY path;

-- 7. RECURSIVE CTE — generate a sequence of numbers (1 to 10)
WITH RECURSIVE numbers AS (
    SELECT 1 AS n          -- anchor
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 10  -- recursive
)
SELECT n FROM numbers;

-- 8. RECURSIVE CTE — generate date series (each day in a month)
WITH RECURSIVE date_series AS (
    SELECT DATE('2024-01-01') AS dt
    UNION ALL
    SELECT DATE_ADD(dt, INTERVAL 1 DAY)
    FROM date_series
    WHERE dt < '2024-01-31'
)
SELECT dt AS calendar_date, DAYNAME(dt) AS day_name
FROM date_series;

-- 9. CTE for PAGINATION helper
WITH ordered_employees AS (
    SELECT
        name, salary, department_id,
        ROW_NUMBER() OVER (ORDER BY salary DESC) AS rn
    FROM employees
)
SELECT name, salary
FROM ordered_employees
WHERE rn BETWEEN 1 AND 5;    -- page 1 (top 5 by salary)

-- 10. REAL-WORLD: monthly revenue with month-over-month growth
WITH monthly AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        SUM(total)                       AS revenue
    FROM orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
),
growth AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS prev_revenue
    FROM monthly
)
SELECT
    month,
    revenue,
    prev_revenue,
    revenue - prev_revenue AS absolute_growth,
    CASE
        WHEN prev_revenue IS NULL THEN NULL
        ELSE ROUND(100.0 * (revenue - prev_revenue) / prev_revenue, 2)
    END AS pct_growth
FROM growth
ORDER BY month;
