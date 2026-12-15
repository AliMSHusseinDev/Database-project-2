-- Task J | Deadlock
-- File: 06A_User1_Rollback.sql
-- Run as: USER1
-- Session: A
-- Purpose: Release all locks held by this session.
-- Expected: The other session can finish. Both sessions must eventually roll back.
-- Transaction: Run immediately if this session got ORA-00060. Otherwise wait for its pending update to finish, then run.

SET AUTOCOMMIT OFF
ROLLBACK;
