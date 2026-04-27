-- ============================================================
-- CHAPTER 31: NORMALIZATION
-- ============================================================

-- ============================================================
-- DEMONSTRATING EACH NORMAL FORM WITH BEFORE/AFTER SCHEMAS
-- ============================================================

-- ============================================================
-- 1NF — Atomic Values, No Repeating Groups
-- ============================================================

-- BAD: violates 1NF — tags column holds multiple values
CREATE TABLE products_unnormalized (
    id          INT PRIMARY KEY,
    name        VARCHAR(100),
    tags        VARCHAR(200),  -- 'electronics,laptop,portable' ← NOT atomic
    phone_nums  VARCHAR(200)   -- '555-1234, 555-5678' ← repeating group
);

-- GOOD: 1NF — one value per cell
CREATE TABLE products_1nf (
    id    INT PRIMARY KEY,
    name  VARCHAR(100)
);

CREATE TABLE product_tags (
    product_id  INT,
    tag         VARCHAR(50),
    PRIMARY KEY (product_id, tag),
    FOREIGN KEY (product_id) REFERENCES products_1nf(id)
);

-- ============================================================
-- 2NF — No Partial Dependency (whole PK dependency)
-- ============================================================

-- BAD: violates 2NF — composite PK is (order_id, product_id)
-- product_name and product_price depend only on product_id, not the full PK
CREATE TABLE order_items_bad (
    order_id      INT,
    product_id    INT,
    quantity      INT,
    product_name  VARCHAR(100),   -- ← depends only on product_id
    product_price DECIMAL(10,2),  -- ← depends only on product_id
    PRIMARY KEY (order_id, product_id)
);

-- GOOD: 2NF — split product details into its own table
CREATE TABLE products_2nf (
    id    INT PRIMARY KEY,
    name  VARCHAR(100),
    price DECIMAL(10,2)
);

CREATE TABLE order_items_2nf (
    order_id    INT,
    product_id  INT,
    quantity    INT,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (product_id) REFERENCES products_2nf(id)
);

-- ============================================================
-- 3NF — No Transitive Dependency
-- ============================================================

-- BAD: violates 3NF — dept_name and dept_location depend on dept_id (not emp_id)
CREATE TABLE employees_bad (
    emp_id          INT PRIMARY KEY,
    name            VARCHAR(100),
    dept_id         INT,
    dept_name       VARCHAR(100),   -- ← depends on dept_id, not emp_id
    dept_location   VARCHAR(100)    -- ← depends on dept_id, not emp_id
);

-- GOOD: 3NF — move transitive deps to their own table
CREATE TABLE departments_3nf (
    id        INT PRIMARY KEY,
    name      VARCHAR(100),
    location  VARCHAR(100)
);

CREATE TABLE employees_3nf (
    id       INT PRIMARY KEY,
    name     VARCHAR(100),
    dept_id  INT,
    FOREIGN KEY (dept_id) REFERENCES departments_3nf(id)
);

-- ============================================================
-- ANOMALY DEMO — see why normalization matters
-- ============================================================

-- BAD denormalized orders table
CREATE TABLE orders_denorm (
    order_id       INT,
    order_date     DATE,
    customer_id    INT,
    customer_name  VARCHAR(100),
    customer_email VARCHAR(100),
    customer_city  VARCHAR(100),   -- stored redundantly on EVERY order
    product_id     INT,
    product_name   VARCHAR(100),
    quantity       INT,
    unit_price     DECIMAL(10,2)
);

-- Insert anomaly: can't record a customer without an order
-- Update anomaly: customer moves — must update 100 rows
-- Delete anomaly: delete last order → lose customer record

-- GOOD: our existing normalized schema (from ch01)
-- customers  → each customer stored ONCE
-- orders     → references customer_id
-- products   → each product stored ONCE
-- order_items→ references order_id + product_id

-- ============================================================
-- VERIFY NORMALIZATION WITH QUERIES ON OUR SCHEMA
-- ============================================================

-- Our schema is already in 3NF. Let's verify: no customer data is repeated
SELECT COUNT(DISTINCT customer_id) AS unique_customers_in_orders FROM orders;
SELECT COUNT(*) AS total_customers FROM customers;

-- Each customer's city lives in exactly one place:
SELECT name, city FROM customers LIMIT 5;

-- No redundant product data in order_items:
SELECT oi.order_id, oi.product_id, oi.quantity, oi.unit_price,
       p.name, p.category  -- product name comes from products table, not repeated
FROM order_items oi
JOIN products p ON oi.product_id = p.id
LIMIT 5;

-- ============================================================
-- DENORMALIZATION FOR PERFORMANCE (intentional)
-- ============================================================

-- Adding a pre-computed column for reporting speed
ALTER TABLE orders ADD COLUMN item_count INT;
UPDATE orders o
SET item_count = (SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.id);

-- Now reports can read item_count without a subquery
SELECT id, total, item_count FROM orders;

-- Cleanup
ALTER TABLE orders DROP COLUMN item_count;

DROP TABLE IF EXISTS orders_denorm, employees_bad, employees_3nf,
    departments_3nf, order_items_bad, order_items_2nf,
    products_2nf, product_tags, products_1nf, products_unnormalized;
