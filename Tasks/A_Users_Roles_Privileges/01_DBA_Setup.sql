-- Task A | Users Roles Privileges
-- File: 01_DBA_Setup.sql
-- Run as: DBA
-- Purpose: Create the local manager and give the manager its role.
-- Expected: One manager role holds four system privileges and permission to read session activity.
-- Transaction: DDL commits. Start in a fresh writable PDB.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN USERNAME FORMAT A16
COLUMN USER FORMAT A16
COLUMN ROLE FORMAT A16
COLUMN PRIVILEGE FORMAT A22
COLUMN NAME FORMAT A27
COLUMN PDB FORMAT A18
SET ECHO OFF
SET VERIFY OFF
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
DECLARE
  used_names NUMBER;
BEGIN
  IF NVL(TO_NUMBER(SYS_CONTEXT('USERENV','CON_ID')),0) < 3 THEN
    RAISE_APPLICATION_ERROR(-20100,'Connect to a writable project PDB.');
  END IF;
  SELECT COUNT(*) INTO used_names FROM
    (SELECT username AS name FROM dba_users UNION ALL SELECT role FROM dba_roles)
  WHERE name IN ('MANAGER_USER','MANAGER_ROLE','USER1','USER2');
  IF used_names > 0 THEN
    RAISE_APPLICATION_ERROR(-20101,'A project name is in use. Use a fresh PDB or inspect the existing setup.');
  END IF;
END;
/
ACCEPT manager_pw CHAR PROMPT 'Choose manager password: ' HIDE
CREATE USER manager_user IDENTIFIED BY "&manager_pw";
CREATE ROLE manager_role;
GRANT CREATE SESSION, CREATE USER, ALTER USER, GRANT ANY PRIVILEGE TO manager_role;
GRANT SELECT ON sys.v_$session TO manager_role;
GRANT manager_role TO manager_user;
