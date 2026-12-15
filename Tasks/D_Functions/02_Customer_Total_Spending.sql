-- Task D | Functions
-- File: 02_Customer_Total_Spending.sql
-- Run as: USER1
-- Purpose: Add all purchase totals for one customer.
-- Expected: A numeric result, or zero when there are no matches.
-- Transaction: DDL commits. Run during initial setup.

SET LINESIZE 180
SET PAGESIZE 80
CREATE OR REPLACE FUNCTION get_customer_total_spending(p_customer_id NUMBER)
RETURN NUMBER IS
  answer NUMBER;
BEGIN
  SELECT NVL(SUM(Total),0) INTO answer FROM Purchases WHERE CustomerID=p_customer_id;
  RETURN answer;
END;
/
SHOW ERRORS FUNCTION get_customer_total_spending
