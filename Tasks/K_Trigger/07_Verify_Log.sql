-- Task K | Trigger
-- File: 07_Verify_Log.sql
-- Run as: USER2
-- Purpose: Verify both log entries, then roll back and check again.
-- Expected: Two different log IDs have dates and the correct actions. After rollback both entries and the sale disappear.
-- Transaction: Roll back in the same USER2 session, then read both counts.

SET AUTOCOMMIT OFF
SET LINESIZE 180
SET PAGESIZE 80
SET SERVEROUTPUT ON
DECLARE
  sale_id NUMBER;
  inserted NUMBER;
  updated NUMBER;
  remaining NUMBER;
BEGIN
  sale_id := USER1.purchase_seq.CURRVAL;
  SELECT COUNT(CASE WHEN ActionType='INSERT' THEN 1 END),
         COUNT(CASE WHEN ActionType='UPDATE' THEN 1 END)
  INTO inserted, updated
  FROM USER1.Purchases_LOG WHERE PurchaseID=sale_id AND ActionTime IS NOT NULL;
  IF inserted<>1 OR updated<>1 THEN
    RAISE_APPLICATION_ERROR(-20130,'Unexpected audit rows.');
  END IF;
  ROLLBACK;
  SELECT COUNT(*) INTO remaining FROM USER1.Purchases_LOG WHERE PurchaseID=sale_id;
  IF remaining<>0 THEN RAISE_APPLICATION_ERROR(-20131,'Audit rollback failed.'); END IF;
  SELECT COUNT(*) INTO remaining FROM USER1.Purchases WHERE PurchaseID=sale_id;
  IF remaining<>0 THEN RAISE_APPLICATION_ERROR(-20132,'Sale rollback failed.'); END IF;
  DBMS_OUTPUT.PUT_LINE('Verified INSERT and UPDATE');
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  RAISE;
END;
/
