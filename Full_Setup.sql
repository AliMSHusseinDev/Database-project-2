-- Project 17 | local classroom XE only. Run through Launch_Project.bat.
-- SQL*Plus uses Windows OS authentication and the local XE instance.
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET DEFINE ON
SET SQLBLANKLINES ON
SET ECHO OFF
SET VERIFY OFF
SET AUTOCOMMIT OFF
SET SERVEROUTPUT ON
@@Install/Demo.sql
PROMPT === Step 1/6: Checking local XEPDB1 and project ownership
@@Install/Reset.sql
@@Tasks/A_Users_Roles_Privileges/01_DBA_Setup.sql

PROMPT === Step 2/6: Manager - create USER1 and USER2 ===
CONNECT manager_user/"&manager_pw"@"&pos_service"
@@Tasks/A_Users_Roles_Privileges/02_Manager_Setup.sql
@@Tasks/A_Users_Roles_Privileges/09_Show_Role_Contents.sql
@@Tasks/C_Alter_User_Session/02_Lock_User.sql
@@Tasks/C_Alter_User_Session/04_Unlock_User.sql
@@Tasks/C_Alter_User_Session/06_Show_Manager_Session.sql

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
@@Install/Local_DBA.sql
@@Tasks/A_Users_Roles_Privileges/05_Show_Users_And_Roles.sql
@@Tasks/A_Users_Roles_Privileges/06_Verify_System_Privileges.sql
@@Verification/Privileges.sql
CONNECT user1/"&owner_pw"@"&pos_service"
@@Tasks/B_Tables_Constraints_Data/09_Test_Constraints.sql
@@Tasks/B_Tables_Constraints_Data/13_Test_Purchase_Total.sql
@@Tasks/D_Functions/04_Show_Source_Data.sql
@@Tasks/D_Functions/05_Test_Functions.sql
@@Tasks/D_Functions/06_Test_Edge_Cases.sql
@@Tasks/F_Reporting_Block/01_Show_Source_Data.sql
@@Tasks/F_Reporting_Block/02_Reporting_Block.sql
@@Tasks/F_Reporting_Block/03_Verify_Results.sql
@@Tasks/G_SQL_Query/01_Show_Source_Data.sql
@@Tasks/G_SQL_Query/02_Customer_Purchases_Query.sql
@@Tasks/H_Views/03_Show_Source_Data.sql
@@Tasks/H_Views/04_Test_Details_View.sql
@@Tasks/H_Views/05_Test_Summary_View.sql
CONNECT user2/"&entry_pw"@"&pos_service"
@@Tasks/C_Alter_User_Session/07_Verify_Login.sql
@@Tasks/E_Stored_Procedure/02_Show_Current_Data.sql
@@Tasks/E_Stored_Procedure/03_Test_Success.sql
@@Tasks/E_Stored_Procedure/04_Test_Rejections.sql
@@Tasks/E_Stored_Procedure/05_Test_Exact_Stock.sql
@@Tasks/E_Stored_Procedure/06_Show_Results.sql
@@Tasks/K_Trigger/02_Show_Log_Before.sql
@@Tasks/K_Trigger/03_Test_Insert.sql
@@Tasks/K_Trigger/04_Show_Insert_Log.sql
@@Tasks/K_Trigger/05_Test_Update.sql
@@Tasks/K_Trigger/06_Show_Log_After.sql
@@Tasks/K_Trigger/07_Verify_Log.sql
CONNECT user1/"&owner_pw"@"&pos_service"
@@Tasks/B_Tables_Constraints_Data/10_Verify_Setup.sql
@@Verification/Results.sql

UNDEFINE manager_pw owner_pw entry_pw pos_ts pos_service
PROMPT POS17 SQL SETUP PASSED
