# Chapter 25: Triggers — "Automatic Actions on Data Changes"

## The Story

A trigger is a database robot that activates automatically when something happens (INSERT, UPDATE, DELETE). You don't call it — it fires by itself whenever the event occurs.

Use cases:
- Audit logging (who changed what, when)
- Auto-updating computed columns
- Enforcing complex business rules
- Cascading updates not covered by FK constraints

---

## Trigger Syntax

```sql
CREATE TRIGGER trigger_name
{BEFORE | AFTER} {INSERT | UPDATE | DELETE}
ON table_name
FOR EACH ROW
BEGIN
    -- trigger body
    -- NEW.column = new value being inserted/updated
    -- OLD.column = old value before update/delete
END;
```

---

## BEFORE vs AFTER

- **BEFORE** — runs before the change, can modify NEW values or prevent the operation
- **AFTER** — runs after the change, used for logging, cascading to other tables

---

## NEW and OLD

```sql
-- INSERT: only NEW available (old doesn't exist)
-- UPDATE: both NEW and OLD available
-- DELETE: only OLD available (new doesn't exist)

CREATE TRIGGER before_salary_update
BEFORE UPDATE ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Salary cannot be negative';
    END IF;
    -- Can also modify: SET NEW.salary = ROUND(NEW.salary, 2);
END;
```

---

## Audit Log Trigger

```sql
CREATE TABLE salary_audit (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    emp_id     INT,
    old_salary DECIMAL(10,2),
    new_salary DECIMAL(10,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER after_salary_change
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary != OLD.salary THEN
        INSERT INTO salary_audit (emp_id, old_salary, new_salary)
        VALUES (OLD.id, OLD.salary, NEW.salary);
    END IF;
END;
```

---

## Key Takeaway

Triggers automate database reactions to events. They're powerful but can be hard to debug (hidden logic). Use them for audit logs, computed columns, and complex integrity rules. Document triggers carefully — invisible business logic in triggers surprises developers.
