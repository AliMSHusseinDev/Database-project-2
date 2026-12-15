-- Task E | Stored Procedure
-- File: 08_Test_Exact_Stock.sql
-- Run as: USER2
-- Purpose: Buy every remaining unit of product 1.
-- Expected: The new purchase has the expected amount and the stock falls by exactly the requested quantity.
-- Transaction: Use a clean session with positive stock. The final rollback restores the purchase, log and stock.

SET AUTOCOMMIT OFF
SET LINESIZE 180
SET PAGESIZE 80
COLUMN EXPECTED FORMAT A20
SET SERVEROUTPUT ON
DECLARE
  stock_before NUMBER;
  stock_after NUMBER;
  unit_price NUMBER;
  qty NUMBER;
  sale_id NUMBER;
  sale USER1.Purchases%ROWTYPE;
BEGIN
  SELECT StockQuantity, Price INTO stock_before, unit_price FROM USER1.Products WHERE ProductID=1;
  qty := stock_before;
  DBMS_OUTPUT.PUT_LINE('Product 1 | stock before '||stock_before||' | request '||qty||' | expected total '||qty*unit_price);
  USER1.register_purchase(1,1,qty);
  sale_id := USER1.purchase_seq.CURRVAL;
  SELECT * INTO sale FROM USER1.Purchases WHERE PurchaseID=sale_id;
  SELECT StockQuantity INTO stock_after FROM USER1.Products WHERE ProductID=1;
  DBMS_OUTPUT.PUT_LINE('Purchase '||sale.PurchaseID||' | customer '||sale.CustomerID||' | product '||sale.ProductID||
    ' | units '||sale.Quantity||' | total '||sale.Total||' | stock after '||stock_after);
  IF sale.Total<>qty*unit_price OR sale.Quantity<>qty OR sale.ProductID<>1 OR sale.CustomerID<>1
     OR stock_after<>stock_before-qty THEN
    RAISE_APPLICATION_ERROR(-20120,'Purchase or stock mismatch.');
  END IF;
END;
/
ROLLBACK;
