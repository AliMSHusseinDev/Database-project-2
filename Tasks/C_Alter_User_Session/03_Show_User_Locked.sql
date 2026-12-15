-- Task C | Alter User Session
-- File: 03_Show_User_Locked.sql
-- Run as: DBA
-- Session: DBA observer
-- Purpose: Read the USER2 account status at step 3.
-- Expected: The account status is LOCKED.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN USERNAME FORMAT A16
COLUMN ACCOUNT_STATUS FORMAT A18
SELECT username, account_status FROM dba_users WHERE username='USER2';
