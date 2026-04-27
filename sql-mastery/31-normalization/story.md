# Chapter 31: Normalization — "Eliminating Redundancy"

## The Story

Imagine a spreadsheet with every order: customer name, email, and address repeated on every row. When a customer moves, you update 50 rows. When you miss one — corruption. Normalization is the process of organizing tables to eliminate redundancy and prevent update/insert/delete anomalies.

---

## The Normal Forms

### 1NF — First Normal Form
**Rule:** Every column has atomic (indivisible) values. No repeating groups.

```sql
-- BAD — violates 1NF (multiple values in one column)
-- | order_id | products          |
-- | 1        | Apple, Banana     |  ← not atomic!

-- GOOD — 1NF: each cell holds one value
-- | order_id | product   |
-- | 1        | Apple     |
-- | 1        | Banana    |
```

### 2NF — Second Normal Form
**Rule:** Must be 1NF + every non-key column depends on the WHOLE primary key (no partial dependency).

Only matters when the primary key is composite (multiple columns).

```sql
-- BAD — order_items table with composite PK (order_id, product_id)
-- | order_id | product_id | qty | product_name | product_price |
--                                  ↑ depends only on product_id, not both!

-- GOOD — move product details to products table
-- order_items: (order_id, product_id, qty)
-- products:    (product_id, product_name, product_price)
```

### 3NF — Third Normal Form
**Rule:** Must be 2NF + no transitive dependencies (non-key column depends on another non-key column).

```sql
-- BAD — employees table
-- | emp_id | name | dept_id | dept_name | dept_location |
--                              ↑ dept_name depends on dept_id, not emp_id!

-- GOOD — split into two tables
-- employees:   (emp_id, name, dept_id)
-- departments: (dept_id, dept_name, dept_location)
```

### BCNF — Boyce-Codd Normal Form
**Rule:** Stricter 3NF. Every determinant must be a candidate key. Handles edge cases with multiple overlapping candidate keys.

---

## Denormalization — When to Break the Rules

Sometimes you intentionally denormalize for performance:
- Data warehouses / reporting (read-heavy, wide fact tables)
- Caching computed values (total_price column instead of recalculating)
- Search systems (flattened documents)

**Rule of thumb:** Normalize first, then denormalize selectively with evidence (slow queries, profiling data).

---

## Update Anomalies (Why Normalization Matters)

Without normalization:
- **Insert anomaly** — can't add a department without adding an employee
- **Update anomaly** — changing a city name requires updating 1,000 rows
- **Delete anomaly** — deleting the last employee in a dept loses the dept info

With normalization these don't exist — data lives in exactly one place.

---

## Key Takeaway

1NF = atomic values. 2NF = no partial key dependency. 3NF = no transitive dependency. Think of it as: put each FACT in ONE place. When data changes, update one row, one table. The result: no redundancy, no anomalies, and a schema that grows cleanly.
