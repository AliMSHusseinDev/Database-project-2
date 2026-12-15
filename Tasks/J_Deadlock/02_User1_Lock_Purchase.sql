-- Task J | Deadlock
-- File: 02_User1_Lock_Purchase.sql
-- Run as: USER1
-- Session: A
-- Purpose: Lock purchase 1 using a same-value update.
-- Expected: One row is updated. Its audit row remains uncommitted.
-- Transaction: Keep this transaction open. Do not commit or roll back yet.

SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_J_A',NULL)
UPDATE USER1.Purchases SET PurchaseDate=PurchaseDate WHERE PurchaseID=1;
