# Chapter 30: CTEs (WITH Clause) — "Named Temporary Queries"

## The Story

Imagine you're solving a multi-step math problem. You could cram everything into one giant formula — or you could write intermediate results on a notepad and refer to them by name. CTEs (Common Table Expressions) are your SQL notepad. They let you name a query, then USE that name as if it were a table.

---

## Basic CTE Syntax

```sql
WITH cte_name AS (
    SELECT ...   -- this is the CTE
)
SELECT * FROM cte_name;  -- use it here
```

No semicolon after the CTE. The whole thing is ONE statement.

---

## Multiple CTEs (Chain Them)

```sql
WITH
  first_cte AS (SELECT ...),
  second_cte AS (SELECT ... FROM first_cte),
  third_cte AS (SELECT ... FROM second_cte)
SELECT * FROM third_cte;
```

Separate each CTE with a comma. Later CTEs can reference earlier ones.

---

## CTE vs Subquery — When to Use CTE

| Situation | CTE | Subquery |
|-----------|-----|----------|
| Readability of complex logic | ✅ Better | ❌ Nested mess |
| Reuse the same result twice | ✅ Write once | ❌ Repeat twice |
| Recursive queries | ✅ Only option | ❌ Can't do it |
| Simple one-off filter | Fine | ✅ Simpler |

---

## Recursive CTEs — Walking Trees and Hierarchies

```sql
WITH RECURSIVE hierarchy AS (
    -- Anchor: starting point (no self-reference)
    SELECT id, name, manager_id, 0 AS level
    FROM employees
    WHERE manager_id IS NULL        -- CEO / root

    UNION ALL

    -- Recursive: join back to CTE itself
    SELECT e.id, e.name, e.manager_id, h.level + 1
    FROM employees e
    JOIN hierarchy h ON e.manager_id = h.id
)
SELECT level, name FROM hierarchy ORDER BY level, name;
```

The recursive CTE has two parts joined by `UNION ALL`:
1. **Anchor** — the starting rows (base case)
2. **Recursive member** — joins the CTE to itself

---

## CTE for Running Totals and Complex Aggregations

```sql
WITH dept_stats AS (
    SELECT
        department_id,
        COUNT(*)    AS headcount,
        AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
),
company_avg AS (
    SELECT AVG(salary) AS overall_avg FROM employees
)
SELECT
    d.name,
    ds.headcount,
    ROUND(ds.avg_salary, 2) AS dept_avg,
    ROUND(ca.overall_avg, 2) AS company_avg
FROM dept_stats ds
JOIN departments d  ON ds.department_id = d.id
CROSS JOIN company_avg ca
ORDER BY ds.avg_salary DESC;
```

---

## Key Takeaway

CTEs make complex queries readable by naming intermediate results. Use them to break multi-step logic into clear stages, reuse the same derived result multiple times, and — with `WITH RECURSIVE` — walk hierarchies like org charts and category trees. One WITH, multiple CTEs, infinite clarity.
