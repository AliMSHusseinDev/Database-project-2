-- Task B | Tables Constraints Data
-- File: 05_Insert_Purchases.sql
-- Run as: USER2
-- Purpose: Record six direct purchases at the current prices.
-- Expected: Six purchases fire six INSERT log entries. Stock stays at its starting level.
-- Transaction: Commit the initial sample rows once.

SET LINESIZE 180
SET PAGESIZE 80
INSERT INTO USER1.Purchases (PurchaseID, ProductID, CustomerID, PurchaseDate, Quantity, Total)
SELECT USER1.purchase_seq.NEXTVAL, ProductID, 1, SYSDATE, 1, 1 * Price
FROM USER1.Products WHERE ProductID = 1;
INSERT INTO USER1.Purchases (PurchaseID, ProductID, CustomerID, PurchaseDate, Quantity, Total)
SELECT USER1.purchase_seq.NEXTVAL, ProductID, 1, SYSDATE, 2, 2 * Price
FROM USER1.Products WHERE ProductID = 2;
INSERT INTO USER1.Purchases (PurchaseID, ProductID, CustomerID, PurchaseDate, Quantity, Total)
SELECT USER1.purchase_seq.NEXTVAL, ProductID, 2, SYSDATE, 9, 9 * Price
FROM USER1.Products WHERE ProductID = 3;
INSERT INTO USER1.Purchases (PurchaseID, ProductID, CustomerID, PurchaseDate, Quantity, Total)
SELECT USER1.purchase_seq.NEXTVAL, ProductID, 3, SYSDATE, 10, 10 * Price
FROM USER1.Products WHERE ProductID = 4;
INSERT INTO USER1.Purchases (PurchaseID, ProductID, CustomerID, PurchaseDate, Quantity, Total)
SELECT USER1.purchase_seq.NEXTVAL, ProductID, 4, SYSDATE, 3, 3 * Price
FROM USER1.Products WHERE ProductID = 1;
INSERT INTO USER1.Purchases (PurchaseID, ProductID, CustomerID, PurchaseDate, Quantity, Total)
SELECT USER1.purchase_seq.NEXTVAL, ProductID, 2, SYSDATE, 2, 2 * Price
FROM USER1.Products WHERE ProductID = 5;
COMMIT;
