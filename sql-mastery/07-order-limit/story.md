# Chapter 7: ORDER BY, LIMIT & OFFSET — "Sorting and Paging"

## The Story

Getting 10,000 rows back unordered is like receiving a shuffled deck of cards. `ORDER BY` sorts your results. `LIMIT` lets you take only what you need. `OFFSET` lets you skip rows — the backbone of pagination.

---

## ORDER BY

```sql
-- Ascending (default — smallest to largest, A to Z)
SELECT name, salary FROM employees ORDER BY salary;
SELECT name, price  FROM products  ORDER BY price ASC;  -- ASC is default

-- Descending (largest to smallest, Z to A)
SELECT name, salary FROM employees ORDER BY salary DESC;

-- Multiple columns: sort by dept first, then by salary within dept
SELECT name, department_id, salary
FROM employees
ORDER BY department_id ASC, salary DESC;
```

---

## LIMIT

```sql
-- Top 5 highest-paid employees
SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 5;

-- Get just 1 row (most expensive product)
SELECT name, price FROM products ORDER BY price DESC LIMIT 1;
```

---

## OFFSET — Pagination

```sql
-- Page 1: rows 1-10
SELECT name FROM customers ORDER BY name LIMIT 10 OFFSET 0;

-- Page 2: rows 11-20
SELECT name FROM customers ORDER BY name LIMIT 10 OFFSET 10;

-- Page 3: rows 21-30
SELECT name FROM customers ORDER BY name LIMIT 10 OFFSET 20;
```

**Formula:** `OFFSET = (page_number - 1) * page_size`

---

## Sorting NULLs

```sql
-- By default: NULLs appear LAST in ascending sort (MySQL)
SELECT name, email FROM customers ORDER BY email;        -- NULLs at end
SELECT name, email FROM customers ORDER BY email DESC;   -- NULLs at beginning

-- Force NULLs first:
SELECT name, email FROM customers ORDER BY email IS NULL DESC, email;

-- PostgreSQL specific:
SELECT name, email FROM customers ORDER BY email NULLS FIRST;
SELECT name, email FROM customers ORDER BY email NULLS LAST;
```

---

## Key Takeaway

`ORDER BY` without `ASC`/`DESC` defaults to ascending. Always pair with `ORDER BY` when using `LIMIT` — without sorting, you'll get unpredictable rows. Use LIMIT+OFFSET for pagination in APIs.
