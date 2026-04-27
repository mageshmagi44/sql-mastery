# Chapter 18: DELETE & TRUNCATE — "Removing Data"

## DELETE vs TRUNCATE

| Feature | DELETE | TRUNCATE |
|---------|--------|----------|
| Filters with WHERE | ✅ Yes | ❌ No — removes all |
| Can be rolled back | ✅ Yes | ❌ No (in MySQL) |
| Resets AUTO_INCREMENT | ❌ No | ✅ Yes |
| Speed for full wipe | Slow | Fast |
| Triggers fire | ✅ Yes | ❌ No |

**Rule:** For removing specific rows → `DELETE`. For wiping a whole table → `TRUNCATE`.

## Golden Rule

```sql
-- ALWAYS preview before deleting:
SELECT * FROM customers WHERE city = 'Unknown';   -- see first
DELETE FROM customers WHERE city = 'Unknown';     -- then delete
```

`DELETE` without `WHERE` = deletes every row. Add WHERE — always.
