-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show keys and checks on the four project tables.
SET LINESIZE 175
SET PAGESIZE 50
COLUMN table_name FORMAT A15
COLUMN constraint_type FORMAT A15
COLUMN constraint_name FORMAT A26
COLUMN r_constraint_name FORMAT A18
COLUMN search_condition_vc FORMAT A62
COLUMN sequence_name FORMAT A19
COLUMN name FORMAT A16
COLUMN category FORMAT A10
COLUMN phone FORMAT A14
SELECT table_name, constraint_type, constraint_name,
       r_constraint_name, search_condition_vc, status
FROM user_constraints
WHERE generated = 'USER NAME'
ORDER BY table_name, constraint_type;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show the four ID sequences.
SELECT sequence_name FROM user_sequences;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show reference products and stock.
SELECT * FROM products ORDER BY productid;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show reference customers.
SELECT * FROM customers ORDER BY customerid;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Count the purchases in the project.
SELECT COUNT(*) AS sales FROM purchases;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Count the audit rows.
SELECT COUNT(*) AS log_rows FROM purchases_log;

-- P = primary key, R = foreign key, C = check, U = unique.
-- R_CONSTRAINT_NAME is the referenced key. SEARCH_CONDITION_VC is the check.
-- ENABLED means Oracle enforces the rule. Each sequence generates IDs.
