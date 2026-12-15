-- Task K | Trigger
-- File: 01_Create_Trigger.sql
-- Run as: USER1
-- Purpose: Log each purchase insert or update in the same transaction.
-- Expected: Each changed row produces one log with its purchase ID, action and timestamp.
-- Transaction: DDL commits. Run during initial setup.

CREATE OR REPLACE TRIGGER purchases_audit
AFTER INSERT OR UPDATE ON Purchases
FOR EACH ROW
DECLARE
  action_name Purchases_LOG.ActionType%TYPE;
BEGIN
  IF INSERTING THEN
    action_name := 'INSERT';
  ELSIF UPDATING THEN
    action_name := 'UPDATE';
  END IF;
  INSERT INTO Purchases_LOG (LogID, PurchaseID, ActionType)
  VALUES (log_seq.NEXTVAL, :NEW.PurchaseID, action_name);
END;
/
SHOW ERRORS TRIGGER purchases_audit
