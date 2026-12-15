-- Task B | Tables Constraints Data
-- File: 04_Insert_Customers.sql
-- Run as: USER1
-- Purpose: Add five customers with distinct phone numbers.
-- Expected: The last customer has no seeded purchases.
-- Transaction: Commit the initial sample rows once.

INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Maya Noor', '01000000001');
INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Omar Sami', '01000000002');
INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Lina Adel', '01000000003');
INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Nora Zaki', '01000000004');
INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Tariq Ali', '01000000005');
COMMIT;
