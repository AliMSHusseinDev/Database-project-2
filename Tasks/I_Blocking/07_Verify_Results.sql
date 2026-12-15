-- Task I | Blocking
-- File: 07_Verify_Results.sql
-- Run as: MANAGER_USER
-- Session: C (read-only observer)
-- Purpose: Check both sessions after rollback.
-- Expected: Both tagged sessions have no transaction address and no blocking session.
-- Transaction: Read only. Keep A and B connected until this check ends.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN USERNAME FORMAT A16
SET AUTOCOMMIT OFF
SELECT username, sid, serial#, blocking_session,
       CASE WHEN taddr IS NULL THEN 'FINISHED' ELSE 'OPEN' END AS transaction_state
FROM v$session WHERE module IN ('POS_I_A','POS_I_B') ORDER BY username;
