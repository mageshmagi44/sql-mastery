# Chapter 15: Subqueries — "Queries Inside Queries"

## The Story

A subquery is a query nested inside another query. Like asking: "Give me all customers whose order total is more than the AVERAGE order total." You first need to CALCULATE the average (inner query), THEN compare against it (outer query). Subqueries let you break complex problems into steps.

---

## WHERE Subquery

```sql
-- Employees earning more than the average salary
SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);
-- Inner query runs first: AVG(salary) → 75000
-- Then: WHERE salary > 75000
```

---

## IN Subquery

```sql
-- Customers who placed at least one order
SELECT name, email
FROM customers
WHERE id IN (SELECT DISTINCT customer_id FROM orders);

-- Products that have been ordered
SELECT name, price
FROM products
WHERE id IN (SELECT DISTINCT product_id FROM order_items);
```

---

## NOT IN Subquery

```sql
-- Customers with NO orders
SELECT name FROM customers
WHERE id NOT IN (SELECT customer_id FROM orders WHERE customer_id IS NOT NULL);
-- WARNING: NOT IN with NULLs is tricky — use NOT EXISTS instead!
```

---

## EXISTS / NOT EXISTS (Preferred Over IN)

```sql
-- Customers who have at least one order (EXISTS is faster for large datasets)
SELECT c.name
FROM customers c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);

-- Customers with NO orders
SELECT c.name
FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);
```

---

## Subquery in FROM (Derived Table)

```sql
-- Departments with above-average headcount
SELECT dept_name, headcount
FROM (
    SELECT d.name AS dept_name, COUNT(e.id) AS headcount
    FROM departments d
    JOIN employees e ON d.id = e.department_id
    GROUP BY d.id, d.name
) AS dept_counts   -- derived table MUST have alias
WHERE headcount > 2;
```

---

## Subquery in SELECT (Scalar Subquery)

```sql
-- Each employee's salary vs company average
SELECT
    name,
    salary,
    (SELECT ROUND(AVG(salary), 2) FROM employees) AS company_avg,
    salary - (SELECT AVG(salary) FROM employees) AS diff_from_avg
FROM employees;
```

---

## Correlated Subquery (References Outer Query)

```sql
-- Employees who earn more than their department's average
SELECT e.name, e.salary, e.department_id
FROM employees e
WHERE e.salary > (
    SELECT AVG(salary)
    FROM employees e2
    WHERE e2.department_id = e.department_id  -- references outer e
);
```

---

## Key Takeaway

Subqueries let you use query results as values, lists, or tables inside another query. Use `IN`/`NOT IN` for list membership, `EXISTS`/`NOT EXISTS` for existence checks (faster on large data), derived tables (subquery in FROM) for multi-step transformations, and scalar subqueries for single-value computations.
