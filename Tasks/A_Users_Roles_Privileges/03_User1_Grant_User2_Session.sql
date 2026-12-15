-- Task A | Users Roles Privileges
-- File: 03_User1_Grant_User2_Session.sql
-- Run as: USER1
-- Purpose: Give USER2 the right to log in.
-- Expected: USER1 uses the admin option on its login privilege.
-- Transaction: DDL commits. Run during initial setup.

GRANT CREATE SESSION TO user2;
