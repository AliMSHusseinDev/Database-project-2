-- Task A | Users, Roles and Privileges
-- Run as: SYS AS SYSDBA (POS_DBA)
-- Purpose: Show the three project accounts.
SET LINESIZE 175
SET PAGESIZE 50
COLUMN username FORMAT A14
COLUMN account_status FORMAT A16
COLUMN grantee FORMAT A14
COLUMN granted_role FORMAT A15
COLUMN privilege FORMAT A23
COLUMN admin_option FORMAT A12
COLUMN owner FORMAT A8
COLUMN grantor FORMAT A10
COLUMN table_name FORMAT A19
COLUMN grantable FORMAT A10
SELECT username, account_status
FROM dba_users
WHERE username IN ('MANAGER_USER', 'USER1', 'USER2');

-- Task A | Users, Roles and Privileges
-- Run as: SYS AS SYSDBA (POS_DBA)
-- Purpose: Show the role given to the manager.
SELECT grantee, granted_role, admin_option
FROM dba_role_privs
WHERE grantee = 'MANAGER_USER';

-- Task A | Users, Roles and Privileges
-- Run as: SYS AS SYSDBA (POS_DBA)
-- Purpose: Check system privileges and ADMIN OPTION.
SELECT grantee, privilege, admin_option
FROM dba_sys_privs
WHERE grantee IN ('MANAGER_ROLE', 'MANAGER_USER', 'USER1', 'USER2')
ORDER BY grantee, privilege;

-- Task A | Users, Roles and Privileges
-- Run as: SYS AS SYSDBA (POS_DBA)
-- Purpose: Check object privileges and GRANT OPTION.
SELECT grantee, owner, table_name, privilege, grantable, grantor
FROM dba_tab_privs
WHERE grantee IN ('MANAGER_ROLE', 'USER2')
ORDER BY grantee, table_name, privilege;

-- GRANTOR gave the privilege to GRANTEE. OWNER owns the object.
-- ADMIN_OPTION = YES lets USER1 grant CREATE SESSION to another user.
-- GRANTABLE = YES lets USER2 grant SELECT on USER1.PRODUCTS to others.
-- NO means this grant does not include the right to pass it on.
