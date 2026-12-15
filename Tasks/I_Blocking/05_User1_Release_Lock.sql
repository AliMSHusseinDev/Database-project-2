-- Task I | Blocking
-- File: 05_User1_Release_Lock.sql
-- Run as: USER1
-- Session: A
-- Purpose: Release the lock.
-- Expected: B can now finish its update.
-- Transaction: Roll back now. Leave the worksheet open for the final check.

SET AUTOCOMMIT OFF
ROLLBACK;
