-- ============================================================
-- CHAPTER 1: WHAT IS SQL
-- Run this to set up the practice database used throughout the course
-- Works in: MySQL, PostgreSQL, SQLite
-- ============================================================

-- Create our practice database (MySQL/PostgreSQL)
-- CREATE DATABASE sql_mastery;
-- USE sql_mastery;  -- MySQL only
-- \c sql_mastery;  -- PostgreSQL only

-- ============================================================
-- SETUP: Create all tables we'll use throughout the course
-- ============================================================

-- Drop tables if they exist (for re-running cleanly)
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS customers;

-- CUSTOMERS
CREATE TABLE customers (
    id         INT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(150) UNIQUE,
    city       VARCHAR(50),
    country    VARCHAR(50) DEFAULT 'India',
    age        INT,
    joined_at  DATE
);

-- DEPARTMENTS
CREATE TABLE departments (
    id   INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

-- EMPLOYEES
CREATE TABLE employees (
    id            INT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(150),
    salary        DECIMAL(10,2),
    department_id INT REFERENCES departments(id),
    manager_id    INT REFERENCES employees(id),
    hire_date     DATE
);

-- PRODUCTS
CREATE TABLE products (
    id         INT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    category   VARCHAR(50),
    price      DECIMAL(10,2),
    stock      INT DEFAULT 0
);

-- ORDERS
CREATE TABLE orders (
    id          INT PRIMARY KEY,
    customer_id INT REFERENCES customers(id),
    order_date  DATE,
    status      VARCHAR(20) DEFAULT 'pending',
    total       DECIMAL(10,2)
);

-- ORDER_ITEMS
CREATE TABLE order_items (
    id         INT PRIMARY KEY,
    order_id   INT REFERENCES orders(id),
    product_id INT REFERENCES products(id),
    quantity   INT,
    unit_price DECIMAL(10,2)
);

-- ============================================================
-- SEED DATA
-- ============================================================

INSERT INTO customers VALUES
(1, 'Magesh',   'magesh@example.com',  'Chennai',   'India', 28, '2022-01-15'),
(2, 'Ravi',     'ravi@example.com',    'Mumbai',    'India', 34, '2021-06-20'),
(3, 'Priya',    'priya@example.com',   'Delhi',     'India', 26, '2023-03-10'),
(4, 'Arun',     'arun@example.com',    'Bangalore', 'India', 31, '2022-09-05'),
(5, 'Deepa',    'deepa@example.com',   'Chennai',   'India', 29, '2021-11-30'),
(6, 'Kiran',    'kiran@example.com',   'Hyderabad', 'India', 22, '2024-01-01'),
(7, 'Siva',     'siva@example.com',    'Mumbai',    'India', 45, '2020-05-15'),
(8, 'Lakshmi',  'lakshmi@example.com', 'Chennai',   'India', 38, '2021-08-22'),
(9, 'Vijay',    'vijay@example.com',   'Coimbatore','India', 27, '2023-07-11'),
(10,'Meena',    NULL,                  'Madurai',   'India', 33, '2022-12-01');

INSERT INTO departments VALUES
(1, 'Engineering'),
(2, 'Marketing'),
(3, 'HR'),
(4, 'Sales'),
(5, 'Finance');

INSERT INTO employees VALUES
(1,  'Alice',   'alice@co.com',  95000, 1, NULL, '2019-03-15'),
(2,  'Bob',     'bob@co.com',    72000, 1, 1,    '2020-06-01'),
(3,  'Carol',   'carol@co.com',  68000, 2, NULL, '2018-11-20'),
(4,  'David',   'david@co.com',  85000, 1, 1,    '2021-01-10'),
(5,  'Eve',     'eve@co.com',    60000, 3, NULL, '2022-04-05'),
(6,  'Frank',   'frank@co.com',  78000, 4, NULL, '2020-09-15'),
(7,  'Grace',   'grace@co.com',  92000, 1, 1,    '2019-07-22'),
(8,  'Henry',   'henry@co.com',  55000, 3, 5,    '2023-01-08'),
(9,  'Ivy',     'ivy@co.com',    67000, 2, 3,    '2022-08-14'),
(10, 'Jack',    'jack@co.com',   110000,5, NULL, '2017-05-30'),
(11, 'Karen',   'karen@co.com',  74000, 4, 6,    '2021-11-03'),
(12, 'Leo',     'leo@co.com',    48000, 3, 5,    '2023-09-20');

INSERT INTO products VALUES
(1,  'Laptop',        'Electronics', 50000.00, 25),
(2,  'iPhone',        'Electronics', 79999.00, 10),
(3,  'Samsung TV',    'Electronics', 45000.00, 15),
(4,  'Desk Chair',    'Furniture',    8500.00, 40),
(5,  'Study Table',   'Furniture',    6000.00, 30),
(6,  'Notebook',      'Stationery',     150.00, 500),
(7,  'Pen Set',       'Stationery',     250.00, 300),
(8,  'Headphones',    'Electronics',  3500.00, 50),
(9,  'Mouse',         'Electronics',  1200.00, 80),
(10, 'Keyboard',      'Electronics',  2500.00, 60),
(11, 'Monitor',       'Electronics', 18000.00, 20),
(12, 'Bookshelf',     'Furniture',   12000.00, 12);

INSERT INTO orders VALUES
(1,  1, '2024-01-05', 'delivered', 52200.00),
(2,  1, '2024-02-15', 'delivered', 3750.00),
(3,  2, '2024-01-20', 'delivered', 45000.00),
(4,  3, '2024-03-01', 'shipped',   82499.00),
(5,  4, '2024-02-28', 'pending',   11000.00),
(6,  5, '2024-03-10', 'delivered',  8500.00),
(7,  2, '2024-03-15', 'cancelled',  6000.00),
(8,  6, '2024-04-01', 'pending',   21200.00),
(9,  1, '2024-04-05', 'shipped',   20500.00),
(10, 7, '2024-01-12', 'delivered', 79999.00);

INSERT INTO order_items VALUES
(1,  1,  1,  1, 50000.00),
(2,  1,  9,  1,  1200.00),
(3,  1,  7,  4,   250.00),
(4,  2,  8,  1,  3500.00),
(5,  3,  3,  1, 45000.00),
(6,  4,  2,  1, 79999.00),
(7,  4,  7,  2,   250.00),
(8,  5,  4,  1,  8500.00),
(9,  5,  5,  1,  6000.00),
(10, 6,  4,  1,  8500.00),
(11, 7,  5,  1,  6000.00),
(12, 8, 11,  1, 18000.00),
(13, 8,  9,  1,  1200.00),
(14, 9,  1,  1, 50000.00),
(15,10,  2,  1, 79999.00);

-- Verify setup
SELECT 'customers' AS tbl, COUNT(*) AS rows FROM customers
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'products',  COUNT(*) FROM products
UNION ALL SELECT 'orders',    COUNT(*) FROM orders;
