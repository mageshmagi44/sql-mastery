# Chapter 3: CREATE TABLE — "Building the Blueprint"

## The Story

Before you can store any data, you need to build the container. `CREATE TABLE` is like designing a form with labeled fields before you print thousands of copies. Every row filled out later must match the form's structure.

---

## Basic CREATE TABLE

```sql
CREATE TABLE table_name (
    column_name  data_type  constraints,
    column_name  data_type  constraints,
    ...
);
```

---

## A Real Example

```sql
CREATE TABLE students (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(150) UNIQUE NOT NULL,
    age        INT,
    grade      CHAR(1),
    enrolled   BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

---

## Inline Constraints (on the column)

```sql
CREATE TABLE products (
    id        INT PRIMARY KEY,             -- must be unique, not null
    name      VARCHAR(100) NOT NULL,       -- cannot be empty
    price     DECIMAL(10,2) DEFAULT 0.00, -- default value
    email     VARCHAR(150) UNIQUE,         -- no duplicates
    age       INT CHECK (age >= 0),        -- must satisfy condition
    status    VARCHAR(20) DEFAULT 'active'
);
```

---

## Table-level Constraints (after all columns)

```sql
CREATE TABLE order_items (
    order_id   INT,
    product_id INT,
    quantity   INT NOT NULL,
    -- Composite primary key (two columns together = unique)
    PRIMARY KEY (order_id, product_id),
    -- Foreign keys
    FOREIGN KEY (order_id)   REFERENCES orders(id)   ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
);
```

---

## ALTER TABLE — Modifying Existing Tables

```sql
-- Add a column
ALTER TABLE customers ADD COLUMN phone VARCHAR(20);

-- Drop a column
ALTER TABLE customers DROP COLUMN phone;

-- Rename a column (MySQL 8+ / PostgreSQL)
ALTER TABLE customers RENAME COLUMN name TO full_name;

-- Change data type (MySQL)
ALTER TABLE customers MODIFY COLUMN age TINYINT;

-- Add a constraint
ALTER TABLE customers ADD CONSTRAINT chk_age CHECK (age >= 0);

-- Add a foreign key
ALTER TABLE orders ADD FOREIGN KEY (customer_id) REFERENCES customers(id);

-- Add an index
ALTER TABLE customers ADD INDEX idx_email (email);
```

---

## DROP and TRUNCATE

```sql
-- Remove the entire table (structure + data)
DROP TABLE students;

-- Keep structure, delete all rows (faster than DELETE)
TRUNCATE TABLE students;

-- Safe drop (no error if table doesn't exist)
DROP TABLE IF EXISTS students;
```

---

## CREATE TABLE AS SELECT (Copy Table)

```sql
-- Create a new table from a query result
CREATE TABLE high_earners AS
    SELECT * FROM employees WHERE salary > 80000;

-- Create structure only (no data)
CREATE TABLE employees_backup LIKE employees;  -- MySQL
-- PostgreSQL:
CREATE TABLE employees_backup AS SELECT * FROM employees WHERE 1=0;
```

---

## Key Takeaway

`CREATE TABLE` defines the shape and rules for your data. Use `NOT NULL` generously, set `DEFAULT` values for optional fields, use `PRIMARY KEY` for unique identification, and `FOREIGN KEY` to enforce relationships. Getting the schema right is the most important investment in your database.
