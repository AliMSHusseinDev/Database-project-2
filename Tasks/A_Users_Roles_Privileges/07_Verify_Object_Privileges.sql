-- Task A | Users Roles Privileges
-- File: 07_Verify_Object_Privileges.sql
-- Run as: USER1
-- Purpose: Inspect grants made by the owner.
-- Expected: SELECT on PRODUCTS is grantable. The log has a read grant only.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN GRANTEE FORMAT A16
COLUMN PRIVILEGE FORMAT A22
COLUMN TABLE_NAME FORMAT A20
SELECT grantee, table_name, privilege, grantable FROM user_tab_privs_made
WHERE grantee='USER2' ORDER BY table_name, privilege;
