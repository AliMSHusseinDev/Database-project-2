-- Task A | Users Roles Privileges
-- File: 09_Show_Role_Contents.sql
-- Run as: MANAGER_USER
-- Purpose: Inspect the manager role from its own session.
-- Expected: The role supplies account management rights and access to the session view.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN ROLE FORMAT A16
COLUMN PRIVILEGE FORMAT A22
COLUMN OWNER FORMAT A12
COLUMN TABLE_NAME FORMAT A20
SELECT role, privilege, admin_option FROM role_sys_privs WHERE role='MANAGER_ROLE' ORDER BY privilege;
SELECT role, owner, table_name, privilege, grantable FROM role_tab_privs WHERE role='MANAGER_ROLE';
