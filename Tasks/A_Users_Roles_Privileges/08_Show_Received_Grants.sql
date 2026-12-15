-- Task A | Users Roles Privileges
-- File: 08_Show_Received_Grants.sql
-- Run as: USER2
-- Purpose: Read the permissions received from USER1.
-- Expected: Each allowed object operation appears with its grant option.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN PRIVILEGE FORMAT A22
COLUMN OWNER FORMAT A12
COLUMN TABLE_NAME FORMAT A20
SELECT owner, table_name, privilege, grantable FROM user_tab_privs_recd
WHERE owner='USER1' ORDER BY table_name, privilege;
