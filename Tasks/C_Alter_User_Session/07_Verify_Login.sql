-- Task C | Alter User Session
-- File: 07_Verify_Login.sql
-- Run as: USER2
-- Session: New USER2 login
-- Purpose: Open a new USER2 connection after the unlock.
-- Expected: The new session reports USER2 in the project PDB.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN USER FORMAT A16
COLUMN PDB FORMAT A18
SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;
