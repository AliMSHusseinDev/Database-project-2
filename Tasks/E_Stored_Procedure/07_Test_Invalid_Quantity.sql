-- Task E | Stored Procedure
-- File: 07_Test_Invalid_Quantity.sql
-- Run as: USER2
-- Purpose: Demonstrate invalid quantity.
-- Expected: Each request raises Oracle error -20004. Sale and log counts and product stock stay the same.
-- Transaction: Use a clean session. Finish with rollback.

SET AUTOCOMMIT OFF
SET SERVEROUTPUT ON
DECLARE
  stock_before NUMBER;
  stock_after NUMBER;
  sales_before NUMBER;
  sales_after NUMBER;
  logs_before NUMBER;
  logs_after NUMBER;
BEGIN
  SELECT StockQuantity INTO stock_before FROM USER1.Products WHERE ProductID = 1;
  SELECT COUNT(*) INTO sales_before FROM USER1.Purchases;
  SELECT COUNT(*) INTO logs_before FROM USER1.Purchases_LOG;
  BEGIN
    USER1.register_purchase(1, 1, NULL);
    RAISE_APPLICATION_ERROR(-20121, 'Invalid call succeeded.');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -20004 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;
  BEGIN
    USER1.register_purchase(1, 1, 0);
    RAISE_APPLICATION_ERROR(-20121, 'Invalid call succeeded.');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -20004 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;
  BEGIN
    USER1.register_purchase(1, 1, -1);
    RAISE_APPLICATION_ERROR(-20121, 'Invalid call succeeded.');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -20004 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;
  BEGIN
    USER1.register_purchase(1, 1, 0.5);
    RAISE_APPLICATION_ERROR(-20121, 'Invalid call succeeded.');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -20004 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;
  SELECT StockQuantity INTO stock_after FROM USER1.Products WHERE ProductID = 1;
  SELECT COUNT(*) INTO sales_after FROM USER1.Purchases;
  SELECT COUNT(*) INTO logs_after FROM USER1.Purchases_LOG;
  IF stock_before <> stock_after OR sales_before <> sales_after
     OR logs_before <> logs_after THEN
    RAISE_APPLICATION_ERROR(-20122, 'A rejected call changed data.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('Stock, sales and logs are unchanged.');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  RAISE;
END;
/
