-- Task D | Functions
-- File: 06_Test_Edge_Cases.sql
-- Run as: USER1
-- Purpose: Try missing sales, an empty purchase table and a controlled tie.
-- Expected: Both empty aggregates are zero. With equal unit sales, product 1 wins over product 2.
-- Transaction: Use a clean session in the teaching PDB. The deletes, inserts and logs are temporary. Keep Auto Commit off.

SET AUTOCOMMIT OFF
SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN EXPECTED FORMAT A20
COLUMN ACTUAL FORMAT A20
COLUMN EXPECT_NULL FORMAT A20
DELETE FROM Purchases;
SELECT get_avg_purchase_total('Unused') AS expect_zero, get_customer_total_spending(5) AS expect_zero_spend,
       get_best_selling_product() AS expect_null FROM dual;
BEGIN
  IF get_best_selling_product() IS NOT NULL THEN
    RAISE_APPLICATION_ERROR(-20112,'An empty store has no winner.');
  END IF;
END;
/
INSERT INTO Purchases SELECT purchase_seq.NEXTVAL, ProductID, 1, SYSDATE, 4, 4*Price
FROM Products WHERE ProductID IN (1,2);
SELECT ProductID, SUM(Quantity) AS units FROM Purchases GROUP BY ProductID ORDER BY ProductID;
SELECT p.Name AS expected, get_best_selling_product() AS actual FROM Products p WHERE ProductID=1;
BEGIN
  IF NVL(get_best_selling_product(),'missing') <> 'Whole milk' THEN
    RAISE_APPLICATION_ERROR(-20113,'The smaller ID must win the tie.');
  END IF;
END;
/
ROLLBACK;
