-- Task F | Reporting Block
-- File: 01_Show_Source_Data.sql
-- Run as: USER1
-- Purpose: Read the records behind the size report.
-- Expected: Use these rows to check the next results.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN CATEGORY FORMAT A12
COLUMN CUSTOMERNAME FORMAT A18
COLUMN PRODUCTNAME FORMAT A18
SELECT s.PurchaseID, s.ProductID, s.CustomerID, c.Name AS CustomerName,
       p.Name AS ProductName, p.Category, s.PurchaseDate, s.Quantity, s.Total
FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID
JOIN Customers c ON c.CustomerID=s.CustomerID ORDER BY s.PurchaseID;
