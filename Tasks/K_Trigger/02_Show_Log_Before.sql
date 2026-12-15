-- Task K | Trigger
-- File: 02_Show_Log_Before.sql
-- Run as: USER2
-- Purpose: Read existing audit rows before the test.
-- Expected: The initial purchases each have an INSERT entry.
-- Transaction: Read only.

SET LINESIZE 180
SET PAGESIZE 80
SELECT LogID, PurchaseID, ActionType, ActionTime FROM USER1.Purchases_LOG ORDER BY LogID;
