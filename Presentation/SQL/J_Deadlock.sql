-- Task J | Deadlock
-- Run as: Use the connection shown in each step.
-- Purpose: Select one step at a time inside the comment and press F5.
-- Reuse each account's worksheet. Keep Auto Commit off.
/*
-- Task J | Deadlock
-- Run as: USER1 (POS_USER1)
-- Purpose: 1. Lock the purchase row.
SET AUTOCOMMIT OFF
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;

-- Task J | Deadlock
-- Run as: USER2 (POS_USER2)
-- Purpose: 2. Lock the product row.
SET AUTOCOMMIT OFF
UPDATE user1.products SET stockquantity = stockquantity WHERE productid = 1;

-- Task J | Deadlock
-- Run as: USER1 (POS_USER1)
-- Purpose: 3. Request the product. Leave this waiting.
UPDATE user1.products SET stockquantity = stockquantity WHERE productid = 1;

-- Task J | Deadlock
-- Run as: USER2 (POS_USER2)
-- Purpose: 4. Request the purchase. Watch both sessions for ORA-00060.
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;

-- Task J | Deadlock
-- Run as: The USER1 or USER2 session showing ORA-00060
-- Purpose: 5. Undo the earlier lock in the session with the error.
ROLLBACK;

-- Task J | Deadlock
-- Run as: The other USER1 or USER2 session
-- Purpose: 6. After the other update completes, undo it too.
ROLLBACK;

-- Task J | Deadlock
-- Run as: MANAGER_USER (POS_MANAGER)
-- Purpose: 7. Check that nobody is waiting. Expect no rows.
COLUMN username FORMAT A12
SELECT username, sid, serial#, blocking_session
FROM v$session
WHERE username IN ('USER1', 'USER2')
  AND blocking_session IS NOT NULL;
*/
