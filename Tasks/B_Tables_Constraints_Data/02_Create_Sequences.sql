-- Task B | Tables Constraints Data
-- File: 02_Create_Sequences.sql
-- Run as: USER1
-- Purpose: Generate a separate series of IDs for each table.
-- Expected: Four sequences start at 1. A rollback or restart can leave a gap.
-- Transaction: DDL commits. Run during initial setup.

CREATE SEQUENCE product_seq START WITH 1 CACHE 20;
CREATE SEQUENCE customer_seq START WITH 1 CACHE 20;
CREATE SEQUENCE purchase_seq START WITH 1 CACHE 20;
CREATE SEQUENCE log_seq START WITH 1 CACHE 20;
