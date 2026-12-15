-- POS_DBA | Role, system privileges and object privileges
SET LINESIZE 160
SET PAGESIZE 50
COLUMN grantee FORMAT A15
COLUMN permission FORMAT A44
COLUMN admin_option FORMAT A12
COLUMN grantable FORMAT A10

SELECT grantee, 'ROLE' AS kind, granted_role AS permission,
       admin_option, NULL AS grantable
FROM dba_role_privs
WHERE grantee = 'MANAGER_USER'
UNION ALL
SELECT grantee, 'SYSTEM', privilege, admin_option, NULL
FROM dba_sys_privs
WHERE grantee IN ('MANAGER_ROLE', 'USER1', 'USER2')
UNION ALL
SELECT grantee, 'OBJECT', privilege || ' ON ' || owner || '.' || table_name,
       NULL, grantable
FROM dba_tab_privs
WHERE grantee IN ('MANAGER_ROLE', 'USER2')
ORDER BY 1, 2, 3;
