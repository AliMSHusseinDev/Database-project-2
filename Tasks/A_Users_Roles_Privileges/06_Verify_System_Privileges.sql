-- Task A | Users Roles Privileges
-- File: 06_Verify_System_Privileges.sql
-- Run as: DBA
-- Purpose: Check direct grants and who can pass them on.
-- Expected: USER1 has the admin option for CREATE SESSION. USER2 has login rights.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN GRANTEE FORMAT A16
COLUMN PRIVILEGE FORMAT A22
COLUMN OWNER FORMAT A12
COLUMN TABLE_NAME FORMAT A20
SELECT grantee, privilege, admin_option FROM dba_sys_privs
WHERE grantee IN ('MANAGER_ROLE','MANAGER_USER','USER1','USER2') ORDER BY grantee, privilege;
SELECT grantee, owner, table_name, privilege, grantable FROM dba_tab_privs
WHERE grantee IN ('MANAGER_ROLE','USER2') ORDER BY grantee, table_name, privilege;
