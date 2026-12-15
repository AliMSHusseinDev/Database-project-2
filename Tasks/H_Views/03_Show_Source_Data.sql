-- Task H | Views
-- File: 03_Show_Source_Data.sql
-- Run as: USER1
-- Purpose: Read the records behind the two views.
-- Expected: Use these rows to check the next results.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN CUSTOMERNAME FORMAT A18
COLUMN PRODUCTNAME FORMAT A18
COLUMN CATEGORY FORMAT A12
COLUMN PHONE FORMAT A18
SELECT * FROM Products ORDER BY ProductID;
SELECT * FROM Customers ORDER BY CustomerID;
SELECT * FROM Purchases ORDER BY PurchaseID;
