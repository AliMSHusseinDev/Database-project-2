-- Task B | Tables Constraints Data
-- File: 08_Show_Constraints.sql
-- Run as: USER1
-- Purpose: Inspect the rules on each table and column.
-- Expected: Enabled primary, foreign, unique and check constraints are listed.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN TABLE_NAME FORMAT A20
COLUMN COLUMN_NAME FORMAT A20
COLUMN CONSTRAINT_NAME FORMAT A28
SELECT c.table_name, c.constraint_name, c.constraint_type, col.column_name, c.status
FROM user_constraints c JOIN user_cons_columns col ON col.constraint_name=c.constraint_name
ORDER BY c.table_name, c.constraint_name, col.position;
