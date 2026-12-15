-- Tasks A-K | Full_Setup.sql
-- Run with Oracle SQL*Plus in a fresh, writable project PDB.
-- 1. Extract the entire ZIP. Open a terminal in Supermarket_POS_System.
-- 2. Start SQL*Plus: sqlplus /nolog
-- 3. Connect: CONNECT SYS@//localhost:1521/XEPDB1 AS SYSDBA
--    For Oracle Free use FREEPDB1 instead of XEPDB1.
--    Replace host, port or service with your actual PDB connection details.
--    Use an explicit service (not a local/root connection).
-- 4. Run: @Full_Setup.sql
-- 5. Enter the SYS password when connecting, and choose passwords for
--    MANAGER_USER, USER1 and USER2 when prompted. Keep these passwords.
--    Use 12-30 ASCII letters and digits, starting with a letter,
--    with upper case, lower case and digits (avoid substitution characters).
--    Re-enter the SYS password at the final DBA verification step.
-- 6. After setup, create SQL Developer connections for the four accounts
--    using the same host, port and PDB service. Disable autocommit for demos.
-- All @@ paths are relative to this script, not the terminal directory.
-- Purpose: Build and check the project under the correct accounts.
-- Expected: All 16 named objects are valid. USER2 inserts six purchases.
-- Transaction: DDL commits. Seed files commit. Setup never drops existing users.
-- Run once per fresh PDB; an existing project account causes setup to stop.
-- Task C, procedure tests, trigger tests, blocking and deadlock remain manual
-- demonstrations so that members can run them independently on the seed data.
-- See Requirements/Project_Requirements.pdf and START_HERE.md for each task's execution order.
-- E10 commits a real sale: run it only after all other tests and baseline checks.
SET DEFINE ON
SET SQLBLANKLINES ON
SET ECHO OFF
SET VERIFY OFF
SET FEEDBACK ON
SET LINESIZE 180
SET PAGESIZE 100
SET AUTOCOMMIT OFF
SET SERVEROUTPUT ON
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
DEFINE pos_service = "&_CONNECT_IDENTIFIER"
PROMPT === Step 1/6: DBA - create manager and role ===
SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
BEGIN
  IF SYS_CONTEXT('USERENV','ISDBA') <> 'TRUE' OR USER <> 'SYS' THEN
    RAISE_APPLICATION_ERROR(-20103,'Connect as SYS AS SYSDBA to the project PDB.');
  END IF;
END;
/
@@Tasks/A_Users_Roles_Privileges/01_DBA_Setup.sql

PROMPT === Step 2/6: Manager - create USER1 and USER2 ===
CONNECT manager_user/"&manager_pw"@"&pos_service"
@@Tasks/A_Users_Roles_Privileges/02_Manager_Setup.sql
@@Tasks/A_Users_Roles_Privileges/09_Show_Role_Contents.sql

PROMPT === Step 3/6: USER1 - create objects, seed reference data and grant access ===
CONNECT user1/"&owner_pw"@"&pos_service"
@@Tasks/A_Users_Roles_Privileges/03_User1_Grant_User2_Session.sql
@@Tasks/B_Tables_Constraints_Data/01_Create_Tables.sql
@@Tasks/B_Tables_Constraints_Data/02_Create_Sequences.sql
@@Tasks/B_Tables_Constraints_Data/11_Create_FK_Indexes.sql
@@Tasks/B_Tables_Constraints_Data/12_Validate_Purchase_Total.sql
@@Tasks/B_Tables_Constraints_Data/03_Insert_Products.sql
@@Tasks/B_Tables_Constraints_Data/04_Insert_Customers.sql
@@Tasks/D_Functions/01_Average_Purchase_Total.sql
@@Tasks/D_Functions/02_Customer_Total_Spending.sql
@@Tasks/D_Functions/03_Best_Selling_Product.sql
@@Tasks/E_Stored_Procedure/01_Create_Procedure.sql
@@Tasks/H_Views/01_Create_Details_View.sql
@@Tasks/H_Views/02_Create_Summary_View.sql
@@Tasks/K_Trigger/01_Create_Trigger.sql
@@Tasks/A_Users_Roles_Privileges/04_Grant_Object_Privileges.sql
@@Tasks/A_Users_Roles_Privileges/07_Verify_Object_Privileges.sql

PROMPT === Step 4/6: USER2 - insert initial purchases ===
CONNECT user2/"&entry_pw"@"&pos_service"
@@Tasks/A_Users_Roles_Privileges/08_Show_Received_Grants.sql
@@Tasks/B_Tables_Constraints_Data/05_Insert_Purchases.sql

PROMPT === Step 5/6: USER1 - verify schema and initial data ===
CONNECT user1/"&owner_pw"@"&pos_service"
@@Tasks/B_Tables_Constraints_Data/06_Show_Table_Structures.sql
@@Tasks/B_Tables_Constraints_Data/07_Show_Data.sql
@@Tasks/B_Tables_Constraints_Data/08_Show_Constraints.sql
@@Tasks/B_Tables_Constraints_Data/10_Verify_Setup.sql

PROMPT === Step 6/6: DBA - verify users, roles and privileges ===
PROMPT Enter the SYS password again when prompted.
CONNECT SYS@"&pos_service" AS SYSDBA
@@Tasks/A_Users_Roles_Privileges/05_Show_Users_And_Roles.sql
@@Tasks/A_Users_Roles_Privileges/06_Verify_System_Privileges.sql
UNDEFINE manager_pw owner_pw entry_pw pos_ts pos_service
PROMPT === Setup complete ===
PROMPT Verified 16 named objects and 2 FK indexes, 5 products, 5 customers, 6 purchases and 6 insert logs.
PROMPT The database is ready for the individual task demonstrations.
PROMPT Use the same PDB service for MANAGER_USER, USER1 and USER2 connections.
PROMPT Run blocking and deadlock demonstrations manually in separate sessions.
