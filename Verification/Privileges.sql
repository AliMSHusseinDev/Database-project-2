-- DBA: count only grants with the right owner, recipient and option.
DECLARE
  n NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM dba_sys_privs WHERE
    (grantee='MANAGER_ROLE' AND privilege IN ('CREATE SESSION','CREATE USER','ALTER USER','GRANT ANY PRIVILEGE'))
    OR (grantee='USER1' AND privilege='CREATE SESSION' AND admin_option='YES')
    OR (grantee='USER1' AND privilege IN ('CREATE TABLE','CREATE SEQUENCE','CREATE VIEW','CREATE PROCEDURE','CREATE TRIGGER'))
    OR (grantee='USER2' AND privilege='CREATE SESSION');
  IF n<>11 THEN RAISE_APPLICATION_ERROR(-20103,'Missing system privilege.'); END IF;

  SELECT COUNT(*) INTO n FROM dba_tab_privs WHERE
    (owner='SYS' AND table_name='V_$SESSION' AND privilege='SELECT' AND grantee='MANAGER_ROLE')
    OR (owner='USER1' AND grantee='USER2' AND (
      (privilege='SELECT' AND table_name='PRODUCTS' AND grantable='YES') OR
      (privilege='SELECT' AND table_name IN ('PURCHASES','CUSTOMERS','PURCHASES_LOG','PURCHASE_SEQ')) OR
      (privilege='UPDATE' AND table_name IN ('PURCHASES','PRODUCTS')) OR
      (privilege='INSERT' AND table_name='PURCHASES') OR
      (privilege='EXECUTE' AND table_name='REGISTER_PURCHASE')));
  IF n<>10 THEN RAISE_APPLICATION_ERROR(-20104,'Missing object privilege.'); END IF;

  SELECT COUNT(*) INTO n FROM dba_role_privs WHERE grantee='MANAGER_USER' AND granted_role='MANAGER_ROLE';
  IF n<>1 THEN RAISE_APPLICATION_ERROR(-20105,'Manager role missing.'); END IF;
  SELECT COUNT(*) INTO n FROM dba_users WHERE profile='POS17_XE_DEMO' AND account_status='OPEN'
    AND username IN ('MANAGER_USER','USER1','USER2');
  IF n<>3 THEN RAISE_APPLICATION_ERROR(-20106,'Account not open.'); END IF;
END;
/
