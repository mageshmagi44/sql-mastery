# Chapter 22: Views — "Saved Queries You Can Query Like Tables"

## The Story

You write a complex 10-table JOIN query that your entire team uses daily. Instead of everyone copy-pasting the same query, you save it as a VIEW. Now anyone can just `SELECT * FROM customer_order_summary` — the complexity is hidden.

A view is a named, stored SELECT query. It looks and behaves like a table, but the data isn't stored — it's computed live each time you query the view.

---

## Creating a View

```sql
CREATE VIEW customer_order_summary AS
SELECT
    c.id,
    c.name,
    c.city,
    COUNT(o.id)     AS total_orders,
    SUM(o.total)    AS total_spent
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name, c.city;

-- Now use it like a table:
SELECT * FROM customer_order_summary WHERE city = 'Chennai';
SELECT * FROM customer_order_summary WHERE total_spent > 50000 ORDER BY total_spent DESC;
```

---

## Benefits

1. **Simplicity** — hide complex joins behind a simple name
2. **Security** — expose only certain columns (hide passwords, salaries)
3. **Reusability** — one definition, used everywhere
4. **Consistency** — everyone queries the same logic

---

## Updatable Views (Simple Views)

```sql
-- Simple view on one table = can INSERT/UPDATE/DELETE
CREATE VIEW active_customers AS
SELECT id, name, email FROM customers WHERE is_active = TRUE;

UPDATE active_customers SET email = 'new@email.com' WHERE id = 1;  -- works!
```

Complex views (with GROUP BY, DISTINCT, JOINs) are NOT updatable.

---

## WITH CHECK OPTION

```sql
-- Prevents updating the view to a row that the view would no longer see
CREATE VIEW chennai_customers AS
SELECT * FROM customers WHERE city = 'Chennai'
WITH CHECK OPTION;

-- This would fail — you'd be moving the customer OUT of the view:
UPDATE chennai_customers SET city = 'Mumbai' WHERE id = 1;  -- ERROR
```

---

## Materialized Views (PostgreSQL)

PostgreSQL supports MATERIALIZED VIEWS — the results are stored (cached):
```sql
-- PostgreSQL only
CREATE MATERIALIZED VIEW monthly_revenue AS
SELECT DATE_TRUNC('month', order_date) AS month, SUM(total)
FROM orders GROUP BY 1;

REFRESH MATERIALIZED VIEW monthly_revenue;  -- update the cache
```

---

## Key Takeaway

Views are saved SELECT queries. Use them to simplify complex queries, restrict column access, and ensure consistent business logic across all queries. They're especially useful for reporting and API backend queries.
