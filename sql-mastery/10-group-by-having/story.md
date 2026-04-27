# Chapter 10: GROUP BY & HAVING — "Aggregating By Category"

## The Story

Chapter 9 gave you one number for the whole table. But what if you want the average salary PER DEPARTMENT? Or total revenue PER MONTH? That's `GROUP BY` — it splits data into groups before aggregating.

`HAVING` is like `WHERE` but for groups. WHERE filters rows before grouping. HAVING filters groups after grouping.

---

## GROUP BY

```sql
-- Avg salary per department
SELECT department_id, AVG(salary) AS avg_salary
FROM employees
GROUP BY department_id;

-- Total revenue per customer
SELECT customer_id, SUM(total) AS total_spent
FROM orders
GROUP BY customer_id;

-- Count of products per category
SELECT category, COUNT(*) AS product_count
FROM products
GROUP BY category;
```

---

## GROUP BY + ORDER BY

```sql
-- Which department has the highest payroll?
SELECT department_id, SUM(salary) AS payroll
FROM employees
GROUP BY department_id
ORDER BY payroll DESC;
```

---

## HAVING — Filter on Groups

```sql
-- Departments with avg salary > 70,000
SELECT department_id, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
GROUP BY department_id
HAVING avg_salary > 70000;

-- Categories with more than 2 products
SELECT category, COUNT(*) AS cnt
FROM products
GROUP BY category
HAVING cnt > 2;
```

---

## WHERE vs HAVING

```sql
-- WHERE filters ROWS before grouping
-- HAVING filters GROUPS after grouping

-- Customers from Chennai, grouped by age, only groups with 2+ members
SELECT age, COUNT(*) AS count
FROM customers
WHERE city = 'Chennai'      -- filter rows FIRST (only Chennai)
GROUP BY age
HAVING count >= 1;          -- filter groups AFTER (groups with 2+ people)
```

---

## GROUP BY Multiple Columns

```sql
-- Total orders per customer per status
SELECT customer_id, status, COUNT(*) AS count, SUM(total) AS revenue
FROM orders
GROUP BY customer_id, status
ORDER BY customer_id, revenue DESC;
```

---

## WITH ROLLUP — Subtotals (MySQL)

```sql
-- Sales per category with grand total
SELECT category, SUM(price * stock) AS inventory_value
FROM products
GROUP BY category WITH ROLLUP;
-- The last row has NULL category = grand total
```

---

## Common GROUP BY Queries (Real World)

```sql
-- Monthly revenue
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(total) AS revenue
FROM orders
GROUP BY month
ORDER BY month;

-- Top customers by spend
SELECT customer_id, COUNT(*) AS orders, SUM(total) AS total_spent
FROM orders
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 5;
```

---

## Key Takeaway

`GROUP BY` splits rows into groups for per-group aggregation. `HAVING` filters those groups (like WHERE but after grouping). The rule: if the filter uses an aggregate function (`COUNT`, `SUM`, `AVG`...) → use `HAVING`. If it filters raw column values → use `WHERE`.
