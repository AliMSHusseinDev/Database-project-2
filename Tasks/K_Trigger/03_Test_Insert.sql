-- Task K | Trigger
-- File: 03_Test_Insert.sql
-- Run as: USER2
-- Purpose: Create a sale for two units and remember its ID.
-- Expected: A new sale and its INSERT audit row are visible in this session.
-- Transaction: Use a clean USER2 worksheet with Auto Commit off. Keep it open through step 7.

SET AUTOCOMMIT OFF
SET LINESIZE 180
SET PAGESIZE 80
INSERT INTO USER1.Purchases (PurchaseID, ProductID, CustomerID, PurchaseDate, Quantity, Total)
SELECT USER1.purchase_seq.NEXTVAL, ProductID, 1, SYSDATE, 2, 2 * Price
FROM USER1.Products WHERE ProductID = 2;
SELECT USER1.purchase_seq.CURRVAL AS demo_sale FROM dual;
