-- ============================================================
-- CHAPTER 24: USER-DEFINED FUNCTIONS
-- ============================================================

-- 1. Simple calculation function
DROP FUNCTION IF EXISTS CalculateTax;
DELIMITER $$
CREATE FUNCTION CalculateTax(p_salary DECIMAL(10,2)) RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN CASE
        WHEN p_salary <= 250000  THEN 0
        WHEN p_salary <= 500000  THEN (p_salary - 250000) * 0.05
        WHEN p_salary <= 1000000 THEN 12500 + (p_salary - 500000) * 0.20
        ELSE 112500 + (p_salary - 1000000) * 0.30
    END;
END $$
DELIMITER ;

SELECT name, salary, CalculateTax(salary * 12) AS annual_tax FROM employees;

-- 2. Salary band classifier
DROP FUNCTION IF EXISTS SalaryBand;
DELIMITER $$
CREATE FUNCTION SalaryBand(p_salary DECIMAL(10,2)) RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    RETURN CASE
        WHEN p_salary >= 100000 THEN 'Executive'
        WHEN p_salary >= 80000  THEN 'Senior'
        WHEN p_salary >= 60000  THEN 'Mid-Level'
        ELSE 'Junior'
    END;
END $$
DELIMITER ;

SELECT name, salary, SalaryBand(salary) AS band FROM employees ORDER BY salary DESC;

-- 3. Age category function
DROP FUNCTION IF EXISTS AgeCategory;
DELIMITER $$
CREATE FUNCTION AgeCategory(p_age INT) RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    RETURN CASE
        WHEN p_age < 18 THEN 'Minor'
        WHEN p_age < 30 THEN 'Young Adult'
        WHEN p_age < 50 THEN 'Adult'
        ELSE 'Senior'
    END;
END $$
DELIMITER ;

SELECT name, age, AgeCategory(age) AS age_group FROM customers ORDER BY age;

-- 4. String formatting function
DROP FUNCTION IF EXISTS FormatPhone;
DELIMITER $$
CREATE FUNCTION FormatPhone(p_phone VARCHAR(20)) RETURNS VARCHAR(25)
DETERMINISTIC
BEGIN
    -- Removes non-digits and formats as +91-XXXXX-XXXXX
    DECLARE clean VARCHAR(20);
    SET clean = REGEXP_REPLACE(p_phone, '[^0-9]', '');
    IF LENGTH(clean) = 10 THEN
        RETURN CONCAT('+91-', SUBSTRING(clean,1,5), '-', SUBSTRING(clean,6,5));
    ELSE
        RETURN p_phone;
    END IF;
END $$
DELIMITER ;

SELECT FormatPhone('9876543210') AS formatted;
SELECT FormatPhone('+919876543210') AS formatted;

-- 5. Days until next birthday
DROP FUNCTION IF EXISTS DaysUntilBirthday;
DELIMITER $$
CREATE FUNCTION DaysUntilBirthday(p_birth_date DATE) RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE next_bday DATE;
    SET next_bday = DATE(CONCAT(YEAR(CURDATE()), '-', MONTH(p_birth_date), '-', DAY(p_birth_date)));
    IF next_bday < CURDATE() THEN
        SET next_bday = DATE_ADD(next_bday, INTERVAL 1 YEAR);
    END IF;
    RETURN DATEDIFF(next_bday, CURDATE());
END $$
DELIMITER ;

SELECT name, DaysUntilBirthday(joined_at) AS days_until_anniversary FROM customers;

-- 6. Use functions in WHERE and ORDER BY
SELECT name, salary FROM employees
WHERE SalaryBand(salary) IN ('Senior', 'Executive')
ORDER BY salary DESC;

-- 7. List all functions
SELECT ROUTINE_NAME, DATA_TYPE AS returns
FROM information_schema.ROUTINES
WHERE ROUTINE_TYPE = 'FUNCTION' AND ROUTINE_SCHEMA = DATABASE();
