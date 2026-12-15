-- Task D | Functions
-- File: 04_Show_Source_Data.sql
-- Run as: USER1
-- Purpose: Read the purchases used by all three functions.
-- Expected: The rows show the category, customer, quantity and amount for each sale.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN CATEGORY FORMAT A12
SELECT s.PurchaseID, s.CustomerID, p.ProductID, p.Name, p.Category, s.Quantity, s.Total
FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID ORDER BY s.PurchaseID;
