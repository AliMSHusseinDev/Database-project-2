-- Task K | Trigger
-- File: 07_Verify_Log.sql
-- Run as: USER2
-- Purpose: Verify both log entries, then roll back and check again.
-- Expected: Two different log IDs have dates and the correct actions. After rollback both entries and the sale disappear.
-- Transaction: Roll back in the same USER2 session, then read both counts.

SET AUTOCOMMIT OFF
SET LINESIZE 180
SET PAGESIZE 80
VARIABLE demo_sale NUMBER
BEGIN
  :demo_sale := USER1.purchase_seq.CURRVAL;
END;
/
SET SERVEROUTPUT ON
DECLARE
  ok NUMBER;
BEGIN
  SELECT COUNT(*) INTO ok FROM (
    SELECT PurchaseID FROM USER1.Purchases_LOG WHERE PurchaseID=:demo_sale
    GROUP BY PurchaseID HAVING COUNT(*)=2 AND COUNT(DISTINCT LogID)=2
      AND COUNT(DISTINCT ActionType)=2 AND COUNT(ActionTime)=2
      AND MIN(CASE WHEN ActionType='INSERT' THEN LogID END)<MAX(CASE WHEN ActionType='UPDATE' THEN LogID END)
  );
  IF ok<>1 THEN RAISE_APPLICATION_ERROR(-20130,'Unexpected audit rows.'); END IF;
  DBMS_OUTPUT.PUT_LINE('Verified INSERT and UPDATE');
END;
/
ROLLBACK;
SELECT (SELECT COUNT(*) FROM USER1.Purchases WHERE PurchaseID=:demo_sale) AS remaining_sales,
       (SELECT COUNT(*) FROM USER1.Purchases_LOG WHERE PurchaseID=:demo_sale) AS remaining_logs FROM dual;
