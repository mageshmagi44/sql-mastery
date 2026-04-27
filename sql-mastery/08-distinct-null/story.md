# Chapter 8: DISTINCT & NULL Handling — "Uniqueness and the Absence of Value"

## The Story

**DISTINCT** is like a bouncer who lets each person in only once. If "Chennai" appears 50 times in your city column, DISTINCT lets it through just once.

**NULL** is not zero. Not empty string. Not false. NULL means "unknown" or "not applicable." It behaves differently from every other value — and ignoring that causes silent bugs.

---

## DISTINCT

```sql
-- Get unique cities (removes duplicates)
SELECT DISTINCT city FROM customers;

-- Unique category names
SELECT DISTINCT category FROM products;

-- Unique combinations
SELECT DISTINCT city, country FROM customers;

-- Count unique values
SELECT COUNT(DISTINCT city)     AS unique_cities    FROM customers;
SELECT COUNT(DISTINCT category) AS unique_categories FROM products;
```

---

## NULL — The "Unknown" Value

NULL is special — it's not a value, it's the absence of a value.

```sql
-- NULL comparisons ALWAYS return NULL (not true, not false)
NULL = NULL   → NULL  (not TRUE!)
NULL != NULL  → NULL
NULL > 5      → NULL
NULL = ''     → NULL

-- Correct way to check for NULL
WHERE email IS NULL
WHERE email IS NOT NULL
```

---

## COALESCE — Return First Non-NULL Value

```sql
-- Return the first non-NULL value
SELECT COALESCE(email, phone, 'No contact info') AS contact
FROM customers;

-- Replace NULL salary with 0
SELECT name, COALESCE(salary, 0) AS salary FROM employees;
```

---

## NULLIF — Return NULL if Two Values are Equal

```sql
-- If discount = 0, return NULL (to avoid division by zero)
SELECT price / NULLIF(discount, 0) AS discounted_price
FROM products;
-- If discount IS 0, NULLIF returns NULL → price/NULL = NULL (safe!)
```

---

## IFNULL (MySQL) / NVL (Oracle)

```sql
-- MySQL: IFNULL(expression, fallback)
SELECT IFNULL(email, 'No email') AS safe_email FROM customers;
```

---

## NULL in Aggregates

```sql
-- COUNT(*) counts all rows
-- COUNT(column) counts only NON-NULL values
SELECT
    COUNT(*)      AS total_rows,
    COUNT(email)  AS rows_with_email,   -- ignores NULLs
    COUNT(city)   AS rows_with_city
FROM customers;

-- SUM, AVG also ignore NULLs
SELECT AVG(salary) FROM employees;  -- average of non-NULL salaries only
```

---

## Key Takeaway

DISTINCT deduplicates query results. NULL is "unknown" — use `IS NULL` / `IS NOT NULL`, never `= NULL`. Use `COALESCE` to substitute fallback values for NULLs. Always account for NULLs in aggregate functions.
