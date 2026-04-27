# Chapter 14: SELF JOIN & CROSS JOIN

## SELF JOIN — A Table Joining Itself

The Story: An employee table has a `manager_id` that references another row in the SAME table. To get both the employee's name AND the manager's name, you join `employees` to itself.

```sql
-- e = employee row, m = manager row (same table, two aliases)
SELECT e.name AS employee, m.name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.id;
```

Real use cases:
- Employee-manager hierarchies
- Friend relationships in social networks
- Product comparisons
- Category-subcategory trees

---

## CROSS JOIN — Every Combination

CROSS JOIN produces a Cartesian product — every row from table A combined with every row from table B.

```sql
SELECT a.name AS size, b.name AS color
FROM sizes a
CROSS JOIN colors b;
-- 3 sizes × 4 colors = 12 combinations
```

Real use cases:
- Generate all combinations (sizes × colors for inventory)
- Build a calendar (dates × times)
- Test data generation

---

## Key Takeaway

SELF JOIN = joining a table to itself (use two aliases). Used for hierarchical data (employees/managers). CROSS JOIN = Cartesian product (every row × every row). Used for generating combinations.
