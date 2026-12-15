-- POS_USER1 | Three functions, one row
COLUMN best_seller FORMAT A22
SELECT ROUND(get_avg_purchase_total('Dairy'), 2) AS dairy_average,
       get_customer_total_spending(1) AS customer_1_total,
       get_best_selling_product() AS best_seller
FROM dual;
