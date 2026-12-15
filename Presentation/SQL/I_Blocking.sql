-- Keep 3 sessions open. Select ONE numbered step inside the comment, then F5.
-- Do not run this whole file. Use the same worksheet for each account.
/*
-- 1 | POS_USER1 | Hold purchase 1
SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_I_A', NULL)
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;

-- 2 | POS_USER2 | Leave this running and switch to the manager
SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_I_B', NULL)
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;

-- 3 | POS_MANAGER | Show both sessions while USER2 waits
SET LINESIZE 160
COLUMN username FORMAT A12
COLUMN lock_role FORMAT A9
COLUMN event FORMAT A32
SELECT CASE WHEN s.sid = w.sid THEN 'WAITER' ELSE 'BLOCKER' END AS lock_role,
       s.username, s.sid, s.serial#, s.event, s.blocking_session
FROM v$session w JOIN v$session s
  ON s.sid = w.sid OR s.sid = w.blocking_session
WHERE w.module = 'POS_I_B' AND w.blocking_session_status = 'VALID'
  AND s.module IN ('POS_I_A', 'POS_I_B')
ORDER BY lock_role;

-- 4 | POS_USER1 | Release the lock
ROLLBACK;

-- 5 | POS_USER2 | Wait for "1 row updated", then undo it
ROLLBACK;

-- 6 | POS_MANAGER | Both rows should say FINISHED
SELECT username, sid, serial#,
       CASE WHEN taddr IS NULL THEN 'FINISHED' ELSE 'OPEN' END AS state
FROM v$session WHERE module IN ('POS_I_A', 'POS_I_B');
*/
