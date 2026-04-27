-- ============================================================
-- CHAPTER 2: DATA TYPES
-- Demonstrating all common SQL data types with real examples
-- ============================================================

-- ============================================================
-- 1. NUMERIC TYPES
-- ============================================================

CREATE TABLE numeric_demo (
    id           INT,
    tiny_num     TINYINT,           -- -128 to 127
    small_num    SMALLINT,          -- -32,768 to 32,767
    regular_num  INT,               -- most common integer
    big_num      BIGINT,            -- very large numbers
    price        DECIMAL(10, 2),    -- EXACT: use for money
    percentage   DECIMAL(5, 2),     -- e.g. 99.99
    float_num    FLOAT,             -- APPROXIMATE: don't use for money
    double_num   DOUBLE             -- more precise float
);

INSERT INTO numeric_demo VALUES
(1, 100, 30000, 1000000, 9000000000, 1999.99, 18.50, 3.14, 3.14159265);

-- Show floating point danger (why FLOAT is bad for money)
SELECT 0.1 + 0.2 AS float_result;  -- May show: 0.30000000000000004
SELECT CAST(0.1 AS DECIMAL(10,2)) + CAST(0.2 AS DECIMAL(10,2)) AS exact_result; -- 0.30

-- ============================================================
-- 2. STRING TYPES
-- ============================================================

CREATE TABLE string_demo (
    id           INT PRIMARY KEY,
    full_name    VARCHAR(100),      -- variable: saves space
    country_code CHAR(2),           -- fixed: always 2 chars
    description  TEXT,              -- unlimited long text
    pass_hash    CHAR(60),          -- bcrypt always 60 chars
    phone        VARCHAR(20),       -- NOT INT! Keep leading zeros
    pincode      VARCHAR(10)        -- NOT INT! '600001' not 600001
);

INSERT INTO string_demo VALUES
(1, 'Magesh Veera', 'IN', 'A long description...', 'hashedpassword_60chars_xxxxxxxxxx', '+91-9876543210', '600001');

-- Show CHAR padding behavior
SELECT CONCAT('[', country_code, ']') AS padded_char FROM string_demo;

-- ============================================================
-- 3. DATE AND TIME TYPES
-- ============================================================

CREATE TABLE time_demo (
    id          INT PRIMARY KEY,
    birth_date  DATE,               -- '1996-05-15'
    login_time  TIME,               -- '14:30:00'
    created_at  DATETIME,           -- '2024-01-15 14:30:00'
    updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    event_year  YEAR                -- 2024
);

INSERT INTO time_demo (id, birth_date, login_time, created_at, event_year)
VALUES (1, '1996-05-15', '14:30:00', '2024-01-15 14:30:00', 2024);

-- Useful date functions
SELECT
    birth_date,
    YEAR(birth_date)     AS birth_year,
    MONTH(birth_date)    AS birth_month,
    DAY(birth_date)      AS birth_day,
    DATEDIFF(CURDATE(), birth_date) / 365 AS age_approx
FROM time_demo;

-- ============================================================
-- 4. BOOLEAN TYPE
-- ============================================================

CREATE TABLE boolean_demo (
    id          INT PRIMARY KEY,
    username    VARCHAR(50),
    is_active   BOOLEAN DEFAULT TRUE,
    is_admin    BOOLEAN DEFAULT FALSE,
    is_verified BOOLEAN
);

INSERT INTO boolean_demo VALUES
(1, 'magesh', TRUE,  FALSE, TRUE),
(2, 'ravi',   TRUE,  TRUE,  FALSE),
(3, 'priya',  FALSE, FALSE, NULL);

SELECT username,
       CASE WHEN is_active  THEN 'Active'  ELSE 'Inactive' END AS status,
       CASE WHEN is_admin   THEN 'Admin'   ELSE 'User'     END AS role,
       CASE WHEN is_verified IS NULL THEN 'Pending'
            WHEN is_verified THEN 'Verified'
            ELSE 'Not Verified' END AS verification
FROM boolean_demo;

-- ============================================================
-- 5. AUTO INCREMENT (MySQL syntax)
-- ============================================================

CREATE TABLE auto_inc_demo (
    id         INT AUTO_INCREMENT PRIMARY KEY,  -- MySQL
    name       VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO auto_inc_demo (name) VALUES ('First'), ('Second'), ('Third');
SELECT * FROM auto_inc_demo;  -- id will be 1, 2, 3 automatically

-- ============================================================
-- 6. TYPE CONVERSION / CASTING
-- ============================================================

SELECT
    CAST('42' AS INT)               AS string_to_int,
    CAST(42 AS VARCHAR(10))         AS int_to_string,
    CAST('2024-01-15' AS DATE)      AS string_to_date,
    CAST(3.99 AS INT)               AS decimal_to_int,   -- truncates to 3
    CAST(3.99 AS DECIMAL(5,1))      AS rounded_decimal;

-- ============================================================
-- 7. CHOOSING THE RIGHT TYPE — REAL TABLE EXAMPLE
-- ============================================================

CREATE TABLE users_proper (
    id           INT AUTO_INCREMENT PRIMARY KEY,    -- INT for ID
    full_name    VARCHAR(100) NOT NULL,             -- VARCHAR for names
    email        VARCHAR(150) UNIQUE NOT NULL,      -- VARCHAR for email
    phone        VARCHAR(20),                       -- VARCHAR not INT!
    password_hash CHAR(60) NOT NULL,                -- CHAR for fixed-length hash
    age          TINYINT UNSIGNED,                  -- TINYINT: 0-255 enough for age
    balance      DECIMAL(12, 2) DEFAULT 0.00,       -- DECIMAL for money
    is_active    BOOLEAN DEFAULT TRUE,              -- BOOLEAN for flags
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Clean up
DROP TABLE IF EXISTS numeric_demo, string_demo, time_demo, boolean_demo, auto_inc_demo, users_proper;
