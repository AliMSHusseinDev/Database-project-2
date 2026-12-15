-- Task D | Functions
-- File: 05_Test_Functions.sql
-- Run as: USER1
-- Purpose: Compare each function to a calculation from the source rows.
-- Expected: The returned value matches the average, customer sum or first ranked product.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN CATEGORY FORMAT A12
COLUMN ACTUAL_WINNER FORMAT A20
SELECT get_avg_purchase_total('Dairy') AS actual_average FROM dual;
SELECT AVG(s.Total) AS expected_average FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID
WHERE p.Category='Dairy';
SELECT get_customer_total_spending(1) AS actual_spending FROM dual;
SELECT SUM(Total) AS expected_spending FROM Purchases WHERE CustomerID=1;
SELECT get_best_selling_product() AS actual_winner FROM dual;
SELECT p.ProductID, p.Name, SUM(s.Quantity) AS units FROM Products p
JOIN Purchases s ON s.ProductID=p.ProductID GROUP BY p.ProductID, p.Name
ORDER BY units DESC, p.ProductID;
