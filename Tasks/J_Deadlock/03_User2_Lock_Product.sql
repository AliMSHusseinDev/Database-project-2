-- Task J | Deadlock
-- File: 03_User2_Lock_Product.sql
-- Run as: USER2
-- Session: B
-- Purpose: Lock product 1.
-- Expected: A holds purchase 1 and B holds product 1.
-- Transaction: Keep this transaction open. Do not commit or roll back yet.

SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_J_B',NULL)
UPDATE USER1.Products SET StockQuantity=StockQuantity WHERE ProductID=1;
