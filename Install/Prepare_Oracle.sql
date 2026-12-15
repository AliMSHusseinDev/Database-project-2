-- Local OS authentication works even when the network listener is down.
-- Verify the configured endpoint before the reset can touch any project account.
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET VERIFY OFF
CONNECT / AS SYSDBA
PROMPT POS17 OS LOGIN OK
DECLARE
  db_name VARCHAR2(128);
  pdb_state VARCHAR2(20);
  socket UTL_TCP.connection;
BEGIN
  SELECT name INTO db_name FROM v$database;
  IF db_name NOT IN ('XE','FREE') OR SYS_CONTEXT('USERENV','CON_NAME') <> 'CDB$ROOT'
     OR USER <> 'SYS' OR SYS_CONTEXT('USERENV','ISDBA') <> 'TRUE' THEN
    RAISE_APPLICATION_ERROR(-20100,'Expected the local XE or FREE root as SYSDBA.');
  END IF;

  BEGIN
    socket := UTL_TCP.open_connection('localhost', 1521, tx_timeout=>3);
    UTL_TCP.close_connection(socket);
  EXCEPTION WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20140,'Cannot reach localhost:1521. Check the XE listener. '||SQLERRM);
  END;

  SELECT open_mode INTO pdb_state FROM v$pdbs WHERE name=db_name||'PDB1';
  IF pdb_state='MOUNTED' THEN
    EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE '||db_name||'PDB1 OPEN READ WRITE';
  ELSIF pdb_state<>'READ WRITE' THEN
    RAISE_APPLICATION_ERROR(-20141,'The selected PDB must be read write.');
  END IF;
  EXECUTE IMMEDIATE 'ALTER SYSTEM REGISTER';
END;
/
-- Derive the target from Oracle itself, even for standalone Full_Setup.sql.
COLUMN detected_pdb NEW_VALUE pos_pdb NOPRINT
SELECT name||'PDB1' AS detected_pdb FROM v$database;
PROMPT POS17 NETWORK CHECK PASSED &pos_pdb
