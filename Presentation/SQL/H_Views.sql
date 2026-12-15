-- POS_USER1 | One result for each view
SET LINESIZE 180
COLUMN customername FORMAT A18
COLUMN productname FORMAT A18
COLUMN category FORMAT A12

SELECT * FROM v_purchases_details ORDER BY purchaseid;
SELECT * FROM v_purchases_summary ORDER BY category;
