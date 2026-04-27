# Chapter 29: Window Functions — "The Sliding Lens"

## The Story

Imagine you're watching a race. Aggregate functions would give you ONE result — the winner's time. But window functions let you see EACH runner's time AND their rank, AND the leader's time — all in the same row. Window functions perform calculations ACROSS a set of rows RELATED to the current row, without collapsing them into one.

---

## The Core Syntax

```sql
function_name() OVER (
    PARTITION BY column   -- optional: divide rows into groups
    ORDER BY column       -- optional: define row order within group
    ROWS/RANGE BETWEEN ... AND ...  -- optional: frame size
)
```

---

## Ranking Functions

```sql
ROW_NUMBER()  -- unique: 1, 2, 3, 4, 5
RANK()        -- gaps on ties: 1, 2, 2, 4, 5
DENSE_RANK()  -- no gaps on ties: 1, 2, 2, 3, 4
NTILE(n)      -- divide into n buckets

-- Example: rank employees by salary within department
SELECT
    name,
    department_id,
    salary,
    ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) AS row_num,
    RANK()       OVER (PARTITION BY department_id ORDER BY salary DESC) AS rank_pos,
    DENSE_RANK() OVER (PARTITION BY department_id ORDER BY salary DESC) AS dense_pos
FROM employees;
```

---

## LAG & LEAD — Look Back / Look Ahead

```sql
LAG(column, offset, default)   -- value from N rows BEFORE
LEAD(column, offset, default)  -- value from N rows AFTER

-- Month-over-month comparison
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month)                      AS prev_month,
    revenue - LAG(revenue) OVER (ORDER BY month)            AS change,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
          / LAG(revenue) OVER (ORDER BY month), 2)          AS pct_change
FROM monthly_sales;
```

---

## FIRST_VALUE & LAST_VALUE

```sql
FIRST_VALUE(column) OVER (PARTITION BY ... ORDER BY ...)
LAST_VALUE(column)  OVER (PARTITION BY ... ORDER BY ...
                          ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)

-- Compare each employee's salary to the highest in their dept
SELECT
    name,
    salary,
    FIRST_VALUE(salary) OVER (PARTITION BY department_id ORDER BY salary DESC) AS dept_max,
    salary - FIRST_VALUE(salary) OVER (PARTITION BY department_id ORDER BY salary DESC) AS gap
FROM employees;
```

---

## Running Totals & Moving Averages

```sql
-- Running total (cumulative sum)
SUM(amount) OVER (ORDER BY date)

-- Running total reset per group
SUM(amount) OVER (PARTITION BY customer_id ORDER BY order_date)

-- 3-row moving average
AVG(amount) OVER (ORDER BY date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
```

---

## NTILE — Percentile Buckets

```sql
-- Split employees into salary quartiles
NTILE(4) OVER (ORDER BY salary DESC) AS quartile
-- 1 = top 25%, 2 = next 25%, etc.
```

---

## Key Takeaway

Window functions add computed columns WITHOUT collapsing rows — unlike GROUP BY. Use `ROW_NUMBER` for unique ranks, `RANK`/`DENSE_RANK` for ties, `LAG`/`LEAD` for row-to-row comparisons, `SUM OVER` for running totals. `PARTITION BY` is the window equivalent of `GROUP BY`.
