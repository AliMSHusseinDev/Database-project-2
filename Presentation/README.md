# Supermarket POS · A–K

افتح Worksheet جديدة على الاتصال المكتوب، اقفل Auto Commit، والصق الكود واضغط F5. اقرأ النتيجة في Script Output. استخدم قاعدة المشروع الجاهزة على XEPDB1 أو FREEPDB1. الأرقام تخص البيانات الأصلية.

استخدم جلسات مخصصة للعرض من غير شغل معلّق. في I و J انسخ كل خطوة لوحدها. لو وقفت في النص، اعمل ROLLBACK في الجلسة اللي ماسكة الصف ثم التانية بعد ما تفك. أرقام الجلسات والتسلسلات بتتغير، حتى بعد التراجع.

## A · Users, Roles & Privileges

اعرض الدور وصلاحيات النظام وصلاحيات الجداول من قاموس البيانات.

### POS_DBA

```sql
-- POS_DBA | Role, system privileges and object privileges
SET LINESIZE 160
SET PAGESIZE 50
COLUMN grantee FORMAT A15
COLUMN permission FORMAT A44
COLUMN admin_option FORMAT A12
COLUMN grantable FORMAT A10

SELECT grantee, 'ROLE' AS kind, granted_role AS permission,
       admin_option, NULL AS grantable
FROM dba_role_privs
WHERE grantee = 'MANAGER_USER'
UNION ALL
SELECT grantee, 'SYSTEM', privilege, admin_option, NULL
FROM dba_sys_privs
WHERE grantee IN ('MANAGER_ROLE', 'USER1', 'USER2')
UNION ALL
SELECT grantee, 'OBJECT', privilege || ' ON ' || owner || '.' || table_name,
       NULL, grantable
FROM dba_tab_privs
WHERE grantee IN ('MANAGER_ROLE', 'USER2')
ORDER BY 1, 2, 3;
```

**النتيجة** — عند USER1 شوف CREATE SESSION وعمود ADMIN_OPTION = YES. عند USER2 شوف SELECT ON USER1.PRODUCTS وعمود GRANTABLE = YES.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/A_Users_Roles_Privileges) · `05,06,07`

## B · Tables, Constraints & Data

الاستعلام بيجمع القيود وأسماء الـ sequences وبيانات المنتجات والعملاء في نتيجة واحدة.

### POS_USER1

```sql
-- POS_USER1 | P = primary key, R = foreign key, C = check, U = unique
SET LINESIZE 150
SET PAGESIZE 50
COLUMN source_name FORMAT A16
COLUMN kind FORMAT A10
COLUMN item FORMAT A28
COLUMN details FORMAT A60

SELECT table_name AS source_name, constraint_type AS kind,
       constraint_name AS item, NVL(search_condition_vc, r_constraint_name) AS details
FROM user_constraints
WHERE generated = 'USER NAME'
UNION ALL
SELECT 'SEQUENCES', 'ID', sequence_name, NULL FROM user_sequences
UNION ALL
SELECT 'PRODUCTS', 'DATA', name, category FROM products
UNION ALL
SELECT 'CUSTOMERS', 'DATA', name, phone FROM customers
ORDER BY 1, 2, 3;
```

**النتيجة** — P مفتاح أساسي، R مفتاح خارجي، C شرط، U قيمة فريدة. ورّيها جدول PURCHASES_LOG، والأربع sequences، وخمس منتجات وخمس عملاء.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/B_Tables_Constraints_Data) · `01,02,07,08`

## C · ALTER USER & Session Info

شغّل البلوك كله مرة واحدة في جلسة مدير جديدة. الأمرين بيقفلوا USER2 ويفتحوه فورًا. أوامر ALTER USER بتعمل commit تلقائي.

### POS_MANAGER

```sql
-- POS_MANAGER | Run both statements together in a clean session.
COLUMN username FORMAT A16
ALTER USER user2 ACCOUNT LOCK;
ALTER USER user2 ACCOUNT UNLOCK;

SELECT username, sid, serial#
FROM v$session
WHERE sid = SYS_CONTEXT('USERENV', 'SID');
```

