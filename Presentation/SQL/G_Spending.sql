-- Task G | Customer Spending
-- Run as: USER1 (POS_USER1)
-- Purpose: Rank all customers by spending.
COLUMN name FORMAT A18
SELECT c.customerid, c.name, COUNT(s.purchaseid) AS purchases,
       NVL(SUM(s.total), 0) AS spending
FROM customers c
LEFT JOIN purchases s ON c.customerid = s.customerid
GROUP BY c.customerid, c.name
ORDER BY spending DESC, c.customerid;

-- LEFT JOIN keeps customers with no sales. COUNT ignores missing purchase IDs.
-- NVL replaces a missing sum with zero. DESC puts the largest total first.
