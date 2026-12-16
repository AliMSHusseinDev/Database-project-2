-- Local Oracle administrator. No SYS password is stored or sent.
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = XEPDB1;
@@Validate_DBA.sql
