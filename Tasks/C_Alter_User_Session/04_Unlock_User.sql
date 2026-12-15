-- Task C | Alter User Session
-- File: 04_Unlock_User.sql
-- Run as: MANAGER_USER
-- Session: Keep this same Manager worksheet for steps 2, 4 and 6.
-- Purpose: Unlock the USER2 account.
-- Expected: USER2 can log in again.
-- Transaction: DDL commits. Finish the unlock before leaving Task C.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN USER FORMAT A16
ALTER USER user2 ACCOUNT UNLOCK;
