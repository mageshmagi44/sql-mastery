-- ============================================================
-- CHAPTER 19: CONSTRAINTS
-- ============================================================

-- 1. All constraint types in one table
CREATE TABLE accounts (
    -- PRIMARY KEY: unique, not null, only one per table
    id           INT AUTO_INCREMENT PRIMARY KEY,

    -- UNIQUE: no two rows can have same value
    username     VARCHAR(50)  UNIQUE NOT NULL,
    email        VARCHAR(150) UNIQUE NOT NULL,

    -- NOT NULL: must provide a value
    full_name    VARCHAR(100) NOT NULL,

    -- DEFAULT: auto-fills if not provided
    balance      DECIMAL(12,2) DEFAULT 0.00,
    is_active    BOOLEAN       DEFAULT TRUE,
    created_at   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,

    -- CHECK: value must satisfy condition (MySQL 8.0+)
    age          INT CHECK (age >= 13 AND age <= 120),
    account_type VARCHAR(20) CHECK (account_type IN ('savings','checking','fixed'))
);

-- 2. Table with FOREIGN KEY and different ON DELETE behaviors
CREATE TABLE parent_table (id INT PRIMARY KEY, name VARCHAR(50));

CREATE TABLE child_cascade (
    id        INT PRIMARY KEY,
    parent_id INT,
    data      VARCHAR(50),
    FOREIGN KEY (parent_id) REFERENCES parent_table(id) ON DELETE CASCADE
    -- when parent row deleted → child rows deleted automatically
);

CREATE TABLE child_restrict (
    id        INT PRIMARY KEY,
    parent_id INT,
    data      VARCHAR(50),
    FOREIGN KEY (parent_id) REFERENCES parent_table(id) ON DELETE RESTRICT
    -- when parent row deleted → ERROR if child rows exist
);

CREATE TABLE child_setnull (
    id        INT PRIMARY KEY,
    parent_id INT,
    data      VARCHAR(50),
    FOREIGN KEY (parent_id) REFERENCES parent_table(id) ON DELETE SET NULL
    -- when parent row deleted → parent_id becomes NULL in child
);

-- 3. Test CASCADE behavior
INSERT INTO parent_table VALUES (1,'Parent A'), (2,'Parent B');
INSERT INTO child_cascade VALUES (1,1,'C1'),(2,1,'C2'),(3,2,'C3');

SELECT 'Before delete:' AS msg;
SELECT * FROM child_cascade;

DELETE FROM parent_table WHERE id = 1;  -- cascades to children

SELECT 'After delete parent 1:' AS msg;
SELECT * FROM child_cascade;  -- rows with parent_id=1 are gone!

-- 4. Test RESTRICT behavior
INSERT INTO parent_table VALUES (1,'Parent A Restored');
INSERT INTO child_restrict VALUES (1,1,'R1');

-- This would FAIL because child exists:
-- DELETE FROM parent_table WHERE id = 1;  -- ERROR: Cannot delete parent row

-- 5. Composite UNIQUE constraint
CREATE TABLE memberships (
    user_id  INT,
    group_id INT,
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, group_id),  -- composite PK = unique pair
    FOREIGN KEY (user_id)  REFERENCES accounts(id) ON DELETE CASCADE,
    UNIQUE KEY uk_active (user_id, group_id)
);

-- 6. Add constraints to existing table
ALTER TABLE accounts ADD CONSTRAINT chk_balance CHECK (balance >= -1000);

-- 7. Show constraints (MySQL)
SELECT
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE,
    TABLE_NAME
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_NAME, CONSTRAINT_TYPE;

-- 8. Violating constraints (these will error — demonstrating enforcement)
-- INSERT INTO accounts (username, email, full_name) VALUES ('test', 'test@t.com', 'Test');
-- INSERT INTO accounts (username, email, full_name, age) VALUES ('x', 'x@x.com', 'X', -5);  -- CHECK fails
-- INSERT INTO accounts (username, email, full_name) VALUES ('test', 'test@t.com', 'Another'); -- UNIQUE fails

-- Cleanup
DROP TABLE IF EXISTS memberships, child_cascade, child_restrict, child_setnull, parent_table, accounts;
