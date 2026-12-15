-- Task B | Tables Constraints Data
-- File: 06_Show_Table_Structures.sql
-- Run as: USER1
-- Purpose: Read the schema and ID generators.
-- Expected: Four tables and four sequences belong to USER1.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN TABLE_NAME FORMAT A20
COLUMN SEQUENCE_NAME FORMAT A18
SELECT table_name FROM user_tables ORDER BY table_name;
DESCRIBE Products
DESCRIBE Customers
DESCRIBE Purchases
DESCRIBE Purchases_LOG
SELECT sequence_name, increment_by FROM user_sequences ORDER BY sequence_name;
