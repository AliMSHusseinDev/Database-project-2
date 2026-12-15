-- Task H | Views
-- File: 05_Test_Summary_View.sql
-- Run as: USER1
-- Purpose: Compare the summary view to its source rows.
-- Expected: The view and source query return the same values in the same order.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN CATEGORY FORMAT A12
COLUMN EXPECTED FORMAT A20
COLUMN NAME FORMAT A27
COLUMN CUSTOMERNAME FORMAT A18
COLUMN PRODUCTNAME FORMAT A18
COLUMN PHONE FORMAT A18
SELECT * FROM V_Purchases_SUMMARY ORDER BY Category;
PROMPT Expected rows from the base tables
SELECT p.Category, COUNT(*) AS PurchaseCount, SUM(s.Quantity) AS TotalQuantity, SUM(s.Total) AS TotalAmount
FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID GROUP BY p.Category ORDER BY p.Category;
