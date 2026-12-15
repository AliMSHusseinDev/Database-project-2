-- Task E | Stored Procedure
-- File: 09_Show_Results.sql
-- Run as: USER2
-- Purpose: Read stock and recent purchases after each test.
-- Expected: The rollback restores the original rows and stock. Sequence numbers can have gaps.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN CUSTOMERNAME FORMAT A18
COLUMN PRODUCTNAME FORMAT A18
COLUMN CATEGORY FORMAT A12
COLUMN PHONE FORMAT A18
SELECT ProductID, Name, StockQuantity FROM USER1.Products ORDER BY ProductID;
SELECT * FROM USER1.Purchases ORDER BY PurchaseID DESC;
