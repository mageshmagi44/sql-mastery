-- ============================================================
-- CHAPTER 13: LEFT, RIGHT & FULL OUTER JOIN
-- ============================================================

-- 1. LEFT JOIN — all customers, even those with no orders
SELECT c.name, c.city, o.id AS order_id, o.total, o.status
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
ORDER BY c.name;

-- 2. Find customers with NO orders (unmatched rows pattern)
SELECT c.id, c.name, c.email
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;   -- NULL means no matching order

-- 3. All customers with their order count (0 if none)
SELECT
    c.name,
    COUNT(o.id) AS order_count,   -- COUNT ignores NULLs, so 0 for no-orders
    COALESCE(SUM(o.total), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name
ORDER BY total_spent DESC;

-- 4. All products with order count (includes never-ordered products)
SELECT
    p.name,
    p.category,
    p.price,
    COUNT(oi.id)      AS times_ordered,
    COALESCE(SUM(oi.quantity), 0) AS total_qty_sold
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.id, p.name, p.category, p.price
ORDER BY total_qty_sold DESC;

-- 5. Products NEVER ordered
SELECT p.name, p.category, p.price
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
WHERE oi.id IS NULL;

-- 6. All departments with employee count (including empty departments)
SELECT
    d.name AS department,
    COUNT(e.id) AS headcount,
    COALESCE(SUM(e.salary), 0) AS payroll
FROM departments d
LEFT JOIN employees e ON d.id = e.department_id
GROUP BY d.id, d.name
ORDER BY headcount DESC;

-- 7. Employees WITHOUT a manager (top-level only)
SELECT e.name, e.salary
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.id
WHERE e.manager_id IS NULL;

-- 8. RIGHT JOIN — same as LEFT JOIN with tables swapped
SELECT c.name, o.id AS order_id, o.total
FROM orders o
RIGHT JOIN customers c ON o.customer_id = c.id
ORDER BY c.name;
-- Same result as: customers LEFT JOIN orders

-- 9. FULL OUTER JOIN simulation (MySQL doesn't support FULL OUTER JOIN)
SELECT c.name AS customer, o.id AS order_id, o.total
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
UNION
SELECT c.name, o.id, o.total
FROM customers c
RIGHT JOIN orders o ON c.id = o.customer_id
WHERE c.id IS NULL;  -- adds orders with no customer (orphan orders)

-- 10. THREE-TABLE LEFT JOIN
SELECT
    c.name      AS customer,
    o.id        AS order_id,
    p.name      AS product,
    oi.quantity
FROM customers   c
LEFT JOIN orders      o  ON c.id          = o.customer_id
LEFT JOIN order_items oi ON o.id          = oi.order_id
LEFT JOIN products    p  ON oi.product_id = p.id
ORDER BY c.name, o.id;
