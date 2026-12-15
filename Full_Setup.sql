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
@@Install/Prepare_XE.sql
@@Install/Local_DBA.sql
@@Install/Reset.sql
@@Tasks/A_Users_Roles_Privileges/01_DBA_Setup.sql

@@Install/Run_Tasks.sql
@@Install/Local_DBA.sql
@@Install/Verify_DBA.sql
UNDEFINE manager_pw owner_pw entry_pw pos_ts pos_service
PROMPT POS17 SQL SETUP PASSED
