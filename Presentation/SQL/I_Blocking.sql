-- Task I | Blocking
-- Run as: Use the connection shown in each step.
-- Purpose: Select one step at a time inside the comment and press F5.
-- Reuse each account's worksheet. Keep Auto Commit off.
/*
-- Task I | Blocking
-- Run as: USER1 (POS_USER1)
-- Purpose: 1. Lock purchase 1 without committing.
SET AUTOCOMMIT OFF
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;

-- Task I | Blocking
-- Run as: USER2 (POS_USER2)
-- Purpose: 2. Update the same row. Leave this session waiting.
SET AUTOCOMMIT OFF
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;

-- Task I | Blocking
-- Run as: MANAGER_USER (POS_MANAGER)
-- Purpose: 3. Show the waiter and the real blocker while USER2 waits.
SET LINESIZE 210
SET PAGESIZE 50
COLUMN waiting_user FORMAT A12
COLUMN waiting_event FORMAT A30
COLUMN blocking_user FORMAT A13
COLUMN blocking_event FORMAT A29
SELECT w.username AS waiting_user, w.sid AS waiting_sid,
       w.serial# AS waiting_serial, w.event AS waiting_event,
       w.blocking_session,
       b.username AS blocking_user, b.sid AS blocking_sid,
       b.serial# AS blocking_serial, b.event AS blocking_event,
       b.blocking_session AS blocker_waits_for
FROM v$session w
JOIN v$session b ON w.blocking_session = b.sid
WHERE w.username = 'USER2' AND b.username = 'USER1';

-- Task I | Blocking
-- Run as: USER1 (POS_USER1)
-- Purpose: 4. Release the lock.
ROLLBACK;

-- Task I | Blocking
-- Run as: USER2 (POS_USER2)
-- Purpose: 5. Wait for the update to finish, then undo it.
ROLLBACK;

-- Task I | Blocking
-- Run as: MANAGER_USER (POS_MANAGER)
-- Purpose: 6. Check that nobody is waiting. Expect no rows.
COLUMN username FORMAT A12
SELECT username, sid, serial#, blocking_session
FROM v$session
WHERE username IN ('USER1', 'USER2')
  AND blocking_session IS NOT NULL;
*/
