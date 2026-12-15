-- Task B | Test the purchase total rule
-- Run as: USER1
-- Purpose: Reject wrong positive totals and preserve historical sale prices.
-- Expected: Two ORA-20005 errors and the historical price test passes.
-- Transaction: Use a clean session. All test changes are rolled back.
SET AUTOCOMMIT OFF
SET SERVEROUTPUT ON
BEGIN
  BEGIN
    INSERT INTO Purchases VALUES (purchase_seq.NEXTVAL, 1, 1, SYSDATE, 2, 99);
    RAISE_APPLICATION_ERROR(-20110, 'Incorrect insert was accepted.');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -20005 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;
  BEGIN
    UPDATE Purchases SET Total = Total + 1 WHERE PurchaseID = 1;
    RAISE_APPLICATION_ERROR(-20110, 'Incorrect update was accepted.');
  EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -20005 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;
  UPDATE Products SET Price = 3 WHERE ProductID = 1;
  UPDATE Purchases SET Quantity = 2, Total = 5 WHERE PurchaseID = 1;
  DBMS_OUTPUT.PUT_LINE('Historical price: 2 x 2.50 = 5.00 accepted.');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  RAISE;
END;
/
SELECT * FROM Purchases WHERE PurchaseID = 1;
SELECT * FROM Products WHERE ProductID = 1;
