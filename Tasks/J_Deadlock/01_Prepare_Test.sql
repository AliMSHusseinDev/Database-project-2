-- Task J | Deadlock
-- File: 01_Prepare_Test.sql
-- Run as: USER1
-- Session: A
-- Purpose: Check the seed rows and make sure each target is free.
-- Expected: The target rows are returned at once. A busy row raises a NOWAIT error.
-- Transaction: Start with fresh sessions in the demo PDB. Release the probe locks.

SET LINESIZE 180
SET PAGESIZE 80
COLUMN NAME FORMAT A27
COLUMN CUSTOMERNAME FORMAT A18
COLUMN PRODUCTNAME FORMAT A18
COLUMN CATEGORY FORMAT A12
COLUMN PHONE FORMAT A18
SET AUTOCOMMIT OFF
SELECT * FROM Purchases WHERE PurchaseID=1 FOR UPDATE NOWAIT;
SELECT * FROM Products WHERE ProductID=1 FOR UPDATE NOWAIT;
ROLLBACK;
