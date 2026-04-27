-- ============================================================
-- CHAPTER 21: TRANSACTIONS
-- ============================================================

-- Setup
CREATE TABLE bank_accounts (
    id      INT PRIMARY KEY,
    name    VARCHAR(50),
    balance DECIMAL(12,2) CHECK (balance >= 0)
);
INSERT INTO bank_accounts VALUES (1,'Magesh',50000),(2,'Ravi',20000),(3,'Priya',35000);

-- 1. Successful transaction — transfer ₹10,000 from Magesh to Ravi
SELECT * FROM bank_accounts;  -- before

START TRANSACTION;
    UPDATE bank_accounts SET balance = balance - 10000 WHERE id = 1;
    UPDATE bank_accounts SET balance = balance + 10000 WHERE id = 2;
COMMIT;

SELECT * FROM bank_accounts;  -- after: Magesh 40000, Ravi 30000

-- 2. Failed transaction — simulate rollback
START TRANSACTION;
    UPDATE bank_accounts SET balance = balance - 5000 WHERE id = 1;
    -- Something went wrong! (e.g., network error, validation failure)
    ROLLBACK;

SELECT * FROM bank_accounts;  -- unchanged — rollback worked!

-- 3. SAVEPOINT — partial rollback
START TRANSACTION;
    UPDATE bank_accounts SET balance = balance - 2000 WHERE id = 1;
    SAVEPOINT after_debit;

    UPDATE bank_accounts SET balance = balance + 2000 WHERE id = 99; -- id=99 doesn't exist!
    -- This update affects 0 rows but doesn't error in MySQL
    -- Detect: check ROW_COUNT() = 0, then rollback

    ROLLBACK TO after_debit;  -- undo the failed credit, keep the debit
    -- Now decide: re-try with correct id, or rollback all

ROLLBACK;  -- rollback everything for this demo

SELECT * FROM bank_accounts;  -- unchanged

-- 4. Transaction with error handling logic
START TRANSACTION;
    UPDATE bank_accounts SET balance = balance - 15000 WHERE id = 1;
    UPDATE bank_accounts SET balance = balance + 15000 WHERE id = 3;
    -- Check if balance went negative (our CHECK constraint prevents it)
    -- If CHECK constraint fires, it will automatically rollback this statement
COMMIT;
SELECT * FROM bank_accounts;

-- 5. Overdraft attempt — CHECK constraint triggers automatic rollback
START TRANSACTION;
    UPDATE bank_accounts SET balance = balance - 999999 WHERE id = 1; -- CHECK violation!
    -- In MySQL, this statement errors, you must ROLLBACK or it stays uncommitted
ROLLBACK;
SELECT * FROM bank_accounts;  -- unchanged

-- 6. Auto-commit demo
SET autocommit = 0;
UPDATE bank_accounts SET balance = balance + 1000 WHERE id = 1;
-- Not committed yet! Another session would not see this change.
COMMIT;  -- now visible to all
SET autocommit = 1;

-- 7. Transaction for order placement (realistic example)
CREATE TABLE demo_orders (id INT PRIMARY KEY AUTO_INCREMENT, customer_id INT, total DECIMAL(10,2));
CREATE TABLE demo_inventory (product_id INT PRIMARY KEY, name VARCHAR(50), stock INT CHECK(stock >= 0));
INSERT INTO demo_inventory VALUES (1,'Laptop',5),(2,'Mouse',20);

START TRANSACTION;
    -- Place order
    INSERT INTO demo_orders (customer_id, total) VALUES (1, 51200.00);

    -- Reduce inventory
    UPDATE demo_inventory SET stock = stock - 1 WHERE product_id = 1;
    UPDATE demo_inventory SET stock = stock - 2 WHERE product_id = 2;

    -- Check no inventory went negative (done by CHECK constraint automatically)
COMMIT;

SELECT * FROM demo_orders;
SELECT * FROM demo_inventory;

-- Cleanup
DROP TABLE IF EXISTS bank_accounts, demo_orders, demo_inventory;
