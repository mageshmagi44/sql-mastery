# Chapter 9: Aggregate Functions — "Summarizing Data"

## The Story

You have 10,000 sales records. You don't want all 10,000 — you want the total, the average, the highest, the lowest. Aggregate functions collapse many rows into ONE number. They're the analyst's power tools.

---

## The 5 Core Aggregates

```sql
COUNT(*)          -- number of rows
COUNT(column)     -- number of non-NULL values
SUM(column)       -- total sum
AVG(column)       -- average (mean)
MIN(column)       -- smallest value
MAX(column)       -- largest value
```

---

## COUNT

```sql
SELECT COUNT(*) FROM customers;          -- all rows
SELECT COUNT(email) FROM customers;     -- only non-NULL emails
SELECT COUNT(DISTINCT city) FROM customers; -- unique cities
```

---

## SUM

```sql
SELECT SUM(salary)       FROM employees;     -- total payroll
SELECT SUM(total)        FROM orders;        -- total revenue
SELECT SUM(price * stock) FROM products;    -- total inventory value
```

---

## AVG

```sql
SELECT AVG(salary)   FROM employees;       -- average salary
SELECT AVG(price)    FROM products;        -- average product price
SELECT ROUND(AVG(age), 1) FROM customers; -- avg age, 1 decimal
```

---

## MIN / MAX

```sql
SELECT MIN(salary) AS lowest,  MAX(salary) AS highest FROM employees;
SELECT MIN(price)  AS cheapest, MAX(price) AS most_expensive FROM products;
SELECT MIN(order_date), MAX(order_date) FROM orders;  -- date range
```

---

## Combining Multiple Aggregates

```sql
SELECT
    COUNT(*)             AS total_employees,
    COUNT(DISTINCT department_id) AS num_departments,
    SUM(salary)          AS total_payroll,
    AVG(salary)          AS avg_salary,
    MIN(salary)          AS lowest_salary,
    MAX(salary)          AS highest_salary,
    MAX(salary) - MIN(salary) AS salary_range
FROM employees;
```

---

## GROUP BY + Aggregates (Preview — Chapter 10)

```sql
-- Aggregate PER GROUP
SELECT department_id, AVG(salary) AS avg_salary
FROM employees
GROUP BY department_id;
```

---

## Key Rules

1. Aggregate functions ignore NULL values (except `COUNT(*)`)
2. You CANNOT mix aggregate and non-aggregate columns without GROUP BY
3. Use `ROUND()` to control decimal places in averages

---

## Key Takeaway

Aggregates transform rows into summary statistics. Master `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`. They're used in almost every reporting query and are the foundation of dashboards and analytics.
