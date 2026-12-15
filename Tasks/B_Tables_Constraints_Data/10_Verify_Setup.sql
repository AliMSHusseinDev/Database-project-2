-- Task B | Tables Constraints Data
-- File: 10_Verify_Setup.sql
-- Run as: USER1
-- Purpose: Check the expected objects, initial sample counts, totals and audit entries.
-- Expected: No compiler errors or invalid objects appear. The final check confirms the seed data.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN OBJECT_NAME FORMAT A28
COLUMN OBJECT_TYPE FORMAT A15
COLUMN NAME FORMAT A27
COLUMN TEXT FORMAT A60
SET SERVEROUTPUT ON
SELECT name, type, line, position, text FROM user_errors ORDER BY name, sequence;
SELECT object_type, object_name, status FROM user_objects ORDER BY object_type, object_name;
DECLARE
  valid_objects NUMBER;
  problems NUMBER;
  fk_indexes NUMBER;
  matches NUMBER;
  products_n NUMBER;
  customers_n NUMBER;
  sales_n NUMBER;
  logs_n NUMBER;
BEGIN
  SELECT COUNT(*) INTO valid_objects FROM user_objects WHERE status='VALID' AND object_name IN
    ('PRODUCTS','CUSTOMERS','PURCHASES','PURCHASES_LOG','PRODUCT_SEQ','CUSTOMER_SEQ','PURCHASE_SEQ','LOG_SEQ',
     'GET_AVG_PURCHASE_TOTAL','GET_CUSTOMER_TOTAL_SPENDING','GET_BEST_SELLING_PRODUCT','REGISTER_PURCHASE',
     'V_PURCHASES_DETAILS','V_PURCHASES_SUMMARY','PURCHASES_AUDIT','PURCHASES_TOTAL_CHECK')
    AND object_type IN ('TABLE','SEQUENCE','FUNCTION','PROCEDURE','VIEW','TRIGGER');
  SELECT COUNT(*) INTO fk_indexes FROM user_indexes
  WHERE index_name IN ('PURCHASES_PRODUCT_IDX','PURCHASES_CUSTOMER_IDX') AND status='VALID';
  SELECT COUNT(*) INTO problems FROM user_objects WHERE status<>'VALID';
  SELECT COUNT(*) INTO products_n FROM Products;
  SELECT COUNT(*) INTO customers_n FROM Customers;
  SELECT COUNT(*) INTO sales_n FROM Purchases;
  SELECT COUNT(*) INTO logs_n FROM Purchases_LOG;
  SELECT COUNT(*) INTO matches FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID
  WHERE s.Total=s.Quantity*p.Price AND
    (SELECT COUNT(*) FROM Purchases_LOG l WHERE l.PurchaseID=s.PurchaseID AND l.ActionType='INSERT')=1;
  IF valid_objects<>16 OR fk_indexes<>2 OR problems<>0 OR products_n<>5 OR customers_n<>5 OR sales_n<>6
    OR logs_n<>6 OR matches<>6 THEN
    RAISE_APPLICATION_ERROR(-20102,'Object, total, log or seed count mismatch.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('Verified 16 named objects and 2 FK indexes, 5 products, 5 customers, 6 sales and 6 insert logs.');
END;
/
