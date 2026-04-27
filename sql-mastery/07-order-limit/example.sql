-- ============================================================
-- CHAPTER 7: ORDER BY, LIMIT, OFFSET
-- ============================================================

-- 1. ORDER BY — sort ascending (default)
SELECT name, salary FROM employees ORDER BY salary;
SELECT name, price  FROM products  ORDER BY price;

-- 2. Descending sort
SELECT name, salary FROM employees ORDER BY salary DESC;

-- 3. Sort by multiple columns
SELECT name, department_id, salary
FROM employees
ORDER BY department_id ASC, salary DESC;
-- First groups by dept, then within each dept sorts by salary (highest first)

-- 4. Sort by column position (not recommended, but valid)
SELECT name, salary FROM employees ORDER BY 2 DESC;  -- 2 = second column (salary)

-- 5. Sort by expression
SELECT name, price, stock, price * stock AS inventory_value
FROM products
ORDER BY price * stock DESC;

-- 6. LIMIT — return only N rows
SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 5;   -- top 5 earners
SELECT name, price  FROM products  ORDER BY price       LIMIT 3;   -- cheapest 3

-- 7. OFFSET — skip N rows (used for pagination)
SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 5 OFFSET 0;  -- page 1
SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 5 OFFSET 5;  -- page 2
SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 5 OFFSET 10; -- page 3

-- 8. Pagination formula
-- page_size = 5, page_num = 2
-- OFFSET = (page_num - 1) * page_size = (2-1)*5 = 5
SELECT name, salary
FROM employees
ORDER BY name
LIMIT 5 OFFSET 5;  -- shows rows 6-10

-- 9. Find the Nth highest salary (classic interview question)
-- 2nd highest salary:
SELECT DISTINCT salary
FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 1;

-- 3rd highest salary:
SELECT DISTINCT salary
FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 2;

-- 10. Top N per group (preview — proper way in Chapter 29)
SELECT name, price FROM products WHERE category = 'Electronics' ORDER BY price DESC LIMIT 3;
SELECT name, price FROM products WHERE category = 'Furniture'   ORDER BY price DESC LIMIT 3;

-- 11. Random sample
SELECT name FROM customers ORDER BY RAND() LIMIT 3;  -- MySQL random sample

-- 12. ORDER BY with NULL (NULLs sort last by default in MySQL)
SELECT name, email FROM customers ORDER BY email;          -- NULLs last
SELECT name, email FROM customers ORDER BY email IS NULL, email;  -- NULLs first
