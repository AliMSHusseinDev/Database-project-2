-- Task B | Tables Constraints Data
-- File: 07_Show_Data.sql
-- Run as: USER1
-- Purpose: Check the initial counts, amounts and log.
-- Expected: At setup the six totals match their source prices. Historical totals stay fixed later.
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
SELECT * FROM Purchases_LOG ORDER BY LogID;
SELECT (SELECT COUNT(*) FROM Products) AS products, (SELECT COUNT(*) FROM Customers) AS customers,
       (SELECT COUNT(*) FROM Purchases) AS purchases, (SELECT COUNT(*) FROM Purchases_LOG) AS logs FROM dual;
PROMPT Compare immediately after seeding, before prices change.
SELECT s.PurchaseID, s.Total, s.Quantity*p.Price AS expected_at_setup
FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID ORDER BY s.PurchaseID;
