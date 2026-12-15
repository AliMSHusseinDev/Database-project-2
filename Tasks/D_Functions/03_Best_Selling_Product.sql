-- Task D | Functions
-- File: 03_Best_Selling_Product.sql
-- Run as: USER1
-- Purpose: Find the product with the most units sold.
-- Expected: The smallest product ID wins a tie. An empty sales table returns NULL.
-- Transaction: DDL commits. Run during initial setup.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
CREATE OR REPLACE FUNCTION get_best_selling_product RETURN VARCHAR2 IS
  winner Products.Name%TYPE;
BEGIN
  SELECT p.Name INTO winner
  FROM Products p JOIN Purchases s ON s.ProductID=p.ProductID
  GROUP BY p.ProductID, p.Name
  ORDER BY SUM(s.Quantity) DESC, p.ProductID
  FETCH FIRST 1 ROW ONLY;
  RETURN winner;
EXCEPTION WHEN NO_DATA_FOUND THEN
  RETURN NULL;
END;
/
SHOW ERRORS FUNCTION get_best_selling_product
