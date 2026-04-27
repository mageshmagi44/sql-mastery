-- ============================================================
-- CHAPTER 27: STRING FUNCTIONS
-- ============================================================

-- 1. UPPER / LOWER
SELECT UPPER('hello world'), LOWER('HELLO WORLD');
SELECT name, UPPER(name), LOWER(email) FROM customers LIMIT 5;

-- 2. TRIM (remove whitespace)
SELECT TRIM('  hello  ') AS trimmed;
SELECT LTRIM('   left') AS ltrimmed, RTRIM('right   ') AS rtrimmed;
-- Clean dirty data:
UPDATE customers SET name = TRIM(name), email = LOWER(TRIM(email));

-- 3. LENGTH / CHAR_LENGTH
SELECT name, LENGTH(name) AS bytes, CHAR_LENGTH(name) AS chars FROM customers;

-- 4. SUBSTRING / LEFT / RIGHT
SELECT
    email,
    SUBSTRING_INDEX(email, '@', 1)   AS username,    -- before @
    SUBSTRING_INDEX(email, '@', -1)  AS domain,      -- after @
    LEFT(email, 5)                    AS first_5,
    RIGHT(email, 3)                   AS last_3
FROM customers;

-- 5. CONCAT / CONCAT_WS
SELECT
    CONCAT(name, ' from ', city)                           AS intro,
    CONCAT_WS(' | ', name, email, city)                    AS pipe_separated,
    CONCAT_WS(', ', city, country)                         AS location
FROM customers;

-- 6. REPLACE
SELECT REPLACE(email, '@example.com', '@company.com') AS new_email FROM customers;
SELECT REPLACE('Hello World 2024', ' ', '_') AS underscored;

-- 7. LOCATE / INSTR (find position)
SELECT
    email,
    LOCATE('@', email)               AS at_position,
    INSTR(email, '.com')             AS dotcom_pos
FROM customers;

-- 8. LPAD / RPAD (padding)
SELECT
    id,
    LPAD(id, 5, '0')       AS padded_id,     -- '00001'
    RPAD(name, 15, '.')     AS padded_name    -- 'Magesh.........'
FROM customers;

-- 9. REVERSE
SELECT name, REVERSE(name) AS reversed FROM customers LIMIT 5;

-- 10. FORMAT (number formatting)
SELECT
    price,
    FORMAT(price, 2)             AS formatted_price,
    CONCAT('₹', FORMAT(price, 0)) AS inr_price
FROM products;

-- 11. REGEXP (pattern matching)
SELECT name, email FROM customers
WHERE email REGEXP '^[a-z]+@[a-z]+\\.com$';  -- simple email validation

-- 12. Full name processing
SELECT
    name,
    SUBSTRING_INDEX(name, ' ', 1)    AS first_name,
    SUBSTRING_INDEX(name, ' ', -1)   AS last_name,
    CHAR_LENGTH(name)                 AS name_length
FROM employees;

-- 13. Clean and standardize data in a query
SELECT
    TRIM(UPPER(name))                                  AS clean_name,
    LOWER(TRIM(email))                                 AS clean_email,
    TRIM(city)                                         AS clean_city
FROM customers;

-- 14. Extract domain from email
SELECT
    email,
    SUBSTRING_INDEX(email, '@', -1) AS domain,
    COUNT(*) AS count
FROM customers
WHERE email IS NOT NULL
GROUP BY SUBSTRING_INDEX(email, '@', -1)
ORDER BY count DESC;
