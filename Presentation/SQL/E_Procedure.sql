-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Show the actual error messages in the stored procedure.
SET LINESIZE 145
COLUMN text FORMAT A90
SELECT line, text
FROM all_source
WHERE owner = 'USER1' AND name = 'REGISTER_PURCHASE'
  AND text LIKE '%RAISE_APPLICATION_ERROR%'
ORDER BY line;

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Read the stock before the sale.
SET AUTOCOMMIT OFF
SELECT stockquantity FROM user1.products WHERE productid = 1;

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Sell one unit to customer 1.
EXEC user1.register_purchase(1, 1, 1)

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Show the new sale first. Check its quantity and total.
SELECT * FROM user1.purchases ORDER BY purchaseid DESC;

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Check the new stock, then undo the test sale.
SELECT stockquantity FROM user1.products WHERE productid = 1;
ROLLBACK;

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Ask for more than the available stock. Expect ORA-20001.
DECLARE
  stock NUMBER;
BEGIN
  SELECT stockquantity INTO stock FROM user1.products WHERE productid = 1;
  user1.register_purchase(1, 1, stock + 1);
END;
/

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Try an unknown product. Expect ORA-20002.
EXEC user1.register_purchase(-1, 1, 1)

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Try an unknown customer. Expect ORA-20003.
EXEC user1.register_purchase(1, -1, 1)

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Try zero units. Expect ORA-20004.
EXEC user1.register_purchase(1, 1, 0)

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Confirm the original stock after the tests.
ROLLBACK;
SELECT stockquantity FROM user1.products WHERE productid = 1;

-- Arguments are product ID, customer ID and quantity, in that order.
-- RAISE_APPLICATION_ERROR rejects each invalid sale. These four errors are expected.
