-- Task E | Stored Procedure
-- File: 01_Create_Procedure.sql
-- Run as: USER1
-- Purpose: Register one purchase and subtract its quantity from stock.
-- Expected: A valid request stores one purchase at the locked price. The caller decides when to commit.
-- Transaction: DDL commits. Run during initial setup.

SET LINESIZE 180
SET PAGESIZE 80
CREATE OR REPLACE PROCEDURE register_purchase(p_product_id NUMBER, p_customer_id NUMBER, p_quantity NUMBER) IS
  unit_price Products.Price%TYPE;
  available  Products.StockQuantity%TYPE;
  customers_found NUMBER;
BEGIN
  SAVEPOINT pos_register_start;
  IF p_quantity IS NULL OR p_quantity <= 0 OR p_quantity <> TRUNC(p_quantity) THEN
    RAISE_APPLICATION_ERROR(-20004,'Quantity must be a positive whole number.');
  END IF;
  BEGIN
    SELECT Price, StockQuantity INTO unit_price, available
    FROM Products
    WHERE ProductID = p_product_id
    FOR UPDATE;
  EXCEPTION WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20002,'Unknown product.');
  END;
  SELECT COUNT(*) INTO customers_found
  FROM Customers
  WHERE CustomerID = p_customer_id;
  IF customers_found=0 THEN
    RAISE_APPLICATION_ERROR(-20003,'Unknown customer.');
  END IF;
  IF available < p_quantity THEN
    RAISE_APPLICATION_ERROR(-20001,'Insufficient stock.');
  END IF;
  INSERT INTO Purchases (PurchaseID, ProductID, CustomerID, PurchaseDate, Quantity, Total)
  VALUES (purchase_seq.NEXTVAL, p_product_id, p_customer_id, SYSDATE, p_quantity, p_quantity*unit_price);
  UPDATE Products SET StockQuantity=StockQuantity-p_quantity WHERE ProductID=p_product_id;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK TO pos_register_start;
  RAISE;
END;
/
SHOW ERRORS PROCEDURE register_purchase
