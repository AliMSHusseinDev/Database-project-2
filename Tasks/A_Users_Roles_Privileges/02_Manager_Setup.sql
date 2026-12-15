-- Task A | Users Roles Privileges
-- File: 02_Manager_Setup.sql
-- Run as: MANAGER_USER
-- Purpose: Create the owner and data-entry accounts.
-- Expected: USER1 can build schema objects and pass login rights to USER2.
-- Transaction: DDL commits. Both new users inherit the PDB default permanent tablespace.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN USER FORMAT A16
SET VERIFY OFF
SET ECHO OFF
ACCEPT owner_pw CHAR PROMPT 'Choose USER1 password: ' HIDE
ACCEPT entry_pw CHAR PROMPT 'Choose USER2 password: ' HIDE
CREATE USER user1 IDENTIFIED BY "&owner_pw";
CREATE USER user2 IDENTIFIED BY "&entry_pw";
GRANT CREATE SESSION TO user1 WITH ADMIN OPTION;
GRANT CREATE TABLE, CREATE SEQUENCE, CREATE VIEW, CREATE PROCEDURE, CREATE TRIGGER TO user1;
COLUMN pos_tablespace NEW_VALUE pos_ts NOPRINT
SELECT property_value AS pos_tablespace FROM database_properties
WHERE property_name = 'DEFAULT_PERMANENT_TABLESPACE';
ALTER USER user1 QUOTA UNLIMITED ON "&pos_ts";
