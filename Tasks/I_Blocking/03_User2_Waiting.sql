-- Task I | Blocking
-- File: 03_User2_Waiting.sql
-- Run as: USER2
-- Session: B
-- Purpose: Request the purchase row held by Session A.
-- Expected: The update waits until A releases the row.
-- Transaction: Keep this transaction open. Do not commit or roll back yet.

SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_I_B',NULL)
UPDATE USER1.Purchases SET PurchaseDate=PurchaseDate WHERE PurchaseID=1;
