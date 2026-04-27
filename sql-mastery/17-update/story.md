# Chapter 17: UPDATE — "Changing Existing Data"

## The Story

Data changes. Prices go up. Customers move cities. Employee salaries get revised. `UPDATE` lets you change existing rows without deleting and re-inserting them.

**Golden Rule:** ALWAYS use WHERE with UPDATE. Without WHERE, you update EVERY row in the table — a catastrophic mistake.

---

## Basic UPDATE

```sql
-- Update one row
UPDATE customers SET city = 'Bangalore' WHERE id = 3;

-- Update multiple columns at once
UPDATE employees SET salary = 95000, department_id = 2 WHERE id = 4;

-- Update based on a condition
UPDATE products SET price = price * 1.1 WHERE category = 'Electronics';  -- 10% raise
```

---

## UPDATE with Expressions

```sql
-- Give all engineers a 15% raise
UPDATE employees SET salary = salary * 1.15 WHERE department_id = 1;

-- Apply discount to expensive products
UPDATE products SET price = price * 0.9 WHERE price > 50000;

-- Increment a counter
UPDATE products SET stock = stock - 1 WHERE id = 5;
```

---

## UPDATE with JOIN (MySQL)

```sql
-- Update employee salary based on department name
UPDATE employees e
JOIN departments d ON e.department_id = d.id
SET e.salary = e.salary * 1.2
WHERE d.name = 'Engineering';
```

---

## UPDATE with Subquery

```sql
-- Set all orders total = sum of their items
UPDATE orders o
SET total = (
    SELECT SUM(quantity * unit_price)
    FROM order_items
    WHERE order_id = o.id
);
```

---

## Safe UPDATE Practice

```sql
-- 1. First SELECT to see what will change:
SELECT id, name, salary FROM employees WHERE department_id = 1;

-- 2. Then UPDATE:
UPDATE employees SET salary = salary * 1.1 WHERE department_id = 1;

-- 3. Verify:
SELECT id, name, salary FROM employees WHERE department_id = 1;
```

---

## Key Takeaway

Always write SELECT first to see what rows will be affected, then write UPDATE. NEVER run UPDATE without WHERE in production. Use transactions (Chapter 21) for multi-step updates to keep data consistent.
