-- POS_USER1 | One line per purchase
SET SERVEROUTPUT ON
DECLARE
  label_text VARCHAR2(16);
BEGIN
  FOR r IN (
    SELECT c.name AS customer, p.name AS product, p.category,
           s.purchasedate, s.quantity, s.total
    FROM purchases s
    JOIN customers c ON c.customerid = s.customerid
    JOIN products p ON p.productid = s.productid
    ORDER BY s.purchaseid
  ) LOOP
    IF r.quantity >= 10 THEN
      label_text := 'BULK PURCHASE';
    ELSIF r.quantity >= 2 THEN
      label_text := 'REGULAR';
    ELSE
      label_text := 'SINGLE ITEM';
    END IF;

    DBMS_OUTPUT.PUT_LINE(r.customer || ' | ' || r.product || ' | ' ||
      r.category || ' | ' || TO_CHAR(r.purchasedate, 'YYYY-MM-DD HH24:MI') ||
      ' | ' || r.quantity || ' | ' || r.total || ' | ' || label_text);
  END LOOP;
END;
/
