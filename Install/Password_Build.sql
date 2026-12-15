-- Called only after a successful SYS login to the local project PDB.
-- Confirm the output file is writable before any project DDL.
SPOOL POS17-Setup.log REPLACE
PROMPT Verified local administrator. Starting project setup.
SPOOL OFF
@Install/Demo.sql
@Install/Reset.sql
@Tasks/A_Users_Roles_Privileges/01_DBA_Setup.sql
PROMPT Preparing the project and testing classroom accounts...
SET FEEDBACK ON
SET TERMOUT OFF
SPOOL POS17-Setup.log APPEND
@Install/Run_Tasks.sql
SPOOL OFF
SET TERMOUT ON
SET VERIFY OFF
SET ECHO OFF
CONNECT SYS/"&pos_admin"@"localhost:1521/&pos_pdb" AS SYSDBA
UNDEFINE pos_admin
@Install/Validate_DBA.sql
SET TERMOUT OFF
SPOOL POS17-Setup.log APPEND
@Install/Verify_DBA.sql
SET TERMOUT ON
PROMPT POS17 SQL SETUP PASSED
SPOOL OFF
EXIT 22 ROLLBACK
