-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: List the tables owned by USER1.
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
COLUMN actiontype FORMAT A10
COLUMN actiontime FORMAT A32
SELECT table_name FROM user_tables;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show the primary keys, foreign keys and checks.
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
-- Purpose: Show the six purchases entered by USER2.
SELECT * FROM purchases ORDER BY purchaseid;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show the log table and its four columns.
SELECT * FROM purchases_log ORDER BY logid;

-- P = primary key, R = foreign key, C = check, U = unique.
-- R_CONSTRAINT_NAME is the referenced key. SEARCH_CONDITION_VC is the check.
-- ENABLED means Oracle enforces the rule. Each sequence generates IDs.
