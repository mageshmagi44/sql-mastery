# Chapter 26: CASE Expressions — "If/Else Inside SQL"

## The Story

`CASE` is SQL's if/else. It lets you return different values based on conditions — inside a SELECT, WHERE, ORDER BY, or even UPDATE SET. It's one of the most versatile tools in SQL.

---

## Simple CASE

```sql
-- Compare a single value against specific values
SELECT name,
       CASE department_id
           WHEN 1 THEN 'Engineering'
           WHEN 2 THEN 'Marketing'
           WHEN 3 THEN 'HR'
           ELSE 'Other'
       END AS dept_name
FROM employees;
```

---

## Searched CASE (Most Common)

```sql
-- Evaluate a condition per row
SELECT name, salary,
       CASE
           WHEN salary >= 100000 THEN 'Executive'
           WHEN salary >= 80000  THEN 'Senior'
           WHEN salary >= 60000  THEN 'Mid-Level'
           ELSE 'Junior'
       END AS salary_band
FROM employees;
```

---

## CASE in WHERE

```sql
SELECT * FROM products
WHERE CASE category
    WHEN 'Electronics' THEN price > 5000
    WHEN 'Furniture'   THEN price > 3000
    ELSE price > 100
END;
```

---

## CASE in ORDER BY — Custom Sort

```sql
-- Sort: pending first, then shipped, then delivered, then cancelled
SELECT id, status, total FROM orders
ORDER BY CASE status
    WHEN 'pending'   THEN 1
    WHEN 'shipped'   THEN 2
    WHEN 'delivered' THEN 3
    WHEN 'cancelled' THEN 4
    ELSE 5
END;
```

---

## CASE in UPDATE

```sql
UPDATE employees
SET salary = CASE
    WHEN department_id = 1 THEN salary * 1.15
    WHEN department_id = 2 THEN salary * 1.10
    ELSE salary * 1.05
END;
```

---

## Pivot Table with CASE

```sql
-- Transform rows to columns (pivot)
SELECT
    status,
    SUM(CASE WHEN MONTH(order_date) = 1 THEN total ELSE 0 END) AS Jan,
    SUM(CASE WHEN MONTH(order_date) = 2 THEN total ELSE 0 END) AS Feb,
    SUM(CASE WHEN MONTH(order_date) = 3 THEN total ELSE 0 END) AS Mar
FROM orders
GROUP BY status;
```

---

## Key Takeaway

`CASE` adds conditional logic anywhere in SQL. The searched form (`WHEN condition THEN result`) is the most flexible. Use it for classification, custom sorting, pivoting, and conditional aggregation.
