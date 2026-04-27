# Chapter 16: UNION, INTERSECT & EXCEPT — "Combining Query Results"

## The Story

Sometimes you need to combine results from multiple separate queries. UNION stacks them vertically, INTERSECT finds what's common, EXCEPT finds what's in the first but not the second.

---

## UNION — Stack Results Together

```sql
-- All customers from Chennai AND Mumbai
SELECT name, city FROM customers WHERE city = 'Chennai'
UNION
SELECT name, city FROM customers WHERE city = 'Mumbai';

-- UNION removes duplicates. UNION ALL keeps them (faster):
SELECT name FROM customers WHERE age < 25
UNION ALL
SELECT name FROM employees WHERE salary < 60000;
```

Rules for UNION:
- Same number of columns
- Compatible data types
- Column names taken from first query

---

## INTERSECT — Only What's in BOTH (PostgreSQL/SQLite)

```sql
-- Products that are both in Electronics AND have been ordered
SELECT product_id FROM products WHERE category = 'Electronics'
INTERSECT
SELECT DISTINCT product_id FROM order_items;

-- MySQL doesn't have INTERSECT — use JOIN instead:
SELECT p.id FROM products p
JOIN order_items oi ON p.id = oi.product_id
WHERE p.category = 'Electronics';
```

---

## EXCEPT / MINUS — In First but NOT in Second

```sql
-- Customers who HAVEN'T placed an order
SELECT id FROM customers
EXCEPT
SELECT customer_id FROM orders;   -- PostgreSQL syntax

-- MySQL equivalent using NOT IN:
SELECT id FROM customers
WHERE id NOT IN (SELECT customer_id FROM orders WHERE customer_id IS NOT NULL);
```

---

## Key Takeaway

UNION combines two result sets vertically. UNION ALL is faster (no dedup). INTERSECT finds common rows. EXCEPT finds rows in first but not second. MySQL doesn't support INTERSECT/EXCEPT — use JOINs instead.
