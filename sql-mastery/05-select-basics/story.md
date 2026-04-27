# Chapter 5: SELECT — "Asking Questions of Your Data"

## The Story

`SELECT` is the most used SQL command — probably 80% of all SQL ever written. It's how you READ data from the database. Think of it like Google Search for your tables — you ask a question, you get results.

The full SELECT structure (we'll learn each part in upcoming chapters):
```sql
SELECT   columns
FROM     table
JOIN     another_table ON condition
WHERE    filter_condition
GROUP BY grouping_columns
HAVING   filter_on_groups
ORDER BY sort_column
LIMIT    number_of_rows
OFFSET   skip_rows;
```

---

## Basic SELECT

```sql
-- Get everything from a table
SELECT * FROM customers;

-- Get specific columns
SELECT name, email, city FROM customers;

-- Get with an expression
SELECT name, salary * 12 AS annual_salary FROM employees;
```

---

## SELECT with Expressions

```sql
SELECT
    name,
    salary,
    salary * 12          AS annual_salary,
    salary * 1.1         AS with_10pct_raise,
    ROUND(salary / 30, 2) AS daily_rate
FROM employees;
```

---

## SELECT Literals and Constants

```sql
SELECT
    'Hello'          AS greeting,
    42               AS answer,
    CURDATE()        AS today,
    DATABASE()       AS current_db,
    VERSION()        AS db_version;
```

---

## SELECT DISTINCT

```sql
-- Get unique values only
SELECT DISTINCT city FROM customers;
SELECT DISTINCT category FROM products;
SELECT DISTINCT city, country FROM customers;  -- unique combinations
```

---

## Selecting from Multiple Tables (Preview)

```sql
-- Basic join preview (covered in depth in Chapters 12-14)
SELECT c.name, o.total
FROM customers c, orders o
WHERE c.id = o.customer_id;
```

---

## The Execution Order (Important!)

SQL doesn't execute in the ORDER you write it:

```
WRITTEN ORDER:         EXECUTION ORDER:
1. SELECT             5. SELECT
2. FROM               1. FROM
3. WHERE              2. WHERE
4. GROUP BY           3. GROUP BY
5. HAVING             4. HAVING
6. ORDER BY           6. ORDER BY
7. LIMIT              7. LIMIT
```

This matters because: you can't use aliases defined in SELECT in a WHERE clause — WHERE runs BEFORE SELECT!

---

## Key Takeaway

`SELECT` is how you read data. Use `SELECT *` only for exploration. In production, always name specific columns — it's faster, clearer, and won't break if columns are added to the table.
