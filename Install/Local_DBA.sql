-- Local Oracle administrator. No SYS password is stored or sent.
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = &pos_pdb;
@@Validate_DBA.sql
