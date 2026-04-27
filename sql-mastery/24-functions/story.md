# Chapter 24: User-Defined Functions — "Reusable Expressions"

## The Story

Functions are like procedures, but they RETURN a single value. You can use them inside SELECT, WHERE, ORDER BY — anywhere an expression is valid. They're perfect for business calculations you repeat everywhere.

---

## Syntax

```sql
DELIMITER $$
CREATE FUNCTION function_name(param type) RETURNS return_type
DETERMINISTIC
BEGIN
    -- calculations
    RETURN value;
END $$
DELIMITER ;

-- Use in SELECT:
SELECT name, CalculateTax(salary) AS tax FROM employees;
```

`DETERMINISTIC` means same input always gives same output (required for many operations).

---

## Function vs Procedure

| Feature | Function | Procedure |
|---------|----------|-----------|
| Returns value | ✅ Yes (single value) | ❌ No (uses OUT params) |
| Use in SELECT | ✅ Yes | ❌ No |
| Can have DML | ❌ Usually not | ✅ Yes |
| Called with | `SELECT fn()` | `CALL proc()` |

---

## Examples

```sql
-- Tax calculator
CREATE FUNCTION CalculateTax(salary DECIMAL(10,2)) RETURNS DECIMAL(10,2)
DETERMINISTIC
RETURN salary * 0.30;

-- Salary band classifier
CREATE FUNCTION SalaryBand(salary DECIMAL(10,2)) RETURNS VARCHAR(20)
DETERMINISTIC
RETURN CASE
    WHEN salary >= 100000 THEN 'Executive'
    WHEN salary >= 75000  THEN 'Senior'
    WHEN salary >= 50000  THEN 'Mid-Level'
    ELSE 'Junior'
END;
```

---

## Key Takeaway

Functions return a single value and can be used anywhere in SQL expressions. Perfect for business rules you apply consistently (tax calculations, categorization, formatting). Use procedures for multi-step operations; functions for computed values.
