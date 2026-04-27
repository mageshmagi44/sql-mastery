# Chapter 11: Aliases — "Giving Things Better Names"

## The Story

`salary * 12` isn't a great column name. `department_id` from two different tables causes ambiguity. Aliases (`AS`) let you rename columns and tables in your query results — making them readable, usable, and unambiguous.

---

## Column Aliases

```sql
SELECT
    name AS customer_name,
    salary * 12 AS annual_salary,       -- renamed expression
    ROUND(AVG(salary), 2) AS avg_salary -- alias for aggregate
FROM employees;
```

The `AS` keyword is optional — `salary * 12 annual_salary` works too. But `AS` is clearer.

---

## Table Aliases (Essential for JOINs)

```sql
-- Without alias — verbose and confusing
SELECT customers.name, orders.total FROM customers JOIN orders ON customers.id = orders.customer_id;

-- With alias — clean
SELECT c.name, o.total FROM customers c JOIN orders o ON c.id = o.customer_id;
```

Table aliases are essential when:
- Table names are long
- Self-joins (same table twice)
- Multiple JOINs

---

## Subquery Must Have an Alias

```sql
SELECT * FROM (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees GROUP BY department_id
) AS dept_averages   -- ← alias required! PostgreSQL needs "AS"
WHERE avg_salary > 70000;
```

---

## Where Aliases Can and Cannot Be Used

| Clause | Can Use Alias? |
|--------|---------------|
| SELECT | ✅ Define aliases here |
| FROM | ✅ Table aliases |
| WHERE | ❌ Not available (WHERE runs before SELECT) |
| GROUP BY | ✅ MySQL allows it (not standard SQL) |
| HAVING | ✅ MySQL allows it |
| ORDER BY | ✅ Always allowed |

---

## Key Takeaway

Aliases make SQL readable. Use column aliases for computed columns and clarity. Use table aliases (1-2 letters) in every JOIN query. Always alias subqueries — it's required by most databases.
