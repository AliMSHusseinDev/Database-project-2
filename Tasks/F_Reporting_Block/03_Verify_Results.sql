-- Task F | Reporting Block
-- File: 03_Verify_Results.sql
-- Run as: USER1
-- Purpose: Check the report labels at the four size boundaries.
-- Expected: Quantities 1, 2, 9 and 10 show single, regular, regular and bulk.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
SELECT PurchaseID, Quantity,
  CASE WHEN Quantity=1 THEN 'SINGLE ITEM' WHEN Quantity BETWEEN 2 AND 9 THEN 'REGULAR'
       ELSE 'BULK PURCHASE' END AS expected_label
FROM Purchases WHERE Quantity IN (1,2,9,10) ORDER BY PurchaseID;
