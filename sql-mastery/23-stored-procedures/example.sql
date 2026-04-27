-- ============================================================
-- CHAPTER 23: STORED PROCEDURES
-- ============================================================

-- 1. Simple procedure
DROP PROCEDURE IF EXISTS GetAllEmployees;
DELIMITER $$
CREATE PROCEDURE GetAllEmployees()
BEGIN
    SELECT id, name, salary, department_id FROM employees ORDER BY name;
END $$
DELIMITER ;

CALL GetAllEmployees();

-- 2. Procedure with IN parameter
DROP PROCEDURE IF EXISTS GetEmployeesByDept;
DELIMITER $$
CREATE PROCEDURE GetEmployeesByDept(IN p_dept_id INT)
BEGIN
    SELECT e.name, e.salary, d.name AS department
    FROM employees e
    JOIN departments d ON e.department_id = d.id
    WHERE e.department_id = p_dept_id
    ORDER BY e.salary DESC;
END $$
DELIMITER ;

CALL GetEmployeesByDept(1);
CALL GetEmployeesByDept(4);

-- 3. Procedure with OUT parameters
DROP PROCEDURE IF EXISTS GetDeptStats;
DELIMITER $$
CREATE PROCEDURE GetDeptStats(
    IN  p_dept_id  INT,
    OUT p_count    INT,
    OUT p_avg_sal  DECIMAL(10,2),
    OUT p_max_sal  DECIMAL(10,2)
)
BEGIN
    SELECT COUNT(*), ROUND(AVG(salary),2), MAX(salary)
    INTO p_count, p_avg_sal, p_max_sal
    FROM employees
    WHERE department_id = p_dept_id;
END $$
DELIMITER ;

CALL GetDeptStats(1, @cnt, @avg, @max);
SELECT @cnt AS headcount, @avg AS avg_salary, @max AS max_salary;

-- 4. Procedure with IF/ELSE
DROP PROCEDURE IF EXISTS GiveRaise;
DELIMITER $$
CREATE PROCEDURE GiveRaise(IN p_emp_id INT, IN p_pct DECIMAL(5,2))
BEGIN
    DECLARE v_old_salary DECIMAL(10,2);
    DECLARE v_name VARCHAR(100);

    SELECT name, salary INTO v_name, v_old_salary
    FROM employees WHERE id = p_emp_id;

    IF p_emp_id IS NULL OR v_name IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Employee not found';
    ELSEIF p_pct <= 0 OR p_pct > 50 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Raise % must be between 0 and 50';
    ELSE
        UPDATE employees SET salary = ROUND(salary * (1 + p_pct/100), 2) WHERE id = p_emp_id;
        SELECT
            v_name            AS employee,
            v_old_salary      AS old_salary,
            ROUND(v_old_salary * (1 + p_pct/100), 2) AS new_salary,
            CONCAT(p_pct, '%')AS raise_applied;
    END IF;
END $$
DELIMITER ;

CALL GiveRaise(3, 10.0);
CALL GiveRaise(1, 5.5);

-- 5. Procedure with LOOP
DROP PROCEDURE IF EXISTS CreateTestData;
DELIMITER $$
CREATE PROCEDURE CreateTestData(IN p_count INT)
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE base_id INT;

    SELECT COALESCE(MAX(id), 100) + 1 INTO base_id FROM customers;

    WHILE i <= p_count DO
        INSERT INTO customers (id, name, email, city, age, joined_at)
        VALUES (
            base_id + i,
            CONCAT('TestUser', i),
            CONCAT('test', i, '@test.com'),
            CASE (i % 3) WHEN 0 THEN 'Chennai' WHEN 1 THEN 'Mumbai' ELSE 'Delhi' END,
            20 + (i % 30),
            CURDATE()
        );
        SET i = i + 1;
    END WHILE;

    SELECT CONCAT('Created ', p_count, ' test customers') AS result;
END $$
DELIMITER ;

CALL CreateTestData(5);
SELECT * FROM customers ORDER BY id DESC LIMIT 6;

-- 6. Procedure for order placement
DROP PROCEDURE IF EXISTS PlaceOrder;
DELIMITER $$
CREATE PROCEDURE PlaceOrder(
    IN p_customer_id INT,
    IN p_product_id  INT,
    IN p_quantity    INT
)
BEGIN
    DECLARE v_price   DECIMAL(10,2);
    DECLARE v_stock   INT;
    DECLARE v_total   DECIMAL(10,2);
    DECLARE v_order_id INT;

    -- Get product info
    SELECT price, stock INTO v_price, v_stock FROM products WHERE id = p_product_id;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock';
    ELSE
        SET v_total = v_price * p_quantity;

        START TRANSACTION;
            -- Create order
            INSERT INTO orders (id, customer_id, order_date, status, total)
            VALUES (
                (SELECT COALESCE(MAX(id),0)+1 FROM orders o2),
                p_customer_id,
                CURDATE(),
                'pending',
                v_total
            );
            SET v_order_id = LAST_INSERT_ID();

            -- Create order item
            INSERT INTO order_items (id, order_id, product_id, quantity, unit_price)
            VALUES (
                (SELECT COALESCE(MAX(id),0)+1 FROM order_items oi2),
                v_order_id, p_product_id, p_quantity, v_price
            );

            -- Reduce stock
            UPDATE products SET stock = stock - p_quantity WHERE id = p_product_id;
        COMMIT;

        SELECT v_order_id AS order_id, v_total AS order_total, 'Order placed!' AS status;
    END IF;
END $$
DELIMITER ;

CALL PlaceOrder(1, 8, 2);  -- Magesh orders 2 Headphones

-- 7. List all procedures
SELECT ROUTINE_NAME FROM information_schema.ROUTINES
WHERE ROUTINE_TYPE = 'PROCEDURE' AND ROUTINE_SCHEMA = DATABASE();
