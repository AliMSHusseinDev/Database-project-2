-- Task K | Trigger and Log Table
-- Run as: USER2 (POS_USER2)
-- Purpose: Check when the audit trigger runs.
SET LINESIZE 175
SET PAGESIZE 50
COLUMN trigger_name FORMAT A18
COLUMN table_name FORMAT A12
COLUMN triggering_event FORMAT A18
SET AUTOCOMMIT OFF
SELECT trigger_name, table_name, trigger_type, triggering_event, status
FROM all_triggers
WHERE owner = 'USER1' AND trigger_name = 'PURCHASES_AUDIT';

-- Task K | Trigger and Log Table
-- Run as: USER2 (POS_USER2)
-- Purpose: Insert one purchase, update it, then print only its two log rows.
SET SERVEROUTPUT ON
DECLARE
  sale_id NUMBER;
  price_each NUMBER;
BEGIN
  sale_id := user1.purchase_seq.NEXTVAL;
  SELECT price INTO price_each FROM user1.products WHERE productid = 2;
  INSERT INTO user1.purchases
    (purchaseid, productid, customerid, purchasedate, quantity, total)
  VALUES (sale_id, 2, 1, SYSDATE, 2, 2 * price_each);
  UPDATE user1.purchases SET purchasedate = purchasedate + 1
  WHERE purchaseid = sale_id;
  DBMS_OUTPUT.PUT_LINE('LOGID | PURCHASEID | ACTIONTYPE | ACTIONTIME');
  FOR rec IN (SELECT * FROM user1.purchases_log
              WHERE purchaseid = sale_id ORDER BY logid) LOOP
    DBMS_OUTPUT.PUT_LINE(rec.logid || ' | ' || rec.purchaseid || ' | ' ||
                         rec.actiontype || ' | ' || rec.actiontime);
  END LOOP;
END;
/
ROLLBACK;

-- Both rows have the same purchase ID. INSERT and UPDATE have different log IDs.
-- ROLLBACK removes the test purchase and both log rows. Sequence IDs can skip.
