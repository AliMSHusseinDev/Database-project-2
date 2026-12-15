-- Task J | Deadlock
-- File: 04_User1_Request_Product.sql
-- Run as: USER1
-- Session: A
-- Purpose: Request the product row held by B.
-- Expected: A waits for B to release the product.
-- Transaction: Keep this transaction open. Do not commit or roll back yet.

SET AUTOCOMMIT OFF
UPDATE USER1.Products SET StockQuantity=StockQuantity WHERE ProductID=1;