**النتيجة** — هتشوف MANAGER_USER ورقم SID و SERIAL# لنفس الجلسة. لو وقفت بعد أول أمر، نفّذ ALTER USER user2 ACCOUNT UNLOCK; من المدير قبل ما تكمل.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/C_Alter_User_Session) · `02,04,06`

## D · Three Functions

ثلاث دوال في SELECT واحد من DUAL. المتوسط لفئة Dairy، والإجمالي للعميل رقم 1، وأكتر منتج اتباع بالكمية.

### POS_USER1

```sql
-- POS_USER1 | Three functions, one row
COLUMN best_seller FORMAT A22
SELECT ROUND(get_avg_purchase_total('Dairy'), 2) AS dairy_average,
       get_customer_total_spending(1) AS customer_1_total,
       get_best_selling_product() AS best_seller
FROM dual;
```

**النتيجة** — بالترتيب 4.33 و 10.50 و Oat crackers. المتوسط معروض لأقرب قرش.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/D_Functions) · `01,02,03,05`

## E · REGISTER_PURCHASE

جرّب شراء وحدة واحدة، وبعدها أربع طلبات مرفوضة. افتح كود الإجراء تحت لو المعيدة طلبت تشوف RAISE_APPLICATION_ERROR.

### POS_USER2

```sql
-- POS_USER2 | One sale and four expected errors
SET SERVEROUTPUT ON
DECLARE
  stock NUMBER;
  PROCEDURE try_sale(product_id NUMBER, customer_id NUMBER, qty NUMBER) IS
  BEGIN
    user1.register_purchase(product_id, customer_id, qty);
    DBMS_OUTPUT.PUT_LINE('Sale accepted');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE NOT BETWEEN -20004 AND -20001 THEN RAISE; END IF;
      DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;
BEGIN
  SAVEPOINT demo_e;
  SELECT stockquantity INTO stock FROM user1.products WHERE productid = 1;
  DBMS_OUTPUT.PUT_LINE('Stock before = ' || stock);
  try_sale(1, 1, 1);
  SELECT stockquantity INTO stock FROM user1.products WHERE productid = 1;
  DBMS_OUTPUT.PUT_LINE('Stock after = ' || stock);
  try_sale(1, 1, stock + 1);  -- Insufficient stock
  try_sale(-1, 1, 1);         -- Unknown product
  try_sale(1, -1, 1);         -- Unknown customer
  try_sale(1, 1, 0);          -- Invalid quantity
  ROLLBACK TO demo_e;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO demo_e;
    RAISE;
END;
/
```

**النتيجة** — المخزون 40 ثم 39. الأخطاء المتوقعة بالترتيب هي 20001 للمخزون، 20002 للمنتج، 20003 للعميل، 20004 للكمية. البلوك بيرجع التغييرات.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/E_Stored_Procedure) · `01,03,04`

## F · Cursor FOR LOOP

اعرض الست مشتريات واشرح إن IF بيبدأ من 10 وحدات، و ELSIF من وحدتين، و ELSE لوحدة واحدة.

### POS_USER1

```sql
-- POS_USER1 | One line per purchase
SET SERVEROUTPUT ON
DECLARE
  label_text VARCHAR2(16);
BEGIN
  FOR r IN (
    SELECT c.name AS customer, p.name AS product, p.category,
           s.purchasedate, s.quantity, s.total
    FROM purchases s
    JOIN customers c ON c.customerid = s.customerid
    JOIN products p ON p.productid = s.productid
    ORDER BY s.purchaseid
  ) LOOP
    IF r.quantity >= 10 THEN
      label_text := 'BULK PURCHASE';
    ELSIF r.quantity >= 2 THEN
      label_text := 'REGULAR';
    ELSE
      label_text := 'SINGLE ITEM';
    END IF;

    DBMS_OUTPUT.PUT_LINE(r.customer || ' | ' || r.product || ' | ' ||
      r.category || ' | ' || TO_CHAR(r.purchasedate, 'YYYY-MM-DD HH24:MI') ||
      ' | ' || r.quantity || ' | ' || r.total || ' | ' || label_text);
  END LOOP;
END;
/
```

