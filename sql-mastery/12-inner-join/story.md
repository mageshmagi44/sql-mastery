# Chapter 12: INNER JOIN — "Combining Related Tables"

## The Story

Your data is split across multiple tables — customers in one, orders in another, products in a third. An INNER JOIN is like a marriage ceremony — it pairs up rows from two tables that MATCH on a condition, discarding rows that have no match.

---

## How INNER JOIN Works

```
customers:         orders:              INNER JOIN result:
┌────┬────────┐   ┌────┬──────────┐   ┌────┬────────┬───────┐
│ id │ name   │   │ id │ cust_id  │   │cid │ name   │ total │
├────┼────────┤   ├────┼──────────┤   ├────┼────────┼───────┤
│  1 │ Magesh │   │  1 │    1     │   │  1 │ Magesh │ 52200 │
│  2 │ Ravi   │   │  2 │    1     │   │  1 │ Magesh │  3750 │
│  3 │ Priya  │   │  3 │    2     │   │  2 │ Ravi   │ 45000 │
│  9 │ No ord │   └────┴──────────┘   │  3 │ Priya  │ 82499 │
└────┴────────┘                       └────┴────────┴───────┘
                                       Customer 9 NOT included — no orders
```

INNER JOIN only keeps rows where the condition matches in BOTH tables.

---

## Syntax

```sql
SELECT columns
FROM   table_a
INNER JOIN table_b ON table_a.key = table_b.foreign_key;

-- INNER is optional: JOIN alone = INNER JOIN
SELECT c.name, o.total
FROM customers c
JOIN orders o ON c.id = o.customer_id;
```

---

## Three-Table JOIN

```sql
SELECT c.name, o.id AS order_id, p.name AS product, oi.quantity
FROM customers c
JOIN orders      o  ON c.id        = o.customer_id
JOIN order_items oi ON o.id        = oi.order_id
JOIN products    p  ON oi.product_id = p.id;
```

---

## JOIN with Aggregation

```sql
-- Total spent per customer (with customer name)
SELECT c.name, COUNT(o.id) AS orders, SUM(o.total) AS total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name
ORDER BY total_spent DESC;
```

---

## Key Takeaway

INNER JOIN returns only rows with matches in BOTH tables. It's the most common join type. Use short table aliases (`c`, `o`, `p`) to keep queries readable. Chain multiple JOINs to combine 3, 4, 5+ tables.
