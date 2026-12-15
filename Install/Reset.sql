-- Only the local DBA runs this file. Complete all checks before any DROP.
@@Local_DBA.sql
DECLARE
  n NUMBER;
  PROCEDURE reject_if(found NUMBER, reason VARCHAR2) IS
  BEGIN
    IF found > 0 THEN RAISE_APPLICATION_ERROR(-20101, reason); END IF;
  END;
BEGIN
  SELECT COUNT(*) INTO n FROM v$pdbs
  WHERE name='XEPDB1' AND open_mode='READ WRITE' AND restricted='NO';
  IF n<>1 THEN RAISE_APPLICATION_ERROR(-20100,'XEPDB1 is not writable.'); END IF;

  SELECT COUNT(*) INTO n FROM dba_users
  WHERE (username IN ('USER1','USER2','MANAGER_USER') AND
         (profile <> 'POS17_XE_DEMO' OR common <> 'NO' OR oracle_maintained <> 'N'))
     OR (profile='POS17_XE_DEMO' AND username NOT IN ('USER1','USER2','MANAGER_USER'))
     OR username='MANAGER_ROLE';
  reject_if(n,'Unmarked or conflicting account. No automatic takeover.');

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

  FOR r IN (SELECT role FROM dba_roles WHERE role='MANAGER_ROLE') LOOP
    EXECUTE IMMEDIATE 'DROP ROLE manager_role';
  END LOOP;
  FOR u IN (SELECT username FROM dba_users WHERE profile='POS17_XE_DEMO'
            AND username IN ('USER1','USER2','MANAGER_USER')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
  SELECT COUNT(*) INTO n FROM dba_profiles WHERE profile='POS17_XE_DEMO';
  IF n=0 THEN
    EXECUTE IMMEDIATE 'CREATE PROFILE pos17_xe_demo LIMIT PASSWORD_LIFE_TIME DEFAULT';
  END IF;
END;
/
