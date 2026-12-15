-- Task J | Deadlock
-- File: 05_User2_Request_Purchase.sql
-- Run as: USER2
-- Session: B
-- Purpose: Request the purchase row held by A.
-- Expected: One session receives ORA-00060. Its earlier lock still exists.
-- Transaction: Keep Auto Commit off. After the error, roll back the victim first, then the other session.

SET AUTOCOMMIT OFF
UPDATE USER1.Purchases SET PurchaseDate=PurchaseDate WHERE PurchaseID=1;
