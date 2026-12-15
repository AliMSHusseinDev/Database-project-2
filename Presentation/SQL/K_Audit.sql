-- POS_USER2 | Follow just the new sale
SET SERVEROUTPUT ON
DECLARE
  sale_id NUMBER;
BEGIN
  SAVEPOINT demo_k;
  FOR t IN (SELECT trigger_type, triggering_event FROM all_triggers
            WHERE owner = 'USER1' AND trigger_name = 'PURCHASES_AUDIT') LOOP
    DBMS_OUTPUT.PUT_LINE(t.trigger_type || ' | ' || t.triggering_event);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Log ID | Sale ID | Action | Time');
  sale_id := user1.purchase_seq.NEXTVAL;

  INSERT INTO user1.purchases
    (purchaseid, productid, customerid, purchasedate, quantity, total)
  SELECT sale_id, productid, 1, SYSDATE, 2, 2 * price
  FROM user1.products WHERE productid = 2;

  UPDATE user1.purchases SET purchasedate = purchasedate + 1
  WHERE purchaseid = sale_id;

  FOR r IN (SELECT * FROM user1.purchases_log
            WHERE purchaseid = sale_id ORDER BY logid) LOOP
    DBMS_OUTPUT.PUT_LINE(r.logid || ' | ' || r.purchaseid || ' | ' ||
      r.actiontype || ' | ' || TO_CHAR(r.actiontime, 'YYYY-MM-DD HH24:MI:SS.FF3'));
  END LOOP;
  ROLLBACK TO demo_k;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO demo_k;
    RAISE;
END;
/
