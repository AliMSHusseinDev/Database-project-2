-- Task E | Stored Procedure
-- Run as: USER2, in a clean session with no pending changes.
-- Purpose: Verify a committed sale and its stock change.
-- Run ONLY after all other task tests and baseline checks.
-- This demonstration permanently adds one sale and reduces stock.
-- Use the launcher to rebuild the original sample data.
SET AUTOCOMMIT OFF
SET SERVEROUTPUT ON
DECLARE
  stock_before NUMBER;
  stock_after NUMBER;
  unit_price NUMBER;
  sale_id NUMBER;
  sale USER1.Purchases%ROWTYPE;
  log_count NUMBER;
BEGIN
  SELECT StockQuantity, Price INTO stock_before, unit_price
  FROM USER1.Products WHERE ProductID = 1;
  USER1.register_purchase(1, 1, 1);
  sale_id := USER1.purchase_seq.CURRVAL;
  SELECT * INTO sale FROM USER1.Purchases WHERE PurchaseID = sale_id;
  SELECT StockQuantity INTO stock_after FROM USER1.Products WHERE ProductID = 1;
  SELECT COUNT(*) INTO log_count FROM USER1.Purchases_LOG
  WHERE PurchaseID = sale_id AND ActionType = 'INSERT';
  IF sale.Total <> unit_price OR sale.Quantity <> 1 OR sale.ProductID <> 1
     OR sale.CustomerID <> 1 OR stock_after <> stock_before - 1 OR log_count <> 1 THEN
    RAISE_APPLICATION_ERROR(-20120, 'Purchase, stock or log mismatch.');
  END IF;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Committed purchase ' || sale_id || ', total ' || sale.Total);
  DBMS_OUTPUT.PUT_LINE('Stock: ' || stock_before || ' -> ' || stock_after);
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END;
/
