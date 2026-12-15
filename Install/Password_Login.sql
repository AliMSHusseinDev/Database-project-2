-- Fallback only. Run from the project root, in an interactive SQL*Plus session.
-- Arguments come from the launcher: mode and selected local PDB.
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET HISTORY OFF
SET ECHO OFF
SET VERIFY OFF
SET DEFINE ON
SET FEEDBACK OFF
SET SQLBLANKLINES ON
SET AUTOCOMMIT OFF
SET TERMOUT ON
DEFINE pos_pdb = "&2"
PROMPT Local Oracle &pos_pdb administrator login. Use this computer's SYS password.
PROMPT Type it exactly as set, without adding quotes. The input stays hidden.
ACCEPT pos_admin CHAR PROMPT 'SYS password: ' HIDE
CONNECT SYS/"&pos_admin"@"localhost:1521/&pos_pdb" AS SYSDBA
@Install/Validate_DBA.sql
@Install/Inventory.sql

-- Default to refusing any unrecognized state or mode.
DEFINE pos_next = "Stop_Login.sql"
COLUMN action_file NEW_VALUE pos_next NOPRINT
SELECT CASE
  WHEN '&1'='open' AND :inventory='READY' THEN 'Already_Ready.sql'
  WHEN '&1'='install' OR ('&1'='open' AND :inventory IN ('EMPTY','INTERRUPTED'))
    THEN 'Password_Build.sql'
  ELSE 'Stop_Login.sql'
END AS action_file FROM dual;
@Install/&pos_next
EXIT FAILURE ROLLBACK
