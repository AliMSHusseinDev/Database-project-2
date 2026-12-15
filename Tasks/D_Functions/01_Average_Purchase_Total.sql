-- Task D | Functions
-- File: 01_Average_Purchase_Total.sql
-- Run as: USER1
-- Purpose: Average the purchase totals in one category.
-- Expected: A numeric result, or zero when there are no matches.
-- Transaction: DDL commits. Run during initial setup.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN CATEGORY FORMAT A12
CREATE OR REPLACE FUNCTION get_avg_purchase_total(p_category VARCHAR2)
RETURN NUMBER IS
  answer NUMBER;
BEGIN
  SELECT NVL(AVG(s.Total),0) INTO answer
  FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID
  WHERE p.Category=p_category;
  RETURN answer;
END;
/
SHOW ERRORS FUNCTION get_avg_purchase_total
