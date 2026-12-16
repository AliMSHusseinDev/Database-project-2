-- Task E | Stored Procedure
-- Run as: USER2
-- Purpose: Test each rejection and check that it leaves no changes.
-- Expected: Nine rejected calls. The original stock, sales and logs remain.
SET AUTOCOMMIT OFF
SET SERVEROUTPUT ON
DECLARE
  stock_before NUMBER;
  sales_before NUMBER;
  logs_before NUMBER;

  PROCEDURE expect_error(product NUMBER, customer NUMBER, qty NUMBER, code NUMBER) IS
    stock_now NUMBER;
    sales_now NUMBER;
    logs_now NUMBER;
  BEGIN
    BEGIN
      USER1.register_purchase(product, customer, qty);
      RAISE_APPLICATION_ERROR(-20121,'Invalid call succeeded.');
    EXCEPTION WHEN OTHERS THEN
      IF SQLCODE <> code THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE(SQLERRM);
    END;
    SELECT StockQuantity INTO stock_now FROM USER1.Products WHERE ProductID=1;
    SELECT COUNT(*) INTO sales_now FROM USER1.Purchases;
    SELECT COUNT(*) INTO logs_now FROM USER1.Purchases_LOG;
    IF stock_now<>stock_before OR sales_now<>sales_before OR logs_now<>logs_before THEN
      RAISE_APPLICATION_ERROR(-20122,'Rejected call changed data.');
    END IF;
  END;
BEGIN
  SELECT StockQuantity INTO stock_before FROM USER1.Products WHERE ProductID=1;
  SELECT COUNT(*) INTO sales_before FROM USER1.Purchases;
  SELECT COUNT(*) INTO logs_before FROM USER1.Purchases_LOG;
  expect_error(1, 1, stock_before+1, -20001);
  expect_error(NULL, 1, 1, -20002);
  expect_error(-1, 1, 1, -20002);
  expect_error(1, NULL, 1, -20003);
  expect_error(1, -1, 1, -20003);
  expect_error(1, 1, NULL, -20004);
  expect_error(1, 1, 0, -20004);
  expect_error(1, 1, -1, -20004);
  expect_error(1, 1, 0.5, -20004);
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  RAISE;
END;
/
