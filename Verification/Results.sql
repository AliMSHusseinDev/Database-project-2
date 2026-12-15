-- USER1: compare the results with the seed receipts.
DECLARE
  n NUMBER;
BEGIN
  IF NVL(get_avg_purchase_total('Dairy'),-1) <> 13/3
     OR NVL(get_customer_total_spending(1),-1) <> 10.5
     OR NVL(get_best_selling_product(),'missing') <> 'Oat crackers'
     OR NVL(get_avg_purchase_total('Unused'),-1) <> 0
     OR NVL(get_customer_total_spending(5),-1) <> 0 THEN
    RAISE_APPLICATION_ERROR(-20107,'Incorrect function result.');
  END IF;
  SELECT COUNT(*) INTO n FROM v_purchases_details;
  IF n<>6 THEN RAISE_APPLICATION_ERROR(-20108,'Detail count mismatch.'); END IF;
  SELECT COUNT(*) INTO n FROM v_purchases_summary
  WHERE (category='Dairy' AND purchasecount=3 AND totalquantity=6 AND totalamount=13)
     OR (category='Drinks' AND purchasecount=1 AND totalquantity=9 AND totalamount=29.25)
     OR (category='Grains' AND purchasecount=1 AND totalquantity=2 AND totalamount=8)
     OR (category='Snacks' AND purchasecount=1 AND totalquantity=10 AND totalamount=18);
  IF n<>4 THEN RAISE_APPLICATION_ERROR(-20109,'Category summary mismatch.'); END IF;
  SELECT COUNT(*) INTO n FROM products
  WHERE stockquantity=CASE productid WHEN 1 THEN 40 WHEN 2 THEN 55 WHEN 3 THEN 24 WHEN 4 THEN 65 WHEN 5 THEN 36 END;
  IF n<>5 THEN RAISE_APPLICATION_ERROR(-20111,'Stock changed during tests.'); END IF;
END;
/
