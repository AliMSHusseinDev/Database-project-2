-- Task C | Alter User Session
-- File: 06_Show_Manager_Session.sql
-- Run as: MANAGER_USER
-- Session: Same Manager worksheet as steps 2 and 4.
-- Purpose: Identify the session that changed the account.
-- Expected: One row gives the manager name, SID and serial number.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN USERNAME FORMAT A16
SELECT username, sid, serial# FROM v$session
WHERE sid=TO_NUMBER(SYS_CONTEXT('USERENV','SID'));
