# Chapter 21: Transactions — "All or Nothing"

## The Story

You're transferring ₹10,000 from Account A to Account B. Step 1: Deduct ₹10,000 from A. Step 2: Add ₹10,000 to B.

What if the server crashes after Step 1 but before Step 2? ₹10,000 vanishes from A but never arrives at B. Money destroyed. This is a catastrophic bug.

**Transactions** solve this with a guarantee: either BOTH steps complete, or NEITHER does. All or nothing.

---

## ACID Properties

| Property | Meaning |
|----------|---------|
| **A**tomicity | All operations complete or none do |
| **C**onsistency | Database stays valid before and after |
| **I**solation | Concurrent transactions don't interfere |
| **D**urability | Committed changes survive crashes |

---

## Basic Transaction

```sql
BEGIN;  -- or START TRANSACTION;

UPDATE accounts SET balance = balance - 10000 WHERE id = 1;
UPDATE accounts SET balance = balance + 10000 WHERE id = 2;

COMMIT;  -- make changes permanent
-- or
ROLLBACK;  -- undo ALL changes back to BEGIN
```

---

## SAVEPOINT — Partial Rollback

```sql
BEGIN;

INSERT INTO orders (...) VALUES (...);
SAVEPOINT after_order;

INSERT INTO order_items (...) VALUES (...);
SAVEPOINT after_items;

-- Oops! Payment failed
ROLLBACK TO after_order;  -- undoes order_items but keeps orders

-- Or:
ROLLBACK;  -- undoes EVERYTHING back to BEGIN
```

---

## Auto-Commit

MySQL is in auto-commit mode by default — every statement is its own transaction.

```sql
SET autocommit = 0;  -- turn off auto-commit
-- ... do stuff ...
COMMIT;              -- must commit manually
SET autocommit = 1;  -- turn back on
```

---

## Transaction Isolation Levels

```sql
-- Most permissive to most strict:
READ UNCOMMITTED  -- can read dirty (uncommitted) data
READ COMMITTED    -- reads only committed data
REPEATABLE READ   -- same row returns same value within transaction (MySQL default)
SERIALIZABLE      -- fully isolated (slowest)

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
```

---

## Key Takeaway

Transactions guarantee atomicity — everything succeeds or everything is rolled back. Use transactions whenever you have multiple related changes that must succeed or fail together (bank transfers, order placement, inventory management).
