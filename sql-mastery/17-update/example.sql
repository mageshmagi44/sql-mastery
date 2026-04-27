-- ============================================================
-- CHAPTER 17: UPDATE
-- ============================================================

-- 1. Update a single column for one row
SELECT id, name, city FROM customers WHERE id = 3;   -- see before
UPDATE customers SET city = 'Bengaluru' WHERE id = 3;
SELECT id, name, city FROM customers WHERE id = 3;   -- see after

-- 2. Update multiple columns at once
UPDATE employees SET salary = 100000, department_id = 1 WHERE id = 9;
SELECT id, name, salary, department_id FROM employees WHERE id = 9;

-- 3. Update using an expression (10% raise for Engineering)
SELECT id, name, salary FROM employees WHERE department_id = 1;
UPDATE employees SET salary = ROUND(salary * 1.10, 2) WHERE department_id = 1;
SELECT id, name, salary FROM employees WHERE department_id = 1;

-- 4. Update based on another column value
UPDATE products SET stock = stock - 5 WHERE id = 1;  -- sold 5 Laptops
UPDATE products SET price = price * 0.85 WHERE category = 'Furniture'; -- 15% discount

-- 5. Update with CASE (different updates for different rows)
UPDATE employees
SET salary = CASE
    WHEN department_id = 1 THEN salary * 1.15   -- Engineering: 15% raise
    WHEN department_id = 2 THEN salary * 1.10   -- Marketing: 10% raise
    WHEN department_id = 4 THEN salary * 1.12   -- Sales: 12% raise
    ELSE salary * 1.05                           -- Others: 5% raise
END;
SELECT department_id, name, salary FROM employees ORDER BY department_id;

-- 6. UPDATE with JOIN (MySQL syntax)
-- Bonus: increase salary for employees in 'HR' department
UPDATE employees e
JOIN departments d ON e.department_id = d.id
SET e.salary = e.salary * 1.08
WHERE d.name = 'HR';

-- 7. UPDATE with subquery
-- Mark orders as 'high-value' for customers who spent > 50000 total
UPDATE orders
SET status = 'high-value'
WHERE customer_id IN (
    SELECT customer_id FROM (
        SELECT customer_id, SUM(total) AS total_spent
        FROM orders
        GROUP BY customer_id
        HAVING total_spent > 50000
    ) AS big_spenders
);

-- 8. Safe UPDATE pattern — always preview first
-- Q: How many products need restocking (stock < 15)?
SELECT id, name, stock FROM products WHERE stock < 15;
-- Then restock them:
UPDATE products SET stock = 50 WHERE stock < 15;
SELECT id, name, stock FROM products ORDER BY stock;

-- 9. Update NULL values
UPDATE customers SET city = 'Unknown' WHERE city IS NULL;
SELECT name, city FROM customers WHERE city = 'Unknown';
