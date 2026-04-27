-- ============================================================
-- CHAPTER 25: TRIGGERS
-- ============================================================

-- Setup audit table
CREATE TABLE salary_audit (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    emp_id     INT,
    emp_name   VARCHAR(100),
    old_salary DECIMAL(10,2),
    new_salary DECIMAL(10,2),
    change_pct DECIMAL(5,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE customer_audit (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    action     VARCHAR(10),
    cust_id    INT,
    cust_name  VARCHAR(100),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 1. AFTER UPDATE trigger — salary audit log
DROP TRIGGER IF EXISTS trg_salary_audit;
DELIMITER $$
CREATE TRIGGER trg_salary_audit
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary != OLD.salary THEN
        INSERT INTO salary_audit (emp_id, emp_name, old_salary, new_salary, change_pct)
        VALUES (
            OLD.id,
            OLD.name,
            OLD.salary,
            NEW.salary,
            ROUND((NEW.salary - OLD.salary) / OLD.salary * 100, 2)
        );
    END IF;
END $$
DELIMITER ;

-- Test it
UPDATE employees SET salary = salary * 1.10 WHERE id = 1;
UPDATE employees SET salary = salary * 1.05 WHERE id = 2;
SELECT * FROM salary_audit;

-- 2. BEFORE UPDATE trigger — enforce rules
DROP TRIGGER IF EXISTS trg_validate_salary;
DELIMITER $$
CREATE TRIGGER trg_validate_salary
BEFORE UPDATE ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary cannot be negative!';
    END IF;
    IF NEW.salary > OLD.salary * 2 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary increase cannot exceed 100% in one update';
    END IF;
    -- Automatically round salary to 2 decimal places
    SET NEW.salary = ROUND(NEW.salary, 2);
END $$
DELIMITER ;

-- Test enforcement:
-- UPDATE employees SET salary = -5000 WHERE id = 1;  -- should fail
UPDATE employees SET salary = 98765.4321 WHERE id = 3;
SELECT salary FROM employees WHERE id = 3;  -- should be rounded to 98765.43

-- 3. AFTER INSERT trigger — customer audit
DROP TRIGGER IF EXISTS trg_customer_insert;
DELIMITER $$
CREATE TRIGGER trg_customer_insert
AFTER INSERT ON customers
FOR EACH ROW
BEGIN
    INSERT INTO customer_audit (action, cust_id, cust_name)
    VALUES ('INSERT', NEW.id, NEW.name);
END $$
DELIMITER ;

-- 4. AFTER DELETE trigger
DROP TRIGGER IF EXISTS trg_customer_delete;
DELIMITER $$
CREATE TRIGGER trg_customer_delete
AFTER DELETE ON customers
FOR EACH ROW
BEGIN
    INSERT INTO customer_audit (action, cust_id, cust_name)
    VALUES ('DELETE', OLD.id, OLD.name);
END $$
DELIMITER ;

-- Test insert + delete audit
INSERT INTO customers (id, name, email, city, age, joined_at)
VALUES (20, 'AuditTest', 'audit@test.com', 'Chennai', 25, CURDATE());

DELETE FROM customers WHERE id = 20;

SELECT * FROM customer_audit;

-- 5. BEFORE INSERT trigger — auto-set values
DROP TRIGGER IF EXISTS trg_order_defaults;
DELIMITER $$
CREATE TRIGGER trg_order_defaults
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    -- Ensure order_date is set
    IF NEW.order_date IS NULL THEN
        SET NEW.order_date = CURDATE();
    END IF;
    -- Ensure status has a default
    IF NEW.status IS NULL OR NEW.status = '' THEN
        SET NEW.status = 'pending';
    END IF;
END $$
DELIMITER ;

-- 6. Show all triggers
SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE, ACTION_TIMING
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = DATABASE();

-- Cleanup
DROP TABLE IF EXISTS salary_audit, customer_audit;
DROP TRIGGER IF EXISTS trg_salary_audit, trg_validate_salary, trg_customer_insert, trg_customer_delete, trg_order_defaults;
