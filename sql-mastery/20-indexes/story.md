# Chapter 20: Indexes — "Making Queries Lightning Fast"

## The Story

Without an index, MySQL reads EVERY row to find what you want (full table scan). With a million rows, a query taking 2 seconds without an index takes 2 milliseconds with one. Indexes are like the index at the back of a book — instead of reading every page to find "photosynthesis", you go straight to page 47.

---

## How Indexes Work

A B-Tree index is like a sorted list with pointers:
```
Email index:
alice@co.com   → row 1
bob@co.com     → row 2
carol@co.com   → row 3
...
→ Binary search: find "carol@co.com" in O(log n) instead of O(n)
```

---

## Creating Indexes

```sql
-- Basic index
CREATE INDEX idx_city ON customers(city);

-- Unique index (enforces uniqueness AND speeds up queries)
CREATE UNIQUE INDEX idx_email ON customers(email);

-- Composite index (multiple columns — order matters!)
CREATE INDEX idx_dept_salary ON employees(department_id, salary);

-- Index on inline (with table creation)
CREATE TABLE users (
    id    INT PRIMARY KEY,  -- PRIMARY KEY automatically creates an index
    email VARCHAR(150) UNIQUE,  -- UNIQUE creates an index
    city  VARCHAR(50),
    INDEX idx_city (city)   -- explicit index
);
```

---

## When to Add an Index

✅ Add index when:
- Column used in `WHERE` clause frequently
- Column used in `JOIN` condition
- Column used in `ORDER BY`
- Column has high cardinality (many distinct values)
- Large table (100K+ rows)

❌ Don't add index when:
- Small table (full scan is fine)
- Column with low cardinality (`is_active` only has 2 values)
- Column rarely queried
- Write-heavy table (indexes slow down INSERT/UPDATE/DELETE)

---

## EXPLAIN — See How MySQL Uses Indexes

```sql
EXPLAIN SELECT * FROM employees WHERE department_id = 1;
-- Look at: type, key, rows
-- type = 'ALL' → full scan (BAD)
-- type = 'ref' → using index (GOOD)
-- type = 'const' → using primary key (BEST)
```

---

## Types of Indexes

```sql
-- B-Tree (default) — for equality and range queries
CREATE INDEX idx_salary ON employees(salary);

-- FULLTEXT — for searching text (MySQL)
CREATE FULLTEXT INDEX idx_content ON posts(title, content);
SELECT * FROM posts WHERE MATCH(title, content) AGAINST('mysql tutorial');

-- SPATIAL — for geographic data (MySQL)
CREATE SPATIAL INDEX idx_location ON places(coordinates);
```

---

## Composite Index — Column Order Matters!

```sql
CREATE INDEX idx_dept_sal ON employees(department_id, salary);

-- This uses the index:
WHERE department_id = 1                        -- ✅ leftmost prefix
WHERE department_id = 1 AND salary > 70000    -- ✅ full index
WHERE department_id = 1 ORDER BY salary       -- ✅

-- This does NOT use the index:
WHERE salary > 70000                           -- ❌ not the leftmost column
```

---

## Key Takeaway

Indexes dramatically speed up reads but slow down writes. Add indexes on columns used in WHERE, JOIN, and ORDER BY. Use EXPLAIN to diagnose slow queries. Don't over-index — every index has a write cost.
