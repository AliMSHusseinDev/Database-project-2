-- Task F | Reporting Block
-- File: 02_Reporting_Block.sql
-- Run as: USER1
-- Purpose: Print one line for each purchase and label its size.
-- Expected: The seed data produces all three size labels.
-- Transaction: Read only.

SET SERVEROUTPUT ON
DECLARE
  size_label VARCHAR2(16);
BEGIN
  FOR sale IN (
    SELECT c.Name AS CustomerName,
           p.Name AS ProductName, p.Category, s.PurchaseDate, s.Quantity, s.Total
    FROM Purchases s JOIN Products p ON p.ProductID=s.ProductID
    JOIN Customers c ON c.CustomerID=s.CustomerID
    ORDER BY s.PurchaseID
  ) LOOP
    IF sale.Quantity >= 10 THEN
      size_label := 'BULK PURCHASE';
    ELSIF sale.Quantity >= 2 THEN
      size_label := 'REGULAR';
    ELSE
      size_label := 'SINGLE ITEM';
    END IF;
    DBMS_OUTPUT.PUT_LINE(sale.CustomerName||' | '||sale.ProductName||' | '||sale.Category||
      ' | '||TO_CHAR(sale.PurchaseDate,'YYYY-MM-DD HH24:MI:SS')||' | '||sale.Quantity||
      ' | '||TO_CHAR(sale.Total,'FM99999990.00')||' | '||size_label);
  END LOOP;
END;
/
