-- Task B | Foreign key indexes
-- Run as: USER1
-- Purpose: Index the two purchase foreign keys used in joins and filters.
-- Expected: Two indexes are created; primary keys already have indexes.
-- Transaction: DDL commits. Run once during setup.
CREATE INDEX purchases_product_idx ON Purchases(ProductID);
CREATE INDEX purchases_customer_idx ON Purchases(CustomerID);
SELECT index_name, table_name FROM user_indexes
WHERE table_name = 'PURCHASES' ORDER BY index_name;
