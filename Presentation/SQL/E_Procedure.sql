-- POS_USER2 | One sale and four expected errors
SET SERVEROUTPUT ON
DECLARE
  stock NUMBER;
  PROCEDURE try_sale(product_id NUMBER, customer_id NUMBER, qty NUMBER) IS
  BEGIN
    user1.register_purchase(product_id, customer_id, qty);
    DBMS_OUTPUT.PUT_LINE('Sale accepted');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE NOT BETWEEN -20004 AND -20001 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;
BEGIN
  SAVEPOINT demo_e;
  SELECT stockquantity INTO stock FROM user1.products WHERE productid = 1;
  DBMS_OUTPUT.PUT_LINE('Stock before = ' || stock);
  try_sale(1, 1, 1);
  SELECT stockquantity INTO stock FROM user1.products WHERE productid = 1;
  DBMS_OUTPUT.PUT_LINE('Stock after = ' || stock);
  try_sale(1, 1, stock + 1);  -- Insufficient stock
  try_sale(-1, 1, 1);         -- Unknown product
  try_sale(1, -1, 1);         -- Unknown customer
  try_sale(1, 1, 0);          -- Invalid quantity
  ROLLBACK TO demo_e;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO demo_e;
    RAISE;
END;
/
