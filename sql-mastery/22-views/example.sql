-- ============================================================
-- CHAPTER 22: VIEWS
-- ============================================================

-- 1. Simple view — hide complexity
CREATE OR REPLACE VIEW v_customer_orders AS
SELECT
    c.id         AS customer_id,
    c.name       AS customer_name,
    c.city,
    COUNT(o.id)              AS order_count,
    COALESCE(SUM(o.total),0) AS total_spent,
    MAX(o.order_date)        AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name, c.city;

-- Query the view like a table
SELECT * FROM v_customer_orders ORDER BY total_spent DESC;
SELECT * FROM v_customer_orders WHERE city = 'Chennai';
SELECT * FROM v_customer_orders WHERE order_count = 0;  -- customers who never ordered

-- 2. View for product sales analysis
CREATE OR REPLACE VIEW v_product_sales AS
SELECT
    p.id,
    p.name,
    p.category,
    p.price,
    p.stock,
    COUNT(oi.id)               AS times_ordered,
    COALESCE(SUM(oi.quantity), 0) AS units_sold,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS revenue
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.id, p.name, p.category, p.price, p.stock;

SELECT * FROM v_product_sales ORDER BY revenue DESC;
SELECT * FROM v_product_sales WHERE category = 'Electronics' ORDER BY units_sold DESC;

-- 3. View for employee hierarchy
CREATE OR REPLACE VIEW v_employee_details AS
SELECT
    e.id,
    e.name            AS employee_name,
    d.name            AS department,
    e.salary,
    e.hire_date,
    m.name            AS manager_name,
    DATEDIFF(CURDATE(), e.hire_date) / 365 AS years_experience
FROM employees e
JOIN departments d    ON e.department_id = d.id
LEFT JOIN employees m ON e.manager_id    = m.id;

SELECT * FROM v_employee_details ORDER BY department, salary DESC;
SELECT * FROM v_employee_details WHERE years_experience > 4;
SELECT * FROM v_employee_details WHERE manager_name IS NULL;  -- top-level managers

-- 4. Security view — hide sensitive columns
CREATE OR REPLACE VIEW v_customers_public AS
SELECT id, name, city, country, joined_at
FROM customers;
-- email and age are excluded — safe to expose to certain users

SELECT * FROM v_customers_public;

-- 5. Monthly revenue view
CREATE OR REPLACE VIEW v_monthly_revenue AS
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(*)                          AS order_count,
    ROUND(SUM(total), 2)              AS revenue,
    ROUND(AVG(total), 2)              AS avg_order_value
FROM orders
GROUP BY month
ORDER BY month;

SELECT * FROM v_monthly_revenue;

-- 6. Show all views in database
SELECT TABLE_NAME AS view_name
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = DATABASE();

-- 7. Describe a view (same as table)
DESCRIBE v_customer_orders;

-- 8. Drop views
-- DROP VIEW IF EXISTS v_customer_orders;

-- 9. Update via a simple view
CREATE OR REPLACE VIEW v_active_customers AS
SELECT id, name, email, city FROM customers WHERE city IS NOT NULL;

UPDATE v_active_customers SET city = 'Chennai' WHERE id = 9;
SELECT id, name, city FROM customers WHERE id = 9;
