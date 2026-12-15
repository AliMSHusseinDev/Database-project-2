-- Task E | Stored Procedure
-- File: 02_Show_Current_Data.sql
-- Run as: USER2
-- Purpose: Read customer IDs, product prices and available units.
-- Expected: The selected product and customer can be used in a new purchase.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
SELECT ProductID, Name, Price, StockQuantity FROM USER1.Products ORDER BY ProductID;
SELECT CustomerID, Name FROM USER1.Customers ORDER BY CustomerID;
