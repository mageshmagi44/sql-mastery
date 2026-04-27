# Chapter 4: INSERT — "Putting Data In"

## The Story

You've built the filing cabinet (table). Now it's time to file documents (rows). `INSERT INTO` is how you add data — one row, multiple rows, or data copied from another table.

---

## Basic INSERT

```sql
-- Insert with all columns (must match exact column order)
INSERT INTO products VALUES (1, 'Laptop', 'Electronics', 50000.00, 25);

-- Insert with named columns (recommended — order doesn't matter)
INSERT INTO products (name, price, category, stock)
VALUES ('iPhone', 79999.00, 'Electronics', 10);
```

---

## Insert Multiple Rows (One Statement)

```sql
INSERT INTO products (name, category, price, stock) VALUES
('Laptop',     'Electronics', 50000.00, 25),
('iPhone',     'Electronics', 79999.00, 10),
('Desk Chair', 'Furniture',    8500.00, 40),
('Notebook',   'Stationery',    150.00, 500);
-- All 4 rows inserted in ONE query — much faster than 4 separate INSERTs
```

---

## INSERT OR IGNORE / ON DUPLICATE KEY

```sql
-- MySQL: Skip if duplicate key
INSERT IGNORE INTO customers (id, name, email)
VALUES (1, 'Magesh', 'magesh@example.com');

-- MySQL: Insert or update if exists
INSERT INTO customers (id, name, email)
VALUES (1, 'Magesh Updated', 'new@example.com')
ON DUPLICATE KEY UPDATE name = VALUES(name), email = VALUES(email);

-- PostgreSQL: ON CONFLICT
INSERT INTO customers (id, name, email)
VALUES (1, 'Magesh', 'magesh@example.com')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;

-- PostgreSQL: Skip on conflict
INSERT INTO customers (id, name) VALUES (1, 'Test')
ON CONFLICT (id) DO NOTHING;
```

---

## INSERT from SELECT

```sql
-- Copy rows from one table to another
INSERT INTO customers_archive (id, name, email)
SELECT id, name, email FROM customers WHERE joined_at < '2022-01-01';

-- Create and fill in one shot
CREATE TABLE premium_customers AS
    SELECT * FROM customers WHERE age >= 30;
```

---

## Default Values

```sql
CREATE TABLE tasks (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    title      VARCHAR(200) NOT NULL,
    status     VARCHAR(20)  DEFAULT 'pending',
    created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- Only provide required columns — defaults fill the rest
INSERT INTO tasks (title) VALUES ('Build the login page');
-- status = 'pending', created_at = now()  ← auto-filled

-- Explicitly use DEFAULT keyword
INSERT INTO tasks (title, status) VALUES ('Fix bug', DEFAULT);
```

---

## NULL Values

```sql
INSERT INTO customers (id, name, email, city) VALUES
(1, 'Magesh', 'm@m.com', NULL);  -- city is explicitly NULL

-- Or just omit it if no DEFAULT is set:
INSERT INTO customers (id, name, email) VALUES (2, 'Ravi', 'r@r.com');
-- city will be NULL automatically
```

---

## Key Takeaway

Always use named columns in INSERT — it's safer and survives table alterations. Batch INSERT multiple rows in one statement for better performance. Use `ON DUPLICATE KEY UPDATE` / `ON CONFLICT` for upsert (insert or update) patterns.
