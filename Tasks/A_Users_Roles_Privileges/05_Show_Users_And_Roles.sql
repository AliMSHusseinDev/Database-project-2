-- Task A | Users Roles Privileges
-- File: 05_Show_Users_And_Roles.sql
-- Run as: DBA
-- Purpose: Inspect local accounts, role membership and owner quota.
-- Expected: All three project users are open. USER1 has unlimited quota on its default tablespace.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN USERNAME FORMAT A16
COLUMN ACCOUNT_STATUS FORMAT A18
COLUMN DEFAULT_TABLESPACE FORMAT A18
COLUMN GRANTEE FORMAT A16
COLUMN GRANTED_ROLE FORMAT A18
COLUMN OWNER FORMAT A12
COLUMN OBJECT_NAME FORMAT A28
COLUMN OBJECT_TYPE FORMAT A15
COLUMN TABLESPACE_NAME FORMAT A18
SELECT username, account_status, default_tablespace FROM dba_users
WHERE username IN ('MANAGER_USER','USER1','USER2') ORDER BY username;
SELECT grantee, granted_role, admin_option FROM dba_role_privs WHERE granted_role='MANAGER_ROLE';
SELECT username, tablespace_name, max_bytes FROM dba_ts_quotas WHERE username='USER1';
SELECT owner, object_type, object_name, status FROM dba_objects
WHERE owner IN ('MANAGER_USER','USER1','USER2') ORDER BY owner, object_type, object_name;
