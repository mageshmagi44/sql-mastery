-- ============================================================
-- CHAPTER 6: WHERE FILTERING
-- ============================================================

-- 1. Simple equality
SELECT name, city FROM customers WHERE city = 'Chennai';

-- 2. Comparison operators
SELECT name, salary FROM employees WHERE salary > 80000;
SELECT name, salary FROM employees WHERE salary >= 80000;
SELECT name, salary FROM employees WHERE salary != 80000;
SELECT name, price  FROM products  WHERE price < 5000;

-- 3. AND — both conditions must be true
SELECT name, salary, department_id
FROM employees
WHERE salary > 70000 AND department_id = 1;

-- 4. OR — at least one must be true
SELECT name, city
FROM customers
WHERE city = 'Chennai' OR city = 'Mumbai';

-- 5. NOT
SELECT name, category, price
FROM products
WHERE NOT category = 'Furniture';

-- 6. Parentheses change meaning!
-- Without parentheses (wrong intent):
SELECT name, salary, department_id FROM employees
WHERE salary > 70000 AND department_id = 1 OR department_id = 2;
-- This means: (salary > 70000 AND dept=1) OR dept=2

-- With parentheses (correct):
SELECT name, salary, department_id FROM employees
WHERE salary > 70000 AND (department_id = 1 OR department_id = 2);
-- This means: salary > 70000 AND (dept is 1 or 2)

-- 7. BETWEEN (inclusive on both ends)
SELECT name, salary FROM employees WHERE salary BETWEEN 60000 AND 80000;
SELECT name, price  FROM products  WHERE price  BETWEEN 1000 AND 10000;
SELECT id, order_date FROM orders WHERE order_date BETWEEN '2024-01-01' AND '2024-03-31';

-- 8. IN — matches any value in the list
SELECT name, city FROM customers WHERE city IN ('Chennai', 'Mumbai', 'Delhi');

-- NOT IN
SELECT name, department_id FROM employees WHERE department_id NOT IN (3, 5);

-- 9. LIKE — pattern matching
SELECT name FROM customers WHERE name LIKE 'M%';       -- starts with M
SELECT name FROM customers WHERE name LIKE '%a';       -- ends with a
SELECT name FROM customers WHERE name LIKE '%e%';      -- contains e
SELECT name FROM customers WHERE name LIKE 'M____';    -- M + exactly 4 chars
SELECT name FROM employees WHERE email LIKE '%@co.com'; -- company emails

-- 10. IS NULL / IS NOT NULL
SELECT name, email FROM customers WHERE email IS NULL;
SELECT name, email FROM customers WHERE email IS NOT NULL;
SELECT name, manager_id FROM employees WHERE manager_id IS NULL;  -- top managers

-- 11. Combining multiple conditions
SELECT name, salary, hire_date
FROM employees
WHERE salary > 70000
  AND hire_date >= '2020-01-01'
  AND department_id IN (1, 4);

-- 12. Date filtering
SELECT id, order_date, total, status
FROM orders
WHERE order_date >= '2024-03-01'
  AND status != 'cancelled';

-- 13. Text search with LIKE
SELECT name, email FROM customers WHERE email LIKE '%gmail%';

-- 14. Number range with multiple conditions
SELECT name, price, stock
FROM products
WHERE price > 1000
  AND stock > 20
  AND category = 'Electronics';
