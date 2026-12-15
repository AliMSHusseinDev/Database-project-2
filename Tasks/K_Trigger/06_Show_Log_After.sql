-- Task K | Trigger
-- File: 06_Show_Log_After.sql
-- Run as: USER2
-- Purpose: Inspect all log rows after the update.
-- Expected: The newest pair of rows records the insert and update.
-- Transaction: Keep the same transaction open.

SET LINESIZE 180
SET PAGESIZE 80
SELECT LogID, PurchaseID, ActionType, ActionTime FROM USER1.Purchases_LOG ORDER BY LogID;
