-- Task H | Views
-- File: 02_Create_Summary_View.sql
-- Run as: USER1
-- Purpose: Create the summary view.
-- Expected: The view shows counts, units and amounts for each category with sales.
-- Transaction: DDL commits. Run during initial setup.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN CATEGORY FORMAT A12
CREATE OR REPLACE VIEW V_Purchases_SUMMARY AS
SELECT p.Category, COUNT(*) AS PurchaseCount, SUM(s.Quantity) AS TotalQuantity, SUM(s.Total) AS TotalAmount
FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID GROUP BY p.Category;
