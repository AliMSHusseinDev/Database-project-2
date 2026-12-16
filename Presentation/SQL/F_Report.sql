-- Task F | Report Block
-- Run as: USER1 (POS_USER1)
-- Purpose: Print each sale and label its quantity.
SET SERVEROUTPUT ON
DECLARE
  size_name VARCHAR2(20);
BEGIN
  FOR sale IN (
    SELECT c.name AS customer, p.name AS product, p.category,
           s.purchasedate, s.quantity, s.total
    FROM purchases s
    JOIN customers c ON c.customerid = s.customerid
    JOIN products p ON p.productid = s.productid
    ORDER BY s.purchaseid
  ) LOOP
    IF sale.quantity >= 10 THEN
      size_name := 'BULK PURCHASE';
    ELSIF sale.quantity >= 2 THEN
      size_name := 'REGULAR';
    ELSE
      size_name := 'SINGLE ITEM';
    END IF;
    DBMS_OUTPUT.PUT_LINE(sale.customer || ' | ' || sale.product || ' | ' ||
      sale.category || ' | ' || TO_CHAR(sale.purchasedate, 'YYYY-MM-DD HH24:MI') ||
      ' | ' || sale.quantity || ' | ' || sale.total || ' | ' || size_name);
  END LOOP;
END;
/

-- One loop per purchase. The first true condition wins.
-- 1 = single item, 2 to 9 = regular, 10 or more = bulk.
