-- ============================================================
-- CHAPTER 11: ALIASES (AS)
-- ============================================================

-- 1. Column aliases
SELECT name AS customer_name, email AS customer_email FROM customers;
SELECT name full_name, salary monthly_pay FROM employees;  -- AS optional

-- 2. Expression aliases
SELECT
    name,
    salary                    AS monthly_salary,
    salary * 12               AS annual_salary,
    ROUND(salary / 22, 2)     AS daily_rate,
    ROUND(salary / 160, 2)    AS hourly_rate,
    salary * 1.1              AS proposed_salary
FROM employees;

-- 3. Table aliases — used in JOIN queries
SELECT c.name, c.city, o.total, o.order_date
FROM customers AS c
JOIN orders    AS o ON c.id = o.customer_id;

-- 4. Table alias without AS
SELECT e.name, d.name AS dept_name
FROM employees e
JOIN departments d ON e.department_id = d.id;

-- 5. Alias in ORDER BY (allowed)
SELECT name, salary * 12 AS annual FROM employees ORDER BY annual DESC;

-- 6. Alias in HAVING (allowed)
SELECT department_id, ROUND(AVG(salary), 2) AS avg_sal
FROM employees
GROUP BY department_id
HAVING avg_sal > 70000;

-- 7. Alias in WHERE — NOT directly allowed! Use subquery or repeat expression
-- WRONG: SELECT name, salary * 12 AS annual FROM employees WHERE annual > 900000;
-- CORRECT:
SELECT name, salary * 12 AS annual
FROM employees
WHERE salary * 12 > 900000;  -- repeat the expression

-- 8. Alias for subquery (derived table MUST have an alias)
SELECT avg_data.dept, avg_data.avg_salary
FROM (
    SELECT department_id AS dept, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
) AS avg_data
WHERE avg_data.avg_salary > 70000;
