# SQL Mastery — Complete Learning Path (Beginner to Expert)

Each folder: `story.md` (story explanation) + `example.sql` (runnable queries)

## Learning Path

| # | Topic | Folder |
|---|-------|--------|
| 01 | What is SQL & Databases | `01-what-is-sql/` |
| 02 | Data Types | `02-data-types/` |
| 03 | CREATE TABLE & Schema Design | `03-create-table/` |
| 04 | INSERT — Adding Data | `04-insert-data/` |
| 05 | SELECT — Basic Queries | `05-select-basics/` |
| 06 | WHERE — Filtering Data | `06-where-filtering/` |
| 07 | ORDER BY, LIMIT, OFFSET | `07-order-limit/` |
| 08 | DISTINCT & NULL Handling | `08-distinct-null/` |
| 09 | Aggregate Functions | `09-aggregate-functions/` |
| 10 | GROUP BY & HAVING | `10-group-by-having/` |
| 11 | Aliases (AS) | `11-aliases/` |
| 12 | INNER JOIN | `12-inner-join/` |
| 13 | LEFT, RIGHT & FULL OUTER JOIN | `13-outer-joins/` |
| 14 | SELF JOIN & CROSS JOIN | `14-self-cross-join/` |
| 15 | Subqueries | `15-subqueries/` |
| 16 | UNION, INTERSECT & EXCEPT | `16-union-intersect/` |
| 17 | UPDATE — Modifying Data | `17-update/` |
| 18 | DELETE & TRUNCATE | `18-delete/` |
| 19 | Constraints | `19-constraints/` |
| 20 | Indexes | `20-indexes/` |
| 21 | Transactions | `21-transactions/` |
| 22 | Views | `22-views/` |
| 23 | Stored Procedures | `23-stored-procedures/` |
| 24 | Functions (User-Defined) | `24-functions/` |
| 25 | Triggers | `25-triggers/` |
| 26 | CASE Expressions | `26-case-expressions/` |
| 27 | String Functions | `27-string-functions/` |
| 28 | Date & Time Functions | `28-date-functions/` |
| 29 | Window Functions | `29-window-functions/` |
| 30 | CTEs (WITH clause) | `30-ctes/` |
| 31 | Normalization | `31-normalization/` |
| 32 | Query Optimization & EXPLAIN | `32-query-optimization/` |

## How to Run
```sql
-- MySQL
mysql -u root -p
source example.sql;

-- PostgreSQL
psql -U postgres
\i example.sql

-- SQLite (no install needed)
sqlite3 learning.db < example.sql
```
