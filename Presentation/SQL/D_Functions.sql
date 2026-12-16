-- Task D | Functions
-- Run as: USER1 (POS_USER1)
-- Purpose: Test all three functions in one row.
COLUMN best_seller FORMAT A18
SELECT ROUND(get_avg_purchase_total('Dairy'), 2) AS dairy_average,
       get_customer_total_spending(1) AS customer_total,
       get_best_selling_product() AS best_seller
FROM dual;

-- DUAL gives one row. ROUND displays the average to two decimal places.
-- The best seller is ranked by units sold.
