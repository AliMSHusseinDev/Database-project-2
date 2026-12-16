-- Task H | Views
-- Run as: USER1 (POS_USER1)
-- Purpose: Show one row per purchase.
SET LINESIZE 175
SET PAGESIZE 50
COLUMN customername FORMAT A16
COLUMN productname FORMAT A16
COLUMN category FORMAT A12
SELECT * FROM v_purchases_details ORDER BY purchaseid;

-- Task H | Views
-- Run as: USER1 (POS_USER1)
-- Purpose: Show one row per product category.
SELECT * FROM v_purchases_summary ORDER BY category;

-- PURCHASECOUNT counts sales. TOTALQUANTITY counts units.
-- TOTALAMOUNT adds the money spent in each category.
