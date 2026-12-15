-- Task I | Blocking
-- File: 08_Verify_Data.sql
-- Run as: USER1
-- Session: A
-- Purpose: Compare the final rows with the preparation step.
-- Expected: The same purchase and product values are visible. Rolled-back updates leave no new log rows.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN CUSTOMERNAME FORMAT A18
COLUMN PRODUCTNAME FORMAT A18
COLUMN CATEGORY FORMAT A12
COLUMN PHONE FORMAT A18
SET AUTOCOMMIT OFF
SELECT * FROM Purchases WHERE PurchaseID=1;
SELECT * FROM Products WHERE ProductID=1;
SELECT * FROM Purchases_LOG WHERE PurchaseID=1 ORDER BY LogID;
