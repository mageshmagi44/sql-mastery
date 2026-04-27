-- ============================================================
-- CHAPTER 32: QUERY OPTIMIZATION
-- ============================================================

-- ============================================================
-- 1. EXPLAIN — read the query execution plan
-- ============================================================

-- Basic EXPLAIN
EXPLAIN SELECT * FROM orders WHERE customer_id = 5;

-- More detail
EXPLAIN FORMAT=JSON
SELECT o.id, c.name, o.total
FROM orders o
JOIN customers c ON o.customer_id = c.id
WHERE o.status = 'pending';

-- In MySQL 8+ / MariaDB: actual execution stats
-- EXPLAIN ANALYZE SELECT ...;

-- ============================================================
-- 2. FULL TABLE SCAN vs INDEX SCAN
-- ============================================================

-- Before adding index: type=ALL (full scan, reads every row)
EXPLAIN SELECT id, total FROM orders WHERE status = 'pending';

-- Add index, then check again:
CREATE INDEX idx_orders_status ON orders(status);
EXPLAIN SELECT id, total FROM orders WHERE status = 'pending';
-- type should now be 'ref', key = 'idx_orders_status'

-- ============================================================
-- 3. AVOID FUNCTIONS ON INDEXED COLUMNS IN WHERE
-- ============================================================

-- BAD: wrapping order_date in YEAR() prevents index use
EXPLAIN SELECT * FROM orders WHERE YEAR(order_date) = 2024;

-- GOOD: range condition allows index scan
EXPLAIN SELECT * FROM orders WHERE order_date BETWEEN '2024-01-01' AND '2024-12-31';

-- BAD: function prevents index
EXPLAIN SELECT * FROM employees WHERE UPPER(name) = 'ALICE';

-- GOOD: normalize data at insert time or use generated column
EXPLAIN SELECT * FROM employees WHERE name = 'Alice';

-- ============================================================
-- 4. SELECT * vs SELECT specific columns
-- ============================================================

-- BAD: fetches all columns, prevents covering index
SELECT * FROM products WHERE category = 'Electronics';

-- GOOD: only needed columns — can use covering index
SELECT id, name, price FROM products WHERE category = 'Electronics';

-- Covering index: index contains ALL columns in the query (no table access needed)
CREATE INDEX idx_products_cat_cover ON products(category, name, price);
EXPLAIN SELECT name, price FROM products WHERE category = 'Electronics';
-- Extra: 'Using index' means covered — fastest possible

-- ============================================================
-- 5. IN vs EXISTS — for large subqueries
-- ============================================================

-- Slower pattern (materializes entire subquery)
EXPLAIN
SELECT name FROM customers
WHERE id IN (SELECT DISTINCT customer_id FROM orders);

-- Faster pattern (short-circuits at first match)
EXPLAIN
SELECT name FROM customers c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);

-- ============================================================
-- 6. LIKE with leading wildcard — can't use index
-- ============================================================

-- BAD: %apple can't be found with a B-tree prefix scan
EXPLAIN SELECT * FROM products WHERE name LIKE '%apple%';

-- GOOD: trailing wildcard only — can use index
EXPLAIN SELECT * FROM products WHERE name LIKE 'Apple%';

-- For full-text search needs: use FULLTEXT index
ALTER TABLE products ADD FULLTEXT INDEX ft_name (name);
SELECT * FROM products WHERE MATCH(name) AGAINST ('apple' IN BOOLEAN MODE);
ALTER TABLE products DROP INDEX ft_name;

-- ============================================================
-- 7. COMPOSITE INDEXES — column order matters
-- ============================================================

-- Index on (status, order_date)
CREATE INDEX idx_orders_composite ON orders(status, order_date);

-- Uses both columns ✅
EXPLAIN SELECT * FROM orders WHERE status = 'pending' AND order_date > '2024-01-01';

-- Uses only leftmost column ✅ (still benefits)
EXPLAIN SELECT * FROM orders WHERE status = 'pending';

-- CANNOT use index (skips leftmost) ❌
EXPLAIN SELECT * FROM orders WHERE order_date > '2024-01-01';

-- ============================================================
-- 8. JOIN ORDER optimization hint
-- ============================================================

-- MySQL's optimizer usually picks the right order, but you can hint:
SELECT /*+ JOIN_ORDER(orders, customers) */ c.name, o.total
FROM orders o
JOIN customers c ON o.customer_id = c.id
WHERE o.status = 'shipped';

-- ============================================================
-- 9. AVOID SELECT DISTINCT when not needed
-- ============================================================

-- BAD: DISTINCT forces deduplication (filesort)
SELECT DISTINCT customer_id FROM orders;

-- GOOD: if you just need unique customers with orders, use EXISTS
SELECT id FROM customers c WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);

-- ============================================================
-- 10. LIMIT pushdown — add LIMIT to inner queries early
-- ============================================================

-- BAD: joins all rows then takes top 5
SELECT c.name, o.total
FROM customers c JOIN orders o ON c.id = o.customer_id
ORDER BY o.total DESC
LIMIT 5;

-- GOOD: filter orders first, then join
WITH top_orders AS (
    SELECT customer_id, total
    FROM orders
    ORDER BY total DESC
    LIMIT 5
)
SELECT c.name, t.total
FROM top_orders t
JOIN customers c ON t.customer_id = c.id;

-- ============================================================
-- 11. COUNT(*) vs COUNT(column) — performance difference
-- ============================================================

-- Fastest: COUNT(*) counts rows, no nullability check
SELECT COUNT(*) FROM orders;

-- Slightly slower: must check each value for NULL
SELECT COUNT(customer_id) FROM orders;

-- Use COUNT(DISTINCT col) only when you need unique count
SELECT COUNT(DISTINCT customer_id) FROM orders;

-- ============================================================
-- 12. SLOW QUERY LOG — enable to find slow queries
-- ============================================================

-- SET GLOBAL slow_query_log = 'ON';
-- SET GLOBAL long_query_time = 1;     -- log queries > 1 second
-- SHOW VARIABLES LIKE 'slow_query_log_file';

-- ============================================================
-- 13. SHOW STATUS — see cache hits, full scans, etc.
-- ============================================================

SHOW STATUS LIKE 'Handler_read%';   -- Handler_read_rnd_next = full table scans
SHOW STATUS LIKE 'Select_full_join%';

-- ============================================================
-- CLEANUP
-- ============================================================
DROP INDEX IF EXISTS idx_orders_status ON orders;
DROP INDEX IF EXISTS idx_orders_composite ON orders;
DROP INDEX IF EXISTS idx_products_cat_cover ON products;
