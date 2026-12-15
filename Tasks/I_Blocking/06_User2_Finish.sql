-- Task I | Blocking
-- File: 06_User2_Finish.sql
-- Run as: USER2
-- Session: B
-- Purpose: Finish the waiting update after it returns.
-- Expected: Both sessions have rolled back.
-- Transaction: Roll back now. Leave the worksheet open for the final check.

SET AUTOCOMMIT OFF
ROLLBACK;
