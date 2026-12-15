-- Task B | Tables Constraints Data
-- File: 03_Insert_Products.sql
-- Run as: USER1
-- Purpose: Stock five supermarket items.
-- Expected: Five products cover four categories.
-- Transaction: Commit the initial sample rows once.

INSERT INTO Products VALUES (product_seq.NEXTVAL, 'Whole milk', 'Dairy', 2.50, 40);
INSERT INTO Products VALUES (product_seq.NEXTVAL, 'Brown rice', 'Grains', 4.00, 55);
INSERT INTO Products VALUES (product_seq.NEXTVAL, 'Orange juice', 'Drinks', 3.25, 24);
INSERT INTO Products VALUES (product_seq.NEXTVAL, 'Oat crackers', 'Snacks', 1.80, 65);
INSERT INTO Products VALUES (product_seq.NEXTVAL, 'Plain yogurt', 'Dairy', 1.50, 36);
COMMIT;
