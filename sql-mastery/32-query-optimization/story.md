# Chapter 32: Query Optimization — "Making Queries Fast"

## The Story

You wrote a query that works perfectly — but on a table with 10 million rows it takes 45 seconds. A customer is waiting. Query optimization is the skill of understanding WHY a query is slow and fixing it. The database has an optimizer, but it needs your help: the right indexes, the right query shape, and avoiding patterns that force full table scans.

---

## EXPLAIN — Read the Query Plan

```sql
EXPLAIN SELECT * FROM orders WHERE customer_id = 5;
```

Key columns to read:
- `type` — access method (best to worst: `const` → `ref` → `range` → `ALL`)
- `rows` — estimated rows scanned (lower = better)
- `key` — which index was used (NULL = full scan!)
- `Extra` — notes: "Using index", "Using filesort", "Using temporary" (red flags)

```sql
EXPLAIN FORMAT=JSON SELECT ...;   -- detailed JSON output
EXPLAIN ANALYZE SELECT ...;       -- MySQL 8+ / PostgreSQL: actual execution stats
```

---

## The Big Wins

### 1. Index the columns in WHERE, JOIN, ORDER BY
```sql
-- Slow: full table scan
SELECT * FROM orders WHERE status = 'pending';

-- Fix: add index
CREATE INDEX idx_orders_status ON orders(status);
```

### 2. Avoid functions on indexed columns in WHERE
```sql
-- BAD: can't use index on order_date
WHERE YEAR(order_date) = 2024

-- GOOD: index can be used
WHERE order_date BETWEEN '2024-01-01' AND '2024-12-31'
```

### 3. SELECT only what you need
```sql
-- BAD: fetches all columns, can't use covering index
SELECT * FROM products WHERE category = 'Electronics';

-- GOOD: only fetch needed columns
SELECT id, name, price FROM products WHERE category = 'Electronics';
```

### 4. Use EXISTS instead of IN for large subqueries
```sql
-- Slower on large data
WHERE id IN (SELECT customer_id FROM orders)

-- Faster: stops at first match
WHERE EXISTS (SELECT 1 FROM orders WHERE orders.customer_id = customers.id)
```

### 5. Avoid leading wildcards in LIKE
```sql
-- BAD: can't use index (leading wildcard)
WHERE name LIKE '%apple%'

-- GOOD: can use index (trailing wildcard only)
WHERE name LIKE 'apple%'
```

### 6. Composite index column order matters
```sql
-- Index on (status, order_date) helps:
WHERE status = 'pending' AND order_date > '2024-01-01'  -- ✅ both columns used
WHERE status = 'pending'                                  -- ✅ leftmost used
WHERE order_date > '2024-01-01'                           -- ❌ skips leftmost!
```

---

## Slow Query Log (MySQL)

```sql
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 1;  -- log queries over 1 second
SHOW VARIABLES LIKE 'slow_query_log_file';  -- find the log file
```

---

## Key Takeaway

Read `EXPLAIN` output before guessing. Add indexes on WHERE/JOIN/ORDER BY columns. Never call functions on indexed columns in WHERE. Fetch only needed columns. Prefer `EXISTS` over `IN` for subqueries. Use composite indexes with the most selective column first. Measure before and after every change.
