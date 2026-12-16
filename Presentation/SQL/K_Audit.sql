-- Task K | Trigger and Log Table
-- Run as: USER2 (POS_USER2)
-- Purpose: Check when the audit trigger runs.
SET LINESIZE 175
SET PAGESIZE 50
COLUMN trigger_name FORMAT A18
COLUMN triggering_event FORMAT A18
COLUMN actiontype FORMAT A10
COLUMN actiontime FORMAT A32
SET AUTOCOMMIT OFF
SELECT trigger_name, trigger_type, triggering_event
FROM all_triggers
WHERE owner = 'USER1' AND trigger_name = 'PURCHASES_AUDIT';

-- Task K | Trigger and Log Table
-- Run as: USER2 (POS_USER2)
-- Purpose: Insert one purchase and update its date.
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
  DBMS_OUTPUT.PUT_LINE('Test purchase ID = ' || sale_id);
END;
/

-- Task K | Trigger and Log Table
-- Run as: USER2 (POS_USER2)
-- Purpose: Show the log, then undo both changes.
SELECT logid, purchaseid, actiontype, actiontime
FROM user1.purchases_log
ORDER BY logid DESC;
ROLLBACK;

-- Find the printed purchase ID twice. INSERT and UPDATE have different log IDs.
-- ROLLBACK removes the test purchase and both log rows. Sequence IDs can skip.
