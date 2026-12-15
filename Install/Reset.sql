-- Only the local DBA runs this file. Complete all checks before any DROP.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
@@Validate_DBA.sql
SET SERVEROUTPUT ON
DECLARE
  n NUMBER;
  legacy_users NUMBER;
  PROCEDURE reject_if(found NUMBER, reason VARCHAR2) IS
  BEGIN
    IF found > 0 THEN RAISE_APPLICATION_ERROR(-20101, reason); END IF;
  END;
BEGIN
  SELECT COUNT(*) INTO n FROM v$pdbs
  WHERE name=SYS_CONTEXT('USERENV','CON_NAME') AND open_mode='READ WRITE' AND restricted='NO';
  IF n<>1 THEN RAISE_APPLICATION_ERROR(-20100,'The selected PDB is not writable.'); END IF;

  SELECT COUNT(*) INTO n FROM dba_users
  WHERE (username IN ('USER1','USER2','MANAGER_USER') AND
         (profile NOT IN ('POS17_XE_DEMO','DEFAULT') OR common <> 'NO' OR oracle_maintained <> 'N'))
     OR (profile='POS17_XE_DEMO' AND username NOT IN ('USER1','USER2','MANAGER_USER'))
     OR username='MANAGER_ROLE';
  reject_if(n,'Conflicting account or profile. No changes made.');

  SELECT COUNT(*) INTO n FROM dba_roles
  WHERE role IN ('USER1','USER2','MANAGER_USER')
     OR (role='MANAGER_ROLE' AND (common <> 'NO' OR oracle_maintained <> 'N'
         OR NOT EXISTS (SELECT 1 FROM dba_role_privs
                        WHERE grantee='MANAGER_USER' AND granted_role='MANAGER_ROLE')));
  reject_if(n,'Role ownership cannot be verified.');

  SELECT COUNT(*) INTO n FROM dba_role_privs
  WHERE granted_role='MANAGER_ROLE' AND grantee NOT IN ('MANAGER_USER','SYS');
  reject_if(n,'Another account uses the manager role.');

  SELECT COUNT(*) INTO n FROM v$session
  WHERE username IN ('USER1','USER2','MANAGER_USER') AND con_id=SYS_CONTEXT('USERENV','CON_ID');
  reject_if(n,'Disconnect the project sessions before rebuilding.');

  SELECT COUNT(*) INTO n FROM dba_objects
  WHERE owner IN ('USER2','MANAGER_USER') OR (owner='USER1' AND NOT (
    (object_type='TABLE' AND object_name IN ('CUSTOMERS','PRODUCTS','PURCHASES','PURCHASES_LOG')) OR
    (object_type='SEQUENCE' AND object_name IN ('CUSTOMER_SEQ','PRODUCT_SEQ','PURCHASE_SEQ','LOG_SEQ')) OR
    (object_type='FUNCTION' AND object_name IN
      ('GET_AVG_PURCHASE_TOTAL','GET_CUSTOMER_TOTAL_SPENDING','GET_BEST_SELLING_PRODUCT')) OR
    (object_type='PROCEDURE' AND object_name='REGISTER_PURCHASE') OR
    (object_type='VIEW' AND object_name IN ('V_PURCHASES_DETAILS','V_PURCHASES_SUMMARY')) OR
    (object_type='TRIGGER' AND object_name IN ('PURCHASES_TOTAL_CHECK','PURCHASES_AUDIT')) OR
    (object_type='INDEX' AND object_name IN ('PRODUCTS_PK','CUSTOMERS_PK','CUSTOMERS_PHONE_UQ',
      'PURCHASES_PK','PURCHASES_LOG_PK','PURCHASES_PRODUCT_IDX','PURCHASES_CUSTOMER_IDX'))
  ));
  reject_if(n,'Unexpected schema object. Rebuild cancelled.');

  SELECT COUNT(*) INTO n FROM dba_constraints WHERE r_owner='USER1' AND owner<>'USER1';
  reject_if(n,'External foreign key references USER1.');
  SELECT COUNT(*) INTO n FROM dba_dependencies WHERE referenced_owner='USER1' AND owner<>'USER1';
  reject_if(n,'Another schema depends on USER1.');
  SELECT COUNT(*) INTO n FROM dba_tab_privs WHERE owner='USER1' AND grantee<>'USER2';
  reject_if(n,'External grants on USER1 objects.');

  -- Old releases used DEFAULT. Require the complete account group, schema and grants.
  SELECT COUNT(*) INTO legacy_users FROM dba_users
  WHERE username IN ('MANAGER_USER','USER1','USER2') AND profile='DEFAULT';
  IF legacy_users > 0 THEN
    IF legacy_users<>3 THEN
      RAISE_APPLICATION_ERROR(-20101,'Mixed or incomplete legacy accounts. No changes made.');
    END IF;
    SELECT COUNT(*) INTO n FROM (
      SELECT table_name, LISTAGG(column_name, ',') WITHIN GROUP (ORDER BY column_id) AS cols
      FROM dba_tab_columns
      WHERE owner='USER1' AND table_name IN ('PRODUCTS','CUSTOMERS','PURCHASES','PURCHASES_LOG')
      GROUP BY table_name
    ) WHERE (table_name='PRODUCTS' AND cols='PRODUCTID,NAME,CATEGORY,PRICE,STOCKQUANTITY')
         OR (table_name='CUSTOMERS' AND cols='CUSTOMERID,NAME,PHONE')
         OR (table_name='PURCHASES' AND cols='PURCHASEID,PRODUCTID,CUSTOMERID,PURCHASEDATE,QUANTITY,TOTAL')
         OR (table_name='PURCHASES_LOG' AND cols='LOGID,PURCHASEID,ACTIONTYPE,ACTIONTIME');
    IF n<>4 THEN RAISE_APPLICATION_ERROR(-20101,'Legacy POS tables not recognized.'); END IF;

    SELECT COUNT(*) INTO n FROM dba_sys_privs
    WHERE grantee IN ('USER1','USER2','MANAGER_USER','MANAGER_ROLE');
    IF n<>11 THEN RAISE_APPLICATION_ERROR(-20101,'Unexpected legacy system grants.'); END IF;
    SELECT COUNT(*) INTO n FROM dba_tab_privs
    WHERE grantee IN ('USER1','USER2','MANAGER_USER','MANAGER_ROLE');
    IF n<>10 THEN RAISE_APPLICATION_ERROR(-20101,'Unexpected legacy object grants.'); END IF;
    SELECT COUNT(*) INTO n FROM dba_role_privs
    WHERE grantee IN ('USER1','USER2','MANAGER_USER','MANAGER_ROLE');
    IF n<>1 THEN RAISE_APPLICATION_ERROR(-20101,'Unexpected legacy role grants.'); END IF;
    SELECT COUNT(*) INTO n FROM dba_col_privs
    WHERE owner IN ('USER1','USER2','MANAGER_USER')
       OR grantee IN ('USER1','USER2','MANAGER_USER','MANAGER_ROLE');
    reject_if(n,'Unexpected column privileges.');
    SELECT COUNT(*) INTO n FROM dba_recyclebin WHERE owner IN ('USER1','USER2','MANAGER_USER');
    reject_if(n,'Unverified legacy objects in the recycle bin.');

    -- Match each grant to the original installation.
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
  END IF;

  SELECT COUNT(*) INTO n FROM dba_profiles WHERE profile='POS17_XE_DEMO';
  IF n=0 THEN
    EXECUTE IMMEDIATE 'CREATE PROFILE pos17_xe_demo LIMIT PASSWORD_LIFE_TIME DEFAULT';
  END IF;
  IF legacy_users=3 THEN
    DBMS_OUTPUT.PUT_LINE('Verified legacy Project 17 accounts. Rebuilding the demo.');
    EXECUTE IMMEDIATE 'ALTER USER manager_user PROFILE pos17_xe_demo';
    EXECUTE IMMEDIATE 'ALTER USER user1 PROFILE pos17_xe_demo';
    EXECUTE IMMEDIATE 'ALTER USER user2 PROFILE pos17_xe_demo';
  END IF;

  FOR r IN (SELECT role FROM dba_roles WHERE role='MANAGER_ROLE') LOOP
    EXECUTE IMMEDIATE 'DROP ROLE manager_role';
  END LOOP;
  FOR u IN (SELECT username FROM dba_users WHERE profile='POS17_XE_DEMO'
            AND username IN ('USER1','USER2','MANAGER_USER')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
END;
/
