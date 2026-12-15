-- Select ONE numbered step inside the comment, then F5. Finish I first.
-- Use the same two sessions throughout. Do not run the whole file.
/*
-- 1 | POS_USER1 | Hold the transaction row
SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_J_A', NULL)
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;

-- 2 | POS_USER2 | Hold the reference row
SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_J_B', NULL)
UPDATE user1.products SET stockquantity = stockquantity WHERE productid = 1;

-- 3 | POS_USER1 | Request the product and leave it waiting
UPDATE user1.products SET stockquantity = stockquantity WHERE productid = 1;

-- 4 | POS_USER2 | Request the purchase. Show ORA-00060 in either session
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;

-- 5 | ORA-00060 | Run first in the session showing the error
ROLLBACK;

-- 6 | OTHER SESSION | Wait for its update to finish, then undo it
ROLLBACK;

-- 7 | POS_MANAGER | Both rows should say FINISHED
COLUMN username FORMAT A12
SELECT username, sid, serial#,
       CASE WHEN taddr IS NULL THEN 'FINISHED' ELSE 'OPEN' END AS state
FROM v$session WHERE module IN ('POS_J_A', 'POS_J_B');
*/
