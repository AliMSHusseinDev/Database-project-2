-- POS_USER1 | F5 in SQL Developer. Read only.
SET SERVEROUTPUT ON
SET LINESIZE 180
SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
SELECT * FROM Products ORDER BY ProductID;
SELECT * FROM Customers ORDER BY CustomerID;
SELECT * FROM V_Purchases_DETAILS ORDER BY PurchaseID;
SELECT * FROM V_Purchases_SUMMARY ORDER BY Category;
SELECT get_best_selling_product() AS best_seller FROM dual;
SELECT * FROM Purchases_LOG ORDER BY LogID;
