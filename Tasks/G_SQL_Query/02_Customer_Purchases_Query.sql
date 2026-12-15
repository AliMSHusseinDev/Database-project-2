-- Task G | SQL Query
-- File: 02_Customer_Purchases_Query.sql
-- Run as: USER1
-- Purpose: Rank customers by spending, including customers with no sales.
-- Expected: The highest spender appears first. Customer ID breaks equal-spending ties.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
SELECT c.CustomerID, c.Name, COUNT(s.PurchaseID) AS purchase_count, NVL(SUM(s.Total),0) AS spending
FROM Customers c LEFT JOIN Purchases s ON c.CustomerID=s.CustomerID
GROUP BY c.CustomerID,c.Name ORDER BY spending DESC,c.CustomerID;
PROMPT Independent totals for comparison with the ranking
SELECT CustomerID, COUNT(*) AS purchases, SUM(Total) AS spending
FROM Purchases GROUP BY CustomerID ORDER BY CustomerID;
