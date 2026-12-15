-- POS_USER1 | P = primary key, R = foreign key, C = check, U = unique
SET LINESIZE 150
SET PAGESIZE 50
COLUMN source_name FORMAT A16
COLUMN kind FORMAT A10
COLUMN item FORMAT A28
COLUMN details FORMAT A60

SELECT table_name AS source_name, constraint_type AS kind,
       constraint_name AS item, NVL(search_condition_vc, r_constraint_name) AS details
FROM user_constraints
WHERE generated = 'USER NAME'
UNION ALL
SELECT 'SEQUENCES', 'ID', sequence_name, NULL FROM user_sequences
UNION ALL
SELECT 'PRODUCTS', 'DATA', name, category FROM products
UNION ALL
SELECT 'CUSTOMERS', 'DATA', name, phone FROM customers
ORDER BY 1, 2, 3;
