-- Task A | Users Roles Privileges
-- File: 04_Grant_Object_Privileges.sql
-- Run as: USER1
-- Purpose: Give USER2 the permissions needed for data entry and the two lock exercises.
-- Expected: Only the product read grant can be passed on.
-- Transaction: DDL commits. Run during initial setup.

SET LINESIZE 180
SET PAGESIZE 80
GRANT SELECT ON Products TO user2 WITH GRANT OPTION;
GRANT UPDATE ON Products TO user2;
GRANT SELECT ON Customers TO user2;
GRANT SELECT, INSERT, UPDATE ON Purchases TO user2;
GRANT SELECT ON Purchases_LOG TO user2;
GRANT SELECT ON purchase_seq TO user2;
GRANT EXECUTE ON register_purchase TO user2;
