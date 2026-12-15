-- POS_USER1 | Include customers with no purchases
COLUMN name FORMAT A22
SELECT c.customerid, c.name, COUNT(s.purchaseid) AS purchases,
       NVL(SUM(s.total), 0) AS spending
FROM customers c
LEFT JOIN purchases s ON s.customerid = c.customerid
GROUP BY c.customerid, c.name
ORDER BY spending DESC, c.customerid;
