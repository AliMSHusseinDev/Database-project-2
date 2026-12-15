-- Task I | Blocking
-- File: 04_Manager_Show_Blocking.sql
-- Run as: MANAGER_USER
-- Session: C
-- Purpose: Identify the waiting session and its actual blocker.
-- Expected: Both real SIDs are shown. The waiter reports TX row lock contention.
-- Transaction: Read only. Run while B waits.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN USERNAME FORMAT A16
COLUMN EVENT FORMAT A32
COLUMN LOCK_ROLE FORMAT A9
SET AUTOCOMMIT OFF
SELECT CASE WHEN s.sid=w.sid THEN 'WAITER' ELSE 'BLOCKER' END AS lock_role,
       s.username, s.sid, s.serial#, s.event, s.blocking_session
FROM v$session w JOIN v$session s ON (s.sid=w.sid OR s.sid=w.blocking_session)
WHERE w.module='POS_I_B' AND w.blocking_session_status='VALID'
  AND s.module IN ('POS_I_A','POS_I_B')
ORDER BY lock_role;
