-- Task B | Tables Constraints Data
-- File: 01_Create_Tables.sql
-- Run as: USER1
-- Purpose: Define products, customers, purchases and their activity log.
-- Expected: Each table has a primary key. Each purchase points to one product and one customer.
-- Transaction: DDL commits. Run during initial setup.

CREATE TABLE Products (
  ProductID NUMBER CONSTRAINT products_pk PRIMARY KEY,
  Name VARCHAR2(80) NOT NULL,
  Category VARCHAR2(40) NOT NULL,
  Price NUMBER(10,2) NOT NULL CONSTRAINT products_price_ck CHECK (Price > 0),
  StockQuantity NUMBER NOT NULL CONSTRAINT products_stock_ck
    CHECK (StockQuantity >= 0 AND StockQuantity = TRUNC(StockQuantity))
);
CREATE TABLE Customers (
  CustomerID NUMBER CONSTRAINT customers_pk PRIMARY KEY,
  Name VARCHAR2(80) NOT NULL,
  Phone VARCHAR2(24) NOT NULL CONSTRAINT customers_phone_uq UNIQUE
);
CREATE TABLE Purchases (
  PurchaseID NUMBER CONSTRAINT purchases_pk PRIMARY KEY,
  ProductID NUMBER NOT NULL CONSTRAINT purchases_product_fk REFERENCES Products(ProductID),
  CustomerID NUMBER NOT NULL CONSTRAINT purchases_customer_fk REFERENCES Customers(CustomerID),
  PurchaseDate DATE NOT NULL,
  Quantity NUMBER NOT NULL CONSTRAINT purchases_qty_ck CHECK (Quantity > 0 AND Quantity = TRUNC(Quantity)),
  Total NUMBER(10,2) NOT NULL CONSTRAINT purchases_total_ck CHECK (Total > 0)
);
CREATE TABLE Purchases_LOG (
  LogID NUMBER CONSTRAINT purchases_log_pk PRIMARY KEY,
  PurchaseID NUMBER NOT NULL,
  ActionType VARCHAR2(6) NOT NULL CONSTRAINT purchases_log_action_ck CHECK (ActionType IN ('INSERT','UPDATE')),
  ActionTime TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);
