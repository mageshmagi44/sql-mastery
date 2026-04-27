# Chapter 13: LEFT, RIGHT & FULL OUTER JOIN — "Including Non-Matches"

## The Story

INNER JOIN drops customers with no orders. But what if you NEED to see all customers — even those who never ordered? LEFT JOIN is your answer. It keeps ALL rows from the left table, even if there's no match in the right.

---

## LEFT JOIN (LEFT OUTER JOIN)

Keep ALL from left, matching from right (or NULL if no match):

```sql
SELECT c.name, o.total
FROM customers c           -- ALL customers included
LEFT JOIN orders o ON c.id = o.customer_id;
-- Customers with no orders → o.total = NULL
```

```
Customers:   Orders:       LEFT JOIN result:
Magesh    ←→ order 1     → Magesh | 52200
Magesh    ←→ order 2     → Magesh | 3750
Ravi      ←→ order 3     → Ravi   | 45000
Vijay     (no orders)    → Vijay  | NULL  ← included!
```

---

## RIGHT JOIN (RIGHT OUTER JOIN)

Keep ALL from right, matching from left (or NULL if no match):

```sql
SELECT c.name, o.total
FROM customers c
RIGHT JOIN orders o ON c.id = o.customer_id;
-- All orders included even if customer was deleted
```

Note: RIGHT JOIN is rare — you can always rewrite it as LEFT JOIN by swapping table order.

---

## FULL OUTER JOIN

Keep ALL rows from BOTH tables (MySQL doesn't support this natively):

```sql
-- PostgreSQL
SELECT c.name, o.total
FROM customers c
FULL OUTER JOIN orders o ON c.id = o.customer_id;

-- MySQL equivalent (using UNION)
SELECT c.name, o.total FROM customers c LEFT  JOIN orders o ON c.id = o.customer_id
UNION
SELECT c.name, o.total FROM customers c RIGHT JOIN orders o ON c.id = o.customer_id;
```

---

## The "Find Unmatched Rows" Pattern

```sql
-- Find customers with NO orders
SELECT c.name, c.email
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;  ← this is the key! Filter for NULLs after LEFT JOIN

-- Find products never ordered
SELECT p.name, p.price
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
WHERE oi.id IS NULL;
```

---

## Visual Summary

```
INNER JOIN:  A ∩ B  (only matching rows)
LEFT  JOIN:  A ∪ (A ∩ B)  (all of A + matches from B)
RIGHT JOIN:  B ∪ (A ∩ B)  (all of B + matches from A)
FULL  JOIN:  A ∪ B  (everything from both)
```

---

## Key Takeaway

Use LEFT JOIN when you want ALL rows from the left table regardless of matches. Use the `WHERE right.id IS NULL` pattern to find rows with no match — this is one of the most useful SQL patterns in real work.
