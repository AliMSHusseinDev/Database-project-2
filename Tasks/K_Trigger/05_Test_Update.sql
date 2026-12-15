-- Task K | Trigger
-- File: 05_Test_Update.sql
-- Run as: USER2
-- Purpose: Update the date of the test sale.
-- Expected: The trigger adds an UPDATE entry for the same purchase.
-- Transaction: Keep the same transaction open.

DECLARE
  demo_sale NUMBER;
BEGIN
  demo_sale := USER1.purchase_seq.CURRVAL;
  UPDATE USER1.Purchases SET PurchaseDate = SYSDATE
  WHERE PurchaseID = demo_sale;
END;
/
