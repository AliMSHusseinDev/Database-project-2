-- Task B | Tables Constraints Data
-- File: 09_Test_Constraints.sql
-- Run as: USER1
-- Purpose: Try invalid key, phone, amount and quantity values.
-- Expected: Each labelled change raises the expected Oracle error. All original rows survive.
-- Transaction: Use a clean worksheet. Roll back the tests.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN PHONE FORMAT A18
SET SERVEROUTPUT ON
SAVEPOINT pos_constraints;
BEGIN
  BEGIN
    INSERT INTO Products VALUES (1,'Test','Test',1,1);
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for duplicate product ID');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -1 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('duplicate product ID -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Customers SET Phone=(SELECT Phone FROM Customers WHERE CustomerID=1) WHERE CustomerID=2;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for duplicate phone');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -1 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('duplicate phone -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Customers SET Name=NULL WHERE CustomerID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for null name');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -1407 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('null name -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Purchases SET ProductID=-1 WHERE PurchaseID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for unknown product');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2291 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('unknown product -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Purchases SET CustomerID=-1 WHERE PurchaseID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for unknown customer');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2291 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('unknown customer -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Purchases SET Quantity=0 WHERE PurchaseID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for Quantity = 0');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2290 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('Quantity = 0 -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Purchases SET Quantity=-1 WHERE PurchaseID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for Quantity = -1');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2290 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('Quantity = -1 -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Purchases SET Quantity=1.5 WHERE PurchaseID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for Quantity = 1.5');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2290 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('Quantity = 1.5 -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Products SET StockQuantity=-1 WHERE ProductID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for StockQuantity = -1');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2290 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('StockQuantity = -1 -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Products SET StockQuantity=0.5 WHERE ProductID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for StockQuantity = 0.5');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2290 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('StockQuantity = 0.5 -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Products SET Price=0 WHERE ProductID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for Price = 0');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2290 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('Price = 0 -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Purchases SET Total=0 WHERE PurchaseID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for Total = 0');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2290 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('Total = 0 -> ' || SQLERRM);
  END;
  BEGIN
    UPDATE Purchases_LOG SET ActionType='DELETE' WHERE LogID=1;
    RAISE_APPLICATION_ERROR(-20110,'Missing rejection for ActionType = ''DELETE''');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2290 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('ActionType = ''DELETE'' -> ' || SQLERRM);
  END;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK TO pos_constraints;
  RAISE;
END;
/
ROLLBACK;
