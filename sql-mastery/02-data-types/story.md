# Chapter 2: Data Types — "Choosing the Right Container"

## The Story

Think of database columns like storage containers. You wouldn't store water in a paper bag or carry groceries in a bucket. Each type of data needs the right container — the right data type.

Choosing the wrong data type leads to: wasted storage, poor performance, incorrect sorting, and hidden bugs. Choosing correctly means fast queries, clean data, and less space.

---

## Numeric Types

```sql
-- Integers (whole numbers)
TINYINT         -- -128 to 127 (or 0 to 255 UNSIGNED)
SMALLINT        -- -32,768 to 32,767
INT / INTEGER   -- -2.1 billion to 2.1 billion  ← most common
BIGINT          -- -9.2 quintillion to 9.2 quintillion (for very large numbers)

-- Decimals (exact, use for MONEY)
DECIMAL(10, 2)  -- 10 total digits, 2 after decimal → 99999999.99
NUMERIC(10, 2)  -- same as DECIMAL in most databases

-- Floating point (approximate, NOT for money)
FLOAT           -- 4 bytes, approximate
DOUBLE          -- 8 bytes, more precise but still approximate

-- Example:
price     DECIMAL(10, 2)  -- ✅ use for currency (exact)
latitude  DOUBLE          -- ✅ use for geo coordinates (approximate ok)
user_age  TINYINT         -- ✅ 0-127 is enough for age
```

**Rule:** Always use `DECIMAL` for money, never `FLOAT`.
`FLOAT(0.1) + FLOAT(0.2) = 0.30000000000000004` — classic floating point bug!

---

## String Types

```sql
VARCHAR(n)   -- variable length string up to n chars    ← most common
CHAR(n)      -- fixed length, always padded to n chars
TEXT         -- very long text (no length limit)
TINYTEXT     -- up to 255 chars
MEDIUMTEXT   -- up to 16 MB
LONGTEXT     -- up to 4 GB

-- Examples:
name         VARCHAR(100)   -- person's name
country_code CHAR(2)        -- 'IN', 'US', 'UK' (always 2 chars → CHAR)
description  TEXT           -- long product description
password_hash CHAR(60)      -- bcrypt hash is always 60 chars → CHAR
```

**VARCHAR vs CHAR:**
- `CHAR(10)` for "hi" stores "hi        " (padded with spaces) — 10 bytes always
- `VARCHAR(10)` for "hi" stores "hi" — 2 bytes (+ 1 byte for length)
- Use `CHAR` for fixed-length values (country codes, phone codes, hashes)
- Use `VARCHAR` for everything else

---

## Date & Time Types

```sql
DATE          -- '2024-01-15'  (date only)
TIME          -- '14:30:00'    (time only)
DATETIME      -- '2024-01-15 14:30:00'  (date + time, no timezone)
TIMESTAMP     -- '2024-01-15 14:30:00'  (auto-timezone-aware, auto-updates)
YEAR          -- 2024

-- Examples:
birth_date   DATE          -- just need the date
created_at   TIMESTAMP     -- auto-sets when row is created
event_time   DATETIME      -- specific moment, no timezone
duration     TIME          -- length of an event
```

---

## Boolean Type

```sql
BOOLEAN / BOOL   -- TRUE or FALSE
-- MySQL stores as TINYINT(1): 0 = false, 1 = true
-- PostgreSQL: true actual boolean

is_active    BOOLEAN DEFAULT TRUE
is_verified  BOOLEAN DEFAULT FALSE
```

---

## Binary Types

```sql
BLOB         -- Binary Large Object (images, files)
MEDIUMBLOB   -- up to 16 MB
LONGBLOB     -- up to 4 GB

-- Note: Storing files in DB is usually bad practice.
-- Store files on disk/cloud, store the PATH in the database.
```

---

## JSON Type (Modern databases)

```sql
-- MySQL 5.7+ and PostgreSQL support native JSON
settings     JSON          -- store flexible key-value data
metadata     JSONB         -- PostgreSQL: binary JSON (faster queries)

-- Example:
CREATE TABLE products (
    id       INT PRIMARY KEY,
    name     VARCHAR(100),
    specs    JSON  -- {"ram": "16GB", "storage": "512GB", "color": "silver"}
);
```

---

## Auto-Increment / Serial

```sql
-- MySQL:
id   INT AUTO_INCREMENT PRIMARY KEY

-- PostgreSQL:
id   SERIAL PRIMARY KEY
-- or:
id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY

-- SQLite:
id   INTEGER PRIMARY KEY  -- auto-increments automatically
```

---

## Type Comparison Table

| Use Case | Best Type |
|----------|-----------|
| User ID | INT or BIGINT |
| Price/Money | DECIMAL(10,2) |
| Person's name | VARCHAR(100) |
| Country code | CHAR(2) |
| Long description | TEXT |
| Created timestamp | TIMESTAMP |
| True/False flag | BOOLEAN |
| Email address | VARCHAR(150) |
| Phone number | VARCHAR(20) — NOT INT! |
| ZIP/Pincode | VARCHAR(10) — NOT INT! |

**Never store phone numbers or pincodes as INT** — you lose leading zeros and can't store '+' signs.

---

## Key Takeaway

Right type = right performance. Use `INT` for IDs, `DECIMAL` for money, `VARCHAR` for most strings, `TIMESTAMP` for time tracking, `BOOLEAN` for flags. Getting data types right at the start saves you painful migrations later.
