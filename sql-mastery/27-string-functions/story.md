# Chapter 27: String Functions — "Text Manipulation"

## The Story

Raw data is messy. Names have extra spaces. Emails have wrong case. You need first name and last name split. String functions are your text processing toolkit — clean, split, format, and search text in SQL.

---

## Essential String Functions

```sql
-- LENGTH
LENGTH('Hello')          -- 5 (bytes in MySQL)
CHAR_LENGTH('Hello')     -- 5 (characters — use for Unicode)

-- UPPER / LOWER
UPPER('hello')           -- 'HELLO'
LOWER('WORLD')           -- 'world'

-- TRIM / LTRIM / RTRIM (remove whitespace)
TRIM('  hello  ')        -- 'hello'
LTRIM('  hello')         -- 'hello'  (left only)
RTRIM('hello  ')         -- 'hello'  (right only)

-- SUBSTRING / SUBSTR / MID
SUBSTRING('HelloWorld', 6, 5)    -- 'World'  (start, length)
SUBSTRING('HelloWorld', -5)      -- 'World'  (from end)
LEFT('HelloWorld', 5)            -- 'Hello'
RIGHT('HelloWorld', 5)           -- 'World'

-- CONCAT / CONCAT_WS
CONCAT('Hello', ' ', 'World')         -- 'Hello World'
CONCAT_WS(', ', 'Magesh', 'Chennai')  -- 'Magesh, Chennai'  (with separator)

-- REPLACE
REPLACE('Hello World', 'World', 'SQL')  -- 'Hello SQL'

-- LOCATE / INSTR / POSITION (find position of substring)
LOCATE('lo', 'Hello World')   -- 4
INSTR('Hello World', 'lo')    -- 4

-- LPAD / RPAD (pad with characters)
LPAD('42', 5, '0')     -- '00042'
RPAD('Hi', 5, '-')     -- 'Hi---'

-- REVERSE
REVERSE('Hello')        -- 'olleH'

-- REPEAT
REPEAT('ab', 3)         -- 'ababab'

-- FORMAT (number with commas)
FORMAT(1234567.89, 2)   -- '1,234,567.89'
```

---

## Key Takeaway

String functions are essential for data cleaning and formatting. TRIM names before storing, LOWER/UPPER for consistent comparisons, SUBSTRING/CONCAT for text manipulation, REPLACE for fixing values.
