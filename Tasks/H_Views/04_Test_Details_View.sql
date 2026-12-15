-- Task H | Views
-- File: 04_Test_Details_View.sql
-- Run as: USER1
-- Purpose: Compare the details view to its source rows.
-- Expected: The view and source query return the same values in the same order.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN CATEGORY FORMAT A12
COLUMN CUSTOMERNAME FORMAT A18
COLUMN PRODUCTNAME FORMAT A18
COLUMN EXPECTED FORMAT A20
COLUMN PHONE FORMAT A18
SELECT * FROM V_Purchases_DETAILS ORDER BY PurchaseID;
PROMPT Expected rows from the base tables
SELECT s.PurchaseID, s.ProductID, s.CustomerID, c.Name AS CustomerName,
       p.Name AS ProductName, p.Category, s.PurchaseDate, s.Quantity, s.Total
FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID
JOIN Customers c ON c.CustomerID=s.CustomerID ORDER BY s.PurchaseID;
