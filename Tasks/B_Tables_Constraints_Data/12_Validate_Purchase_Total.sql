-- Task B | Purchase total validation
-- Run as: USER1
-- Purpose: Reject a positive but incorrect sale total, even for direct DML.
-- Expected: -20005 for a mismatched amount; old prices remain valid after a price change.
-- Transaction: DDL commits. Run during setup before inserting purchases.
CREATE OR REPLACE TRIGGER purchases_total_check
BEFORE INSERT OR UPDATE OF ProductID, Quantity, Total ON Purchases
FOR EACH ROW
DECLARE
  unit_price Products.Price%TYPE;
BEGIN
  -- Let the table constraints handle nulls, invalid quantities and nonpositive totals.
  IF :NEW.Quantity > 0 AND :NEW.Quantity = TRUNC(:NEW.Quantity)
     AND :NEW.Total > 0 AND :NEW.ProductID IS NOT NULL THEN
    IF INSERTING OR :NEW.ProductID <> :OLD.ProductID THEN
      SELECT Price INTO unit_price
      FROM Products WHERE ProductID = :NEW.ProductID
      FOR UPDATE;
    ELSE
      -- Keep the historical unit price when correcting a sale for the same product.
      unit_price := :OLD.Total / :OLD.Quantity;
    END IF;
    IF :NEW.Total <> :NEW.Quantity * unit_price THEN
      RAISE_APPLICATION_ERROR(-20005, 'Total must equal quantity times unit price.');
    END IF;
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    NULL; -- The foreign key rejects an unknown product.
END;
/
SHOW ERRORS TRIGGER purchases_total_check
