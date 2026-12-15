-- Task K | Trigger
-- File: 04_Show_Insert_Log.sql
-- Run as: USER2
-- Purpose: Find the entry for the new sale.
-- Expected: One INSERT entry matches the saved purchase ID.
-- Transaction: Keep the same transaction open.

SET LINESIZE 180
SET PAGESIZE 80
VARIABLE demo_sale NUMBER
BEGIN
  :demo_sale := USER1.purchase_seq.CURRVAL;
END;
/
SELECT LogID, PurchaseID, ActionType, ActionTime FROM USER1.Purchases_LOG WHERE PurchaseID=:demo_sale ORDER BY LogID;
