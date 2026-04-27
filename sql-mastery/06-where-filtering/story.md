# Chapter 6: WHERE — "Filtering Data"

## The Story

Imagine you have 10 million customer records. You don't want all 10 million — you want customers from Chennai who joined after 2023. `WHERE` is the filter that picks exactly what you need from the haystack.

---

## Basic WHERE

```sql
SELECT * FROM customers WHERE city = 'Chennai';
SELECT * FROM employees WHERE salary > 80000;
SELECT * FROM products WHERE price BETWEEN 1000 AND 10000;
```

---

## Comparison Operators

```sql
=       -- equal
!=  <>  -- not equal
>       -- greater than
<       -- less than
>=      -- greater than or equal
<=      -- less than or equal
```

---

## Logical Operators: AND, OR, NOT

```sql
-- AND: both must be true
SELECT * FROM employees WHERE salary > 70000 AND department_id = 1;

-- OR: at least one must be true
SELECT * FROM customers WHERE city = 'Chennai' OR city = 'Mumbai';

-- NOT: negation
SELECT * FROM products WHERE NOT category = 'Furniture';

-- Combining (use parentheses to control order!)
SELECT * FROM employees
WHERE (department_id = 1 OR department_id = 2) AND salary > 70000;
```

---

## BETWEEN

```sql
-- Inclusive on both ends
SELECT * FROM employees WHERE salary BETWEEN 60000 AND 80000;
SELECT * FROM orders WHERE order_date BETWEEN '2024-01-01' AND '2024-03-31';
SELECT * FROM products WHERE price BETWEEN 1000 AND 5000;
```

---

## IN — Check Against a List

```sql
-- Instead of multiple OR
SELECT * FROM customers WHERE city IN ('Chennai', 'Mumbai', 'Delhi');

-- NOT IN
SELECT * FROM employees WHERE department_id NOT IN (3, 5);

-- IN with subquery (Chapter 15)
SELECT * FROM customers WHERE id IN (SELECT customer_id FROM orders);
```

---

## LIKE — Pattern Matching

```sql
%   -- any number of characters (including zero)
_   -- exactly one character

-- Starts with 'Ma'
SELECT * FROM customers WHERE name LIKE 'Ma%';

-- Ends with 'sh'
SELECT * FROM customers WHERE name LIKE '%sh';

-- Contains 'esh' anywhere
SELECT * FROM customers WHERE name LIKE '%esh%';

-- Exactly 5 characters, ends with 'i'
SELECT * FROM customers WHERE name LIKE '____i';  -- 4 underscores + 'i'

-- Case-insensitive in MySQL (by default)
-- In PostgreSQL use ILIKE for case-insensitive
SELECT * FROM customers WHERE name ILIKE 'magesh';  -- PostgreSQL
```

---

## NULL Checks — IS NULL / IS NOT NULL

```sql
-- NEVER use = NULL (won't work!)
-- ALWAYS use IS NULL or IS NOT NULL

SELECT * FROM customers WHERE email IS NULL;
SELECT * FROM customers WHERE email IS NOT NULL;
SELECT * FROM employees WHERE manager_id IS NULL;  -- top-level managers
```

---

## REGEXP — Regular Expressions (MySQL)

```sql
-- Starts with 'M' or 'R'
SELECT * FROM customers WHERE name REGEXP '^[MR]';

-- Contains a digit
SELECT * FROM customers WHERE phone REGEXP '[0-9]';
```

---

## Key Takeaway

`WHERE` is your data filter. Master `=`, `BETWEEN`, `IN`, `LIKE`, `IS NULL`, and logical operators `AND`/`OR`/`NOT`. Always use parentheses when mixing AND and OR to avoid subtle bugs. NULL requires `IS NULL` — never `= NULL`.
