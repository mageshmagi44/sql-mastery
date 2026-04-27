# Chapter 19: Constraints — "Rules That Protect Data Integrity"

## The Story

Without constraints, your database is like a form with no validation. Someone can enter a negative price, a duplicate email, a foreign key pointing to a row that doesn't exist. Constraints are the database's built-in validation rules — enforced at the database level, not just the application level.

---

## The 6 Constraint Types

### 1. PRIMARY KEY — Unique identifier for each row
```sql
id INT PRIMARY KEY                    -- single column
PRIMARY KEY (order_id, product_id)    -- composite
```

### 2. NOT NULL — Column cannot be empty
```sql
name VARCHAR(100) NOT NULL
email VARCHAR(150) NOT NULL
```

### 3. UNIQUE — No duplicate values
```sql
email VARCHAR(150) UNIQUE
UNIQUE (first_name, last_name)  -- composite unique
```

### 4. FOREIGN KEY — References another table (referential integrity)
```sql
customer_id INT,
FOREIGN KEY (customer_id) REFERENCES customers(id)
    ON DELETE CASCADE    -- when parent deleted, delete children too
    ON UPDATE CASCADE    -- when parent's id changes, update children
```

ON DELETE options:
- `CASCADE` — delete children when parent is deleted
- `RESTRICT` — prevent deleting parent if children exist
- `SET NULL` — set FK to NULL when parent deleted
- `NO ACTION` — same as RESTRICT (default)

### 5. CHECK — Value must satisfy a condition
```sql
age    INT          CHECK (age >= 0 AND age <= 120)
price  DECIMAL(10,2) CHECK (price >= 0)
status VARCHAR(20)  CHECK (status IN ('active','inactive','pending'))
```

### 6. DEFAULT — Fallback value when not provided
```sql
status     VARCHAR(20) DEFAULT 'pending'
created_at TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
is_active  BOOLEAN     DEFAULT TRUE
```

---

## Adding Constraints to Existing Tables

```sql
ALTER TABLE employees ADD CONSTRAINT chk_salary CHECK (salary >= 0);
ALTER TABLE users ADD CONSTRAINT uk_email UNIQUE (email);
ALTER TABLE orders ADD CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES customers(id);
ALTER TABLE users ADD CONSTRAINT nn_name NOT NULL;  -- MySQL: use MODIFY
ALTER TABLE users MODIFY COLUMN name VARCHAR(100) NOT NULL;
```

---

## Dropping Constraints

```sql
ALTER TABLE employees DROP CONSTRAINT chk_salary;   -- PostgreSQL
ALTER TABLE employees DROP CHECK chk_salary;         -- MySQL
ALTER TABLE orders DROP FOREIGN KEY fk_customer;     -- MySQL
```

---

## Key Takeaway

Constraints are your last line of defense against bad data. They enforce rules at the database level — even if your application has a bug, the database won't accept invalid data. Use PRIMARY KEY, NOT NULL, UNIQUE, FOREIGN KEY, and CHECK generously.
