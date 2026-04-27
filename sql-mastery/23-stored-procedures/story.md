# Chapter 23: Stored Procedures — "Reusable Programs in the Database"

## The Story

You want to place an order: insert into orders, insert items, update inventory, all in one atomic operation. You could write this in your application code. But a stored procedure lets you put the LOGIC INSIDE the database — one call, everything happens.

A stored procedure is a named block of SQL that can accept parameters, contain logic (IF/ELSE, loops), and be called repeatedly.

---

## Basic Stored Procedure

```sql
DELIMITER $$  -- change delimiter so ; inside procedure doesn't end it

CREATE PROCEDURE GetAllEmployees()
BEGIN
    SELECT * FROM employees ORDER BY name;
END $$

DELIMITER ;

-- Call it:
CALL GetAllEmployees();
```

---

## Procedure with Parameters

```sql
DELIMITER $$
CREATE PROCEDURE GetEmployeesByDept(IN dept_id INT)
BEGIN
    SELECT name, salary FROM employees WHERE department_id = dept_id ORDER BY salary DESC;
END $$
DELIMITER ;

CALL GetEmployeesByDept(1);  -- Engineering employees
CALL GetEmployeesByDept(4);  -- Sales employees
```

---

## IN, OUT, INOUT Parameters

```sql
DELIMITER $$
CREATE PROCEDURE GetDeptStats(
    IN  dept_id    INT,
    OUT emp_count  INT,
    OUT avg_sal    DECIMAL(10,2)
)
BEGIN
    SELECT COUNT(*), ROUND(AVG(salary), 2)
    INTO emp_count, avg_sal
    FROM employees
    WHERE department_id = dept_id;
END $$
DELIMITER ;

CALL GetDeptStats(1, @count, @avg);
SELECT @count AS employees, @avg AS avg_salary;
```

---

## IF/ELSE Logic

```sql
DELIMITER $$
CREATE PROCEDURE GivRaise(IN emp_id INT, IN pct DECIMAL(5,2))
BEGIN
    IF pct <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Raise must be positive';
    ELSEIF pct > 50 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Raise cannot exceed 50%';
    ELSE
        UPDATE employees SET salary = salary * (1 + pct/100) WHERE id = emp_id;
        SELECT name, salary AS new_salary FROM employees WHERE id = emp_id;
    END IF;
END $$
DELIMITER ;
```

---

## Key Takeaway

Stored procedures encapsulate business logic in the database. Benefits: reusability, security (users call the procedure, not run raw SQL), reduced network traffic. Use them for complex multi-step operations.