**النتيجة** — سطر واحد SINGLE ITEM وأربع سطور REGULAR وسطر واحد BULK PURCHASE.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/F_Reporting_Block) · `02`

## G · Customer Spending

رتّب العملاء حسب إجمالي الإنفاق. LEFT JOIN بيخلّي العميل اللي ما اشتراش يظهر برضه.

### POS_USER1

```sql
-- POS_USER1 | Include customers with no purchases
COLUMN name FORMAT A22
SELECT c.customerid, c.name, COUNT(s.purchaseid) AS purchases,
       NVL(SUM(s.total), 0) AS spending
FROM customers c
LEFT JOIN purchases s ON s.customerid = c.customerid
GROUP BY c.customerid, c.name
ORDER BY spending DESC, c.customerid;
```

**النتيجة** — Omar Sami الأول بعمليتين وإجمالي 32.25. آخر واحد Tariq Ali من غير مشتريات.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/G_SQL_Query) · `02`

## H · Details & Summary Views

شغّل الاستعلامين مع بعض. الأول بيعرض كل عملية، والتاني بيجمع المبيعات حسب الفئة.

### POS_USER1

```sql
-- POS_USER1 | One result for each view
SET LINESIZE 180
COLUMN customername FORMAT A18
COLUMN productname FORMAT A18
COLUMN category FORMAT A12

SELECT * FROM v_purchases_details ORDER BY purchaseid;
SELECT * FROM v_purchases_summary ORDER BY category;
```

**النتيجة** — 6 صفوف تفاصيل و4 فئات. صف Dairy فيه 3 عمليات و6 وحدات وإجمالي 13.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/H_Views) · `01,02,04,05`

## I · Blocking

افتح 3 جلسات منفصلة على نفس الـ PDB. انسخ كل خطوة في حسابها وشغّلها بـ F5. ارجع لنفس الشيت كل مرة.

### 1 · POS_USER1

اقفل صف عملية الشراء رقم 1 وسيب الجلسة مفتوحة.

```sql
SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_I_A', NULL)
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;
```

### 2 · POS_USER2

نفّذ التحديث وسيبه مستني. انتقل فورًا لشيت المدير.

```sql
SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_I_B', NULL)
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;
```

### 3 · POS_MANAGER

اعرض الجلستين أثناء الانتظار وخد لقطة للنتيجة.

```sql
SET LINESIZE 160
COLUMN username FORMAT A12
COLUMN lock_role FORMAT A9
COLUMN event FORMAT A32
SELECT CASE WHEN s.sid = w.sid THEN 'WAITER' ELSE 'BLOCKER' END AS lock_role,
       s.username, s.sid, s.serial#, s.event, s.blocking_session
FROM v$session w JOIN v$session s
  ON s.sid = w.sid OR s.sid = w.blocking_session
WHERE w.module = 'POS_I_B' AND w.blocking_session_status = 'VALID'
  AND s.module IN ('POS_I_A', 'POS_I_B')
ORDER BY lock_role;
```

### 4 · POS_USER1

فك القفل من شيت USER1.

```sql
ROLLBACK;
```

### 5 · POS_USER2

استنى ظهور 1 row updated عند USER2، وبعدها نفّذ الخطوة.

```sql
ROLLBACK;
```

### 6 · POS_MANAGER

اتأكد من انتهاء المعاملتين.

```sql
SELECT username, sid, serial#,
       CASE WHEN taddr IS NULL THEN 'FINISHED' ELSE 'OPEN' END AS state
FROM v$session WHERE module IN ('POS_I_A', 'POS_I_B');
```

**النتيجة** — قبل فك القفل ورّيها BLOCKER و WAITER وأرقام SID و SERIAL# وحدث enq: TX - row lock contention. بعد الخطوة الأخيرة لازم تشوف FINISHED مرتين.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/I_Blocking) · `02,03,04,05,06,07`

