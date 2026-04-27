# Chapter 28: Date & Time Functions — "Working with Time"

## The Story

"Show me orders from the last 30 days." "How many days since a customer joined?" "Group sales by month." Time is everywhere in databases — date functions are essential for every real-world query.

---

## Getting Current Date/Time

```sql
NOW()          -- '2024-01-15 14:30:00'  (date + time)
CURDATE()      -- '2024-01-15'           (date only)
CURTIME()      -- '14:30:00'             (time only)
CURRENT_TIMESTAMP -- same as NOW()
SYSDATE()      -- actual execution time (vs NOW() = statement time)
```

---

## Extracting Parts

```sql
YEAR(date)     -- 2024
MONTH(date)    -- 1
DAY(date)      -- 15
HOUR(time)     -- 14
MINUTE(time)   -- 30
SECOND(time)   -- 0
DAYOFWEEK(date) -- 1=Sunday, 2=Monday ... 7=Saturday
DAYOFYEAR(date) -- 1 to 366
WEEK(date)     -- week number of year

-- OR use EXTRACT (standard SQL):
EXTRACT(YEAR FROM date)
EXTRACT(MONTH FROM date)
```

---

## Formatting Dates

```sql
DATE_FORMAT(date, format)

DATE_FORMAT(NOW(), '%Y-%m-%d')           -- '2024-01-15'
DATE_FORMAT(NOW(), '%d/%m/%Y')           -- '15/01/2024'
DATE_FORMAT(NOW(), '%W, %M %d, %Y')     -- 'Monday, January 15, 2024'
DATE_FORMAT(NOW(), '%Y-%m')             -- '2024-01'  (year-month)
DATE_FORMAT(NOW(), '%h:%i %p')          -- '02:30 PM'
```

---

## Date Arithmetic

```sql
-- Add/subtract
DATE_ADD(date, INTERVAL 7 DAY)
DATE_ADD(date, INTERVAL 1 MONTH)
DATE_SUB(date, INTERVAL 30 DAY)

-- Difference
DATEDIFF(end_date, start_date)           -- days between dates
TIMESTAMPDIFF(MONTH, start, end)         -- difference in months
TIMESTAMPDIFF(YEAR, birth_date, NOW())   -- age in years
```

---

## Filtering by Date

```sql
-- Last 30 days
WHERE order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)

-- This year
WHERE YEAR(order_date) = YEAR(CURDATE())

-- This month
WHERE YEAR(order_date) = YEAR(CURDATE())
  AND MONTH(order_date) = MONTH(CURDATE())

-- Between two dates
WHERE order_date BETWEEN '2024-01-01' AND '2024-03-31'
```

---

## Key Takeaway

Master `NOW()`, `CURDATE()`, `DATE_FORMAT()`, `DATE_ADD()`/`DATE_SUB()`, `DATEDIFF()`, and `TIMESTAMPDIFF()`. These cover 95% of all real-world date queries.
