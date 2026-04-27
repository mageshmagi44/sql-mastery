-- ============================================================
-- CHAPTER 12: INNER JOIN
-- ============================================================

-- 1. Basic JOIN — customers with their orders
SELECT c.name, c.city, o.id AS order_id, o.total, o.status
FROM customers c
JOIN orders o ON c.id = o.customer_id
ORDER BY c.name;

-- 2. JOIN with WHERE filter
SELECT c.name, o.total, o.order_date
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.status = 'delivered'
ORDER BY o.total DESC;

-- 3. Three-table JOIN: customer → order → product
SELECT
    c.name  AS customer,
    o.id    AS order_id,
    p.name  AS product,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price AS line_total
FROM customers   c
JOIN orders      o  ON c.id          = o.customer_id
JOIN order_items oi ON o.id          = oi.order_id
JOIN products    p  ON oi.product_id = p.id
ORDER BY c.name, o.id;

-- 4. JOIN with aggregation
SELECT
    c.name,
    COUNT(DISTINCT o.id) AS num_orders,
    SUM(o.total)         AS total_spent,
    ROUND(AVG(o.total), 2) AS avg_order
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name
ORDER BY total_spent DESC;

-- 5. JOIN employees with departments
SELECT
    e.name          AS employee,
    d.name          AS department,
    e.salary,
    e.hire_date
FROM employees e
JOIN departments d ON e.department_id = d.id
ORDER BY d.name, e.salary DESC;

-- 6. Department salary stats (JOIN + GROUP BY)
SELECT
    d.name                AS department,
    COUNT(e.id)           AS headcount,
    ROUND(AVG(e.salary), 2) AS avg_salary,
    SUM(e.salary)         AS total_payroll
FROM departments d
JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name
ORDER BY avg_salary DESC;

-- 7. Products ordered in each order (order details)
SELECT
    o.id                          AS order_id,
    o.order_date,
    o.status,
    GROUP_CONCAT(p.name SEPARATOR ', ') AS products_ordered,
    COUNT(oi.id)                  AS num_items,
    SUM(oi.quantity * oi.unit_price) AS calculated_total
FROM orders o
JOIN order_items oi ON o.id     = oi.order_id
JOIN products    p  ON oi.product_id = p.id
GROUP BY o.id, o.order_date, o.status
ORDER BY o.id;

-- 8. Customers who ordered Electronics
SELECT DISTINCT c.name, c.city
FROM customers   c
JOIN orders      o  ON c.id          = o.customer_id
JOIN order_items oi ON o.id          = oi.order_id
JOIN products    p  ON oi.product_id = p.id
WHERE p.category = 'Electronics'
ORDER BY c.name;
