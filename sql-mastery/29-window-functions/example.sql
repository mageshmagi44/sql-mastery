-- ============================================================
-- CHAPTER 29: WINDOW FUNCTIONS
-- ============================================================

-- 1. ROW_NUMBER, RANK, DENSE_RANK — salary ranking within department
SELECT
    e.name,
    d.name                                                                      AS department,
    e.salary,
    ROW_NUMBER() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC)    AS row_num,
    RANK()       OVER (PARTITION BY e.department_id ORDER BY e.salary DESC)    AS rank_pos,
    DENSE_RANK() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC)    AS dense_rank_pos
FROM employees e
JOIN departments d ON e.department_id = d.id
ORDER BY d.name, e.salary DESC;

-- 2. GLOBAL SALARY RANK (no PARTITION — ranks ALL employees)
SELECT
    name,
    salary,
    RANK()       OVER (ORDER BY salary DESC) AS global_rank,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS global_dense_rank
FROM employees
ORDER BY salary DESC;

-- 3. TOP EARNER PER DEPARTMENT (use ROW_NUMBER to get rank=1)
SELECT department, name, salary
FROM (
    SELECT
        d.name AS department,
        e.name,
        e.salary,
        ROW_NUMBER() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) AS rn
    FROM employees e
    JOIN departments d ON e.department_id = d.id
) ranked
WHERE rn = 1;

-- 4. NTILE — split employees into salary quartiles
SELECT
    name,
    salary,
    NTILE(4) OVER (ORDER BY salary DESC) AS quartile   -- 1=top 25%
FROM employees
ORDER BY salary DESC;

-- 5. RUNNING TOTAL of orders per customer
SELECT
    c.name                                                              AS customer,
    o.order_date,
    o.total,
    SUM(o.total) OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS running_total
FROM orders o
JOIN customers c ON o.customer_id = c.id
ORDER BY c.name, o.order_date;

-- 6. CUMULATIVE SUM of all orders (global running total)
SELECT
    order_date,
    total,
    SUM(total) OVER (ORDER BY order_date) AS cumulative_revenue
FROM orders
ORDER BY order_date;

-- 7. RUNNING COUNT of orders
SELECT
    order_date,
    id AS order_id,
    COUNT(*) OVER (ORDER BY order_date) AS orders_so_far
FROM orders
ORDER BY order_date;

-- 8. LAG — compare each order to the previous order (same customer)
SELECT
    c.name                                                                  AS customer,
    o.order_date,
    o.total,
    LAG(o.total) OVER (PARTITION BY o.customer_id ORDER BY o.order_date)   AS prev_order_total,
    o.total - LAG(o.total, 1, 0) OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS change
FROM orders o
JOIN customers c ON o.customer_id = c.id
ORDER BY c.name, o.order_date;

-- 9. LEAD — look ahead to next order date
SELECT
    c.name                                                                          AS customer,
    o.order_date,
    o.total,
    LEAD(o.order_date) OVER (PARTITION BY o.customer_id ORDER BY o.order_date)     AS next_order_date,
    DATEDIFF(
        LEAD(o.order_date) OVER (PARTITION BY o.customer_id ORDER BY o.order_date),
        o.order_date
    ) AS days_until_next_order
FROM orders o
JOIN customers c ON o.customer_id = c.id
ORDER BY c.name, o.order_date;

-- 10. FIRST_VALUE — each employee vs their department's highest salary
SELECT
    e.name,
    d.name                                                                          AS department,
    e.salary,
    FIRST_VALUE(e.salary) OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) AS dept_max_salary,
    e.salary - FIRST_VALUE(e.salary) OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) AS gap_from_top
FROM employees e
JOIN departments d ON e.department_id = d.id
ORDER BY d.name, e.salary DESC;

-- 11. LAST_VALUE — need UNBOUNDED FOLLOWING to get the actual last value
SELECT
    e.name,
    d.name                                                                    AS department,
    e.salary,
    LAST_VALUE(e.salary) OVER (
        PARTITION BY e.department_id
        ORDER BY e.salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS dept_min_salary
FROM employees e
JOIN departments d ON e.department_id = d.id
ORDER BY d.name, e.salary DESC;

-- 12. 3-MONTH MOVING AVERAGE (simulated with row-based frame)
SELECT
    order_date,
    total,
    ROUND(AVG(total) OVER (ORDER BY order_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3
FROM orders
ORDER BY order_date;

-- 13. PERCENT_RANK & CUME_DIST — where does each salary stand?
SELECT
    name,
    salary,
    ROUND(PERCENT_RANK() OVER (ORDER BY salary), 4)  AS percent_rank,  -- 0 to 1
    ROUND(CUME_DIST()    OVER (ORDER BY salary), 4)  AS cume_dist       -- <= current row
FROM employees
ORDER BY salary DESC;

-- 14. WINDOW ALIAS with WINDOW clause (MySQL 8+)
SELECT
    name,
    department_id,
    salary,
    RANK()       OVER dept_window AS dept_rank,
    SUM(salary)  OVER dept_window AS dept_total,
    ROUND(100.0 * salary / SUM(salary) OVER dept_window, 1) AS pct_of_dept
FROM employees
WINDOW dept_window AS (PARTITION BY department_id ORDER BY salary DESC);