## J · Deadlock

خلّص I الأول. استخدم نفس شيت USER1 ونفس شيت USER2 طول التجربة. استنى رسالة Oracle قبل تنفيذ أي ROLLBACK.

### 1 · POS_USER1

امسك صف رقم 1 في PURCHASES.

```sql
SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_J_A', NULL)
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;
```

### 2 · POS_USER2

امسك صف رقم 1 في PRODUCTS.

```sql
SET AUTOCOMMIT OFF
EXEC DBMS_APPLICATION_INFO.SET_MODULE('POS_J_B', NULL)
UPDATE user1.products SET stockquantity = stockquantity WHERE productid = 1;
```

### 3 · POS_USER1

اطلب صف المنتج وسيب الشيت مستني.

```sql
UPDATE user1.products SET stockquantity = stockquantity WHERE productid = 1;
```

### 4 · POS_USER2

اطلب صف عملية الشراء. راقب الجلستين لحد ظهور ORA-00060.

```sql
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;
```

### 5 · جلسة الخطأ

نفّذ هنا في الشيت اللي ظهر فيه الخطأ الأول، سواء USER1 أو USER2.

```sql
ROLLBACK;
```

### 6 · الجلسة التانية

استنى التحديث يخلص في الشيت التاني، وبعدها نفّذ فيه نفس الأمر.

```sql
ROLLBACK;
```

### 7 · POS_MANAGER

من المدير اتأكد إن الجلستين خلصوا.

```sql
COLUMN username FORMAT A12
SELECT username, sid, serial#,
       CASE WHEN taddr IS NULL THEN 'FINISHED' ELSE 'OPEN' END AS state
FROM v$session WHERE module IN ('POS_J_A', 'POS_J_B');
```

**النتيجة** — ورّيها ORA-00060 في أي جلسة من الاتنين. اعمل ROLLBACK فيها الأول لأن Oracle بيلغي الأمر اللي فشل بس. بعدها ارجع للجلسة التانية.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/J_Deadlock) · `02,03,04,05,06A,06B,07`

## K · Trigger & Log Table

أضف عملية مؤقتة وعدّل تاريخها، واعرض سجلاتها بس. التريجر بيشتغل تلقائيًا بعد كل صف.

### POS_USER2

```sql
-- POS_USER2 | Follow just the new sale
SET SERVEROUTPUT ON
DECLARE
  sale_id NUMBER;
BEGIN
  SAVEPOINT demo_k;
  FOR t IN (SELECT trigger_type, triggering_event FROM all_triggers
            WHERE owner = 'USER1' AND trigger_name = 'PURCHASES_AUDIT') LOOP
    DBMS_OUTPUT.PUT_LINE(t.trigger_type || ' | ' || t.triggering_event);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Log ID | Sale ID | Action | Time');
  sale_id := user1.purchase_seq.NEXTVAL;

  INSERT INTO user1.purchases
    (purchaseid, productid, customerid, purchasedate, quantity, total)
  SELECT sale_id, productid, 1, SYSDATE, 2, 2 * price
  FROM user1.products WHERE productid = 2;

  UPDATE user1.purchases SET purchasedate = purchasedate + 1
  WHERE purchaseid = sale_id;

  FOR r IN (SELECT * FROM user1.purchases_log
            WHERE purchaseid = sale_id ORDER BY logid) LOOP
    DBMS_OUTPUT.PUT_LINE(r.logid || ' | ' || r.purchaseid || ' | ' ||
      r.actiontype || ' | ' || TO_CHAR(r.actiontime, 'YYYY-MM-DD HH24:MI:SS.FF3'));
  END LOOP;
  ROLLBACK TO demo_k;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO demo_k;
    RAISE;
END;
/
```

**النتيجة** — هتشوف AFTER EACH ROW و INSERT OR UPDATE، وبعدهم سطر INSERT وسطر UPDATE بنفس رقم العملية. التغييرات بتتراجع بعد الطباعة.

[الملفات الأصلية](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/K_Trigger) · `01,03,05,07`
