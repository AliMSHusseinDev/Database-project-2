-- Read-only inventory for first use and team diagnostics.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
WHENEVER OSERROR EXIT FAILURE ROLLBACK
SET ECHO OFF
SET VERIFY OFF
SET FEEDBACK OFF
SET SQLBLANKLINES ON
@@Local_DBA.sql
SET SERVEROUTPUT ON
DECLARE
  accounts NUMBER;
  marked NUMBER;
  roles_found NUMBER;
  valid_objects NUMBER;
BEGIN
  SELECT COUNT(*) INTO accounts FROM dba_users
    WHERE username IN ('MANAGER_USER','USER1','USER2','MANAGER_ROLE');
  SELECT COUNT(*) INTO roles_found FROM dba_roles
    WHERE role IN ('MANAGER_USER','USER1','USER2','MANAGER_ROLE');
  IF accounts=0 AND roles_found=0 THEN
    DBMS_OUTPUT.PUT_LINE('POS17 EMPTY');
    RETURN;
  END IF;

  SELECT COUNT(*) INTO marked FROM dba_users
    WHERE username IN ('MANAGER_USER','USER1','USER2')
      AND profile='POS17_XE_DEMO' AND account_status='OPEN' AND common='NO';
  SELECT COUNT(*) INTO valid_objects FROM dba_objects
    WHERE owner='USER1' AND status='VALID' AND (
      (object_type='TABLE' AND object_name IN ('PRODUCTS','CUSTOMERS','PURCHASES','PURCHASES_LOG')) OR
      (object_type='SEQUENCE' AND object_name IN ('PRODUCT_SEQ','CUSTOMER_SEQ','PURCHASE_SEQ','LOG_SEQ')) OR
      (object_type='FUNCTION' AND object_name IN
         ('GET_AVG_PURCHASE_TOTAL','GET_CUSTOMER_TOTAL_SPENDING','GET_BEST_SELLING_PRODUCT')) OR
      (object_type='PROCEDURE' AND object_name='REGISTER_PURCHASE') OR
      (object_type='VIEW' AND object_name IN ('V_PURCHASES_DETAILS','V_PURCHASES_SUMMARY')) OR
      (object_type='TRIGGER' AND object_name IN ('PURCHASES_AUDIT','PURCHASES_TOTAL_CHECK')));
  DBMS_OUTPUT.PUT_LINE('Open project accounts: '||marked||'/3. Valid project objects: '||valid_objects||'/16.');
  -- A listener failure on the old first login left only the marked manager.
  IF accounts=1 AND marked=1 AND roles_found=1 THEN
    SELECT COUNT(*) INTO roles_found FROM dba_role_privs
    WHERE grantee='MANAGER_USER' AND granted_role='MANAGER_ROLE';
    IF roles_found=1 THEN
      DBMS_OUTPUT.PUT_LINE('POS17 INTERRUPTED');
      RETURN;
    END IF;
  END IF;
  IF marked=3 AND valid_objects=16 AND roles_found=1 THEN
    DBMS_OUTPUT.PUT_LINE('POS17 READY');
  ELSE
    DBMS_OUTPUT.PUT_LINE('POS17 EXISTING OR INCOMPLETE');
  END IF;
END;
/
EXIT SUCCESS ROLLBACK
