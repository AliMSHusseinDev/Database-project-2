# Supermarket POS · A–K

افتح Worksheet جديدة لكل حساب مطلوب على قاعدة المشروع الجاهزة XEPDB1 أو FREEPDB1. اقفل Auto Commit، انسخ كود التاسك كله واضغط F5. اقرأ النتيجة في Script Output. الأرقام هنا من بيانات المشروع الأصلية. أرقام الجلسات والتسلسلات والتوقيتات بتتغير مع كل تجربة.

نفّذ I و J خطوة بخطوة في جلسات مستقلة. استخدم جلسات مخصصة للعرض لأن ROLLBACK بيلغي كل شغل الجلسة اللي لسه ما اتحفظش. في C أوامر ALTER USER بتعمل COMMIT تلقائي. لو وقفت في نص تجربة الأقفال، اعمل ROLLBACK في الجلسة اللي ماسكة الصف وبعدها في التانية أول ما تخلص.

أسطر COLUMN و SET LINESIZE و SET PAGESIZE بتظبط شكل النتيجة بس. أرقام الصفحات حسب ترتيب ملف DB2_ALL_Sections.pdf. استخدمنا USER_CONSTRAINTS و USER_SEQUENCES في B و ALL_SOURCE في E و ALL_TRIGGERS في K لإظهار دليل من قاعدة البيانات. أمثلة السكاشن هنا مطبّقة على جداول المشروع.

## Cover sheet · دليل العرض

| Task | Run as | الدليل في العرض |
| --- | --- | --- |
| [A · Users, Roles & Privileges](#task-a) | `POS_DBA` | ورّيها MANAGER_ROLE وصفّين في قاموس البيانات. USER1 عنده ADMIN_OPTION = YES على CREATE SESSION و USER2 عنده GRANTABLE = YES على قراءة PRODUCTS. |
| [B · Tables, Constraints & Data](#task-b) | `POS_USER1` | ٤ جداول و٤ sequences. شاور على P و R و C، وبعدها ٥ منتجات و٥ عملاء و٦ مشتريات وجدول PURCHASES_LOG. |
| [C · ALTER USER + Session Info](#task-c) | `POS_MANAGER` | نفّذ LOCK و UNLOCK مع بعض على USER2. شاور على MANAGER_USER ورقمي SID و SERIAL# في نفس الجلسة. |
| [D · Functions (3)](#task-d) | `POS_USER1` | استعلام واحد من DUAL بيرجع متوسط 4.33 وإجمالي 10.50 والمنتج Oat crackers. |
| [E · Stored Procedure](#task-e) | `POS_USER2` | ورّيها RAISE_APPLICATION_ERROR والبيع الناجح. المخزون 40 ثم 39 ثم 40. أخطاء ORA-20001 لحد ORA-20004 مقصودة. |
| [F · Report Block](#task-f) | `POS_USER1` | شاور على FOR و JOIN و IF و ELSIF. الست سطور فيهم حالة SINGLE ITEM وأربع REGULAR وواحدة BULK PURCHASE. |
| [G · Additional SQL Query](#task-g) | `POS_USER1` | ربط العملاء بالمشتريات. Omar Sami الأول بإجمالي 32.25 و Tariq Ali ظاهر بصفر بسبب LEFT JOIN. |
| [H · Views (2)](#task-h) | `POS_USER1` | اعرض V_PURCHASES_DETAILS ثم V_PURCHASES_SUMMARY. ٦ عمليات و٤ فئات. إجمالي Dairy يساوي 13. |
| [I · Blocking Demonstration](#task-i) | `POS_USER1 · POS_USER2 · POS_MANAGER` | وقت الانتظار ورّيها من المدير SID و SERIAL# لكل جلسة. USER2 مستني USER1. بعد أول ROLLBACK تحديث USER2 هيكمل. اتراجع عنه كمان. |
| [J · Deadlock Demonstration](#task-j) | `POS_USER1 · POS_USER2 · POS_MANAGER` | ابدأ بـ PURCHASES عند USER1 و PRODUCTS عند USER2، وبعدين اعكس الطلبين. ورّيها ORA-00060، وبعدها اعمل ROLLBACK في الجلستين. |
| [K · Trigger & Log Table](#task-k) | `POS_USER2` | التريجر AFTER INSERT OR UPDATE شغّال على PURCHASES. ورّيها سطر INSERT وسطر UPDATE لنفس PURCHASEID. |

<a id="task-a"></a>

## A · Users, Roles & Privileges

DB2_ALL_Sections.pdf · pp. 54–56, 66, 78–80

شغّل الأربع استعلامات مع بعض. كل نتيجة بتجاوب على سؤال واحد عن الحسابات والصلاحيات.

### POS_DBA

```sql
-- Task A | Users, Roles and Privileges
-- Run as: SYS AS SYSDBA (POS_DBA)
-- Purpose: Show the three project accounts.
SET LINESIZE 175
SET PAGESIZE 50
COLUMN username FORMAT A14
COLUMN account_status FORMAT A16
COLUMN grantee FORMAT A14
COLUMN granted_role FORMAT A15
COLUMN privilege FORMAT A23
COLUMN admin_option FORMAT A12
COLUMN owner FORMAT A8
COLUMN grantor FORMAT A10
COLUMN table_name FORMAT A19
COLUMN grantable FORMAT A10
SELECT username, account_status
FROM dba_users
WHERE username IN ('MANAGER_USER', 'USER1', 'USER2');

-- Task A | Users, Roles and Privileges
-- Run as: SYS AS SYSDBA (POS_DBA)
-- Purpose: Show the role given to the manager.
SELECT grantee, granted_role, admin_option
FROM dba_role_privs
WHERE grantee = 'MANAGER_USER';

-- Task A | Users, Roles and Privileges
-- Run as: SYS AS SYSDBA (POS_DBA)
-- Purpose: Check system privileges and ADMIN OPTION.
SELECT grantee, privilege, admin_option
FROM dba_sys_privs
WHERE grantee IN ('MANAGER_ROLE', 'MANAGER_USER', 'USER1', 'USER2')
ORDER BY grantee, privilege;

-- Task A | Users, Roles and Privileges
-- Run as: SYS AS SYSDBA (POS_DBA)
-- Purpose: Check object privileges and GRANT OPTION.
SELECT grantee, owner, table_name, privilege, grantable, grantor
FROM dba_tab_privs
WHERE grantee IN ('MANAGER_ROLE', 'USER2')
ORDER BY grantee, table_name, privilege;

-- GRANTOR gave the privilege to GRANTEE. OWNER owns the object.
-- ADMIN_OPTION = YES lets USER1 grant CREATE SESSION to another user.
-- GRANTABLE = YES lets USER2 grant SELECT on USER1.PRODUCTS to others.
-- NO means this grant does not include the right to pass it on.
```

**ورّي المعيدة إيه؟** ورّيها إن MANAGER_USER واخد MANAGER_ROLE، وإن USER1 يقدر يدي صلاحية الدخول، وUSER2 يقدر يدي صلاحية قراءة المنتجات.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `ACCOUNT_STATUS` | OPEN معناه إن الحساب مفتوح. الدخول نفسه محتاج صلاحية CREATE SESSION. |
| `GRANTOR` | اللي منح الصلاحية. في صف PRODUCTS هتلاقي USER1 هو اللي منح الصلاحية لـ USER2. |
| `GRANTEE` | المستخدم أو الدور اللي استلم الصلاحية. في صف قراءة المنتجات المستلم هو USER2. |
| `GRANTED_ROLE` | اسم مجموعة الصلاحيات اللي اتمنحت للمستخدم. المدير واخد MANAGER_ROLE. قيمة NO تحت ADMIN_OPTION معناها إن المنحة دي ما بتديهوش حق يمنح الدور لغيره. |
| `PRIVILEGE` | الفعل المسموح به. CREATE SESSION بيسمح بالدخول، و SELECT بيسمح بقراءة البيانات. |
| `ADMIN_OPTION` | لو YES، المستلم يقدر يمنح نفس صلاحية النظام أو الدور لغيره. مثالنا USER1 يقدر يمنح CREATE SESSION لمستخدم تاني. |
| `OWNER / TABLE_NAME` | صاحب الكائن واسمه. USER1 هو صاحب PRODUCTS. العمود TABLE_NAME ممكن يعرض كمان اسم إجراء أو sequence. |
| `GRANTABLE` | لو YES، المستلم يقدر يمنح نفس الصلاحية على نفس الكائن. USER2 يقدر يدي SELECT على USER1.PRODUCTS. |
| `NO` | المستخدم عنده الصلاحية المكتوبة في الصف، لكن المنحة دي ما بتسمحلوش ينقلها لحد تاني. مثالها UPDATE على PRODUCTS عند USER2. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/A_Users_Roles_Privileges) · `01,02,03,04,05,06,07`

<a id="task-b"></a>

## B · Tables, Constraints & Data

DB2_ALL_Sections.pdf · pp. 2–3, 36, 41, 98–99

اعرض أسماء الجداول، القيود، مولّدات الأرقام والبيانات. استخدمنا استعلام منفصل لكل نتيجة عشان تتقري بسهولة.

### POS_USER1

```sql
-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: List the tables owned by USER1.
SET LINESIZE 175
SET PAGESIZE 50
COLUMN table_name FORMAT A15
COLUMN constraint_type FORMAT A15
COLUMN constraint_name FORMAT A26
COLUMN r_constraint_name FORMAT A18
COLUMN search_condition_vc FORMAT A62
COLUMN sequence_name FORMAT A19
COLUMN name FORMAT A16
COLUMN category FORMAT A10
COLUMN phone FORMAT A14
COLUMN actiontype FORMAT A10
COLUMN actiontime FORMAT A32
SELECT table_name FROM user_tables;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show the primary keys, foreign keys and checks.
SELECT table_name, constraint_type, constraint_name,
       r_constraint_name, search_condition_vc, status
FROM user_constraints
WHERE generated = 'USER NAME'
ORDER BY table_name, constraint_type;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show the four ID sequences.
SELECT sequence_name FROM user_sequences;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show reference products and stock.
SELECT * FROM products ORDER BY productid;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show reference customers.
SELECT * FROM customers ORDER BY customerid;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show the six purchases entered by USER2.
SELECT * FROM purchases ORDER BY purchaseid;

-- Task B | Tables, Constraints and Data
-- Run as: USER1 (POS_USER1)
-- Purpose: Show the log table and its four columns.
SELECT * FROM purchases_log ORDER BY logid;

-- P = primary key, R = foreign key, C = check, U = unique.
-- R_CONSTRAINT_NAME is the referenced key. SEARCH_CONDITION_VC is the check.
-- ENABLED means Oracle enforces the rule. Each sequence generates IDs.
```

**ورّي المعيدة إيه؟** ٤ جداول منها PURCHASES_LOG، و٤ sequences، و٥ منتجات، و٥ عملاء، و٦ عمليات شراء و٦ سجلات قبل التجارب.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `P / Primary Key` | رقم مميز لكل صف. مثالها PURCHASEID في PURCHASES. |
| `R / Foreign Key` | بيربط العملية بمنتج وعميل موجودين. R_CONSTRAINT_NAME بيعرض اسم المفتاح اللي الربط رايح له. |
| `C / Check` | شرط على القيمة. SEARCH_CONDITION_VC بيعرض نصه، زي Price > 0. |
| `U / Unique` | القيمة ما تتكررش، زي رقم تليفون العميل. |
| `ENABLED` | Oracle بيطبّق القيد. الاستعلام بيعرض القيود اللي سمّيناها، فمش بيعرض كل قيود NOT NULL اللي Oracle سمّاها تلقائي. |
| `SEQUENCE` | بتطلع رقم جديد للصف. PURCHASE_SEQ لعملية الشراء، و LOG_SEQ لسجل التغيير. |
| `PURCHASES_LOG` | كل صف حدث واحد. طابق PURCHASEID مع رقم العملية في PURCHASES. عند البداية فيه ٦ عمليات و٦ سجلات INSERT. لو عملت UPDATE بيظهر سجل جديد لنفس العملية. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/B_Tables_Constraints_Data) · `01,02,03,04,05,06,07,08`

<a id="task-c"></a>

## C · ALTER USER & Session Info

DB2_ALL_Sections.pdf · pp. 59, 76, 190

شغّل الكود كامل من جلسة مدير جديدة. اقفل حساب USER2 وافتحه فورًا واعرض بيانات نفس جلسة المدير.

### POS_MANAGER

```sql
-- Task C | ALTER USER and Session Info
-- Run as: MANAGER_USER (POS_MANAGER)
-- Purpose: Lock USER2 and immediately unlock it. Run both lines together.
COLUMN username FORMAT A14
PROMPT Lock USER2
ALTER USER user2 ACCOUNT LOCK;
PROMPT Unlock USER2
ALTER USER user2 ACCOUNT UNLOCK;

-- Task C | ALTER USER and Session Info
-- Run as: MANAGER_USER (POS_MANAGER)
-- Purpose: Identify this same manager session.
SELECT username, sid, serial#
FROM v$session
WHERE sid = SYS_CONTEXT('USERENV', 'SID');

-- SID is the session number. SERIAL# distinguishes reused SIDs.
-- ALTER USER commits. Run this task in a clean manager session.
```

**ورّي المعيدة إيه؟** هتشوف User altered مرتين وبعدها MANAGER_USER. لو وقفت بعد القفل، نفّذ ALTER USER user2 ACCOUNT UNLOCK; من المدير قبل ما تكمّل.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `USERNAME` | المستخدم اللي شغّل الأمر هو MANAGER_USER. الحساب اللي اتعدّل هو USER2. |
| `SID` | رقم الجلسة الحالية. SYS_CONTEXT بيجيب الرقم عشان نعرض الجلسة دي بس. |
| `SERIAL#` | رقم بيفرّق بين جلستين استخدموا نفس SID في أوقات مختلفة. عشان كده بنقرأ الرقمين مع بعض. |
| `LOCK / UNLOCK` | القفل يمنع تسجيل دخول جديد. فتح الحساب بيسمح بالدخول تاني. الخطوتين بيعملوا COMMIT تلقائي. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/C_Alter_User_Session) · `02,04,06`

<a id="task-d"></a>

## D · Three Functions

DB2_ALL_Sections.pdf · pp. 124–126, 129–131

نفّذ الدوال التلاتة في SELECT واحد من DUAL.

### POS_USER1

```sql
-- Task D | Functions
-- Run as: USER1 (POS_USER1)
-- Purpose: Test all three functions in one row.
COLUMN best_seller FORMAT A18
SELECT ROUND(get_avg_purchase_total('Dairy'), 2) AS dairy_average,
       get_customer_total_spending(1) AS customer_total,
       get_best_selling_product() AS best_seller
FROM dual;

-- DUAL gives one row. ROUND displays the average to two decimal places.
-- The best seller is ranked by units sold.
```

**ورّي المعيدة إيه؟** النتيجة صف واحد فيه 4.33 و 10.50 و Oat crackers.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `DUAL` | جدول فيه صف واحد. مناسب لتجربة الدوال من غير ما نكرر النتيجة على كل صف في المبيعات. |
| `DAIRY_AVERAGE` | متوسط قيمة عملية الشراء لفئة Dairy. إجمالي 13 على 3 عمليات. ROUND بيقرّب الناتج لمنزلتين. |
| `CUSTOMER_TOTAL` | مجموع مشتريات العميل رقم 1. لو Oracle عرض 10.5 فهي نفس قيمة 10.50. |
| `BEST_SELLER` | المنتج اللي اتباع منه أكبر عدد وحدات. Oat crackers باع 10 وحدات. عند التعادل الدالة بتختار أصغر ProductID. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/D_Functions) · `01,02,03,05`

<a id="task-e"></a>

## E · REGISTER_PURCHASE

DB2_ALL_Sections.pdf · pp. 118, 145–148, 154, 172, 190

ترتيب المدخلات هو رقم المنتج، رقم العميل، الكمية. شغّل بـ F5 وشوف المخزون قبل وبعد. بعد التراجع، بنختبر كل سبب للرفض لوحده.

### POS_USER2

```sql
-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Show the actual error messages in the stored procedure.
SET LINESIZE 145
COLUMN text FORMAT A90
SELECT line, text
FROM all_source
WHERE owner = 'USER1' AND name = 'REGISTER_PURCHASE'
  AND text LIKE '%RAISE_APPLICATION_ERROR%'
ORDER BY line;

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Read the stock before the sale.
SET AUTOCOMMIT OFF
SELECT stockquantity FROM user1.products WHERE productid = 1;

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Sell one unit to customer 1.
EXEC user1.register_purchase(1, 1, 1)

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Show the new sale first. Check its quantity and total.
SELECT * FROM user1.purchases ORDER BY purchaseid DESC;

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Check the new stock, then undo the test sale.
SELECT stockquantity FROM user1.products WHERE productid = 1;
ROLLBACK;

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Ask for more than the available stock. Expect ORA-20001.
DECLARE
  stock NUMBER;
BEGIN
  SELECT stockquantity INTO stock FROM user1.products WHERE productid = 1;
  user1.register_purchase(1, 1, stock + 1);
END;
/

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Try an unknown product. Expect ORA-20002.
EXEC user1.register_purchase(-1, 1, 1)

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Try an unknown customer. Expect ORA-20003.
EXEC user1.register_purchase(1, -1, 1)

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Try zero units. Expect ORA-20004.
EXEC user1.register_purchase(1, 1, 0)

-- Task E | Stored Procedure
-- Run as: USER2 (POS_USER2)
-- Purpose: Confirm the original stock after the tests.
ROLLBACK;
SELECT stockquantity FROM user1.products WHERE productid = 1;

-- Arguments are product ID, customer ID and quantity, in that order.
-- RAISE_APPLICATION_ERROR rejects each invalid sale. These four errors are expected.
```

**ورّي المعيدة إيه؟** ورّيها سطور RAISE_APPLICATION_ERROR الأربعة، وبعد البيع هتلاقي ٧ عمليات. أول صف هو البيع الجديد لوحدة واحدة بإجمالي 2.5. المخزون بينزل من 40 لـ39. بعد التراجع وتجارب الرفض الأربع هتلاقيه رجع 40.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `ALL_SOURCE` | بيورّي كود الإجراء المحفوظ في Oracle. LINE هو رقم السطر و TEXT هو الكود. فلتر LIKE بيخلّي اللي ظاهر هو سطور الرفض بس. |
| `EXEC` | بيشغّل إجراء متخزّن. أول نداء بيشتري وحدة من المنتج 1 للعميل 1. |
| `SELECT INTO` | بيحفظ المخزون في متغير اسمه stock عشان نطلب وحدة زيادة على الموجود مهما كانت قيمته. |
| `ORA-20001` | الكمية المطلوبة أكبر من المخزون. |
| `ORA-20002` | المنتج رقم -1 مش موجود. |
| `ORA-20003` | العميل رقم -1 مش موجود. |
| `ORA-20004` | الكمية صفر. لازم تكون عدد صحيح موجب. |
| `ORA-06512` | بيحدّد مكان الخطأ في كود PL/SQL. اقرأ رسالة ORA-2000x اللي فوقه عشان تعرف السبب. |
| `RAISE_APPLICATION_ERROR` | الإجراء بيوقف الطلب المرفوض وبيبعت رقم ورسالة توضح السبب. ROLLBACK بيرجع البيع التجريبي. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/E_Stored_Procedure) · `01,03,04`

<a id="task-f"></a>

## F · Cursor FOR LOOP

DB2_ALL_Sections.pdf · pp. 9, 111, 151, 158–160

استخدم JOIN لجمع بيانات المشتريات والمنتجات والعملاء. اللوب بيطبع سطر لكل عملية بالترتيب.

### POS_USER1

```sql
-- Task F | Report Block
-- Run as: USER1 (POS_USER1)
-- Purpose: Print each sale and label its quantity.
SET SERVEROUTPUT ON
DECLARE
  size_name VARCHAR2(20);
BEGIN
  FOR sale IN (
    SELECT c.name AS customer, p.name AS product, p.category,
           s.purchasedate, s.quantity, s.total
    FROM purchases s
    JOIN customers c ON c.customerid = s.customerid
    JOIN products p ON p.productid = s.productid
    ORDER BY s.purchaseid
  ) LOOP
    IF sale.quantity >= 10 THEN
      size_name := 'BULK PURCHASE';
    ELSIF sale.quantity >= 2 THEN
      size_name := 'REGULAR';
    ELSE
      size_name := 'SINGLE ITEM';
    END IF;
    DBMS_OUTPUT.PUT_LINE(sale.customer || ' | ' || sale.product || ' | ' ||
      sale.category || ' | ' || TO_CHAR(sale.purchasedate, 'YYYY-MM-DD HH24:MI') ||
      ' | ' || sale.quantity || ' | ' || sale.total || ' | ' || size_name);
  END LOOP;
END;
/

-- One loop per purchase. The first true condition wins.
-- 1 = single item, 2 to 9 = regular, 10 or more = bulk.
```

**ورّي المعيدة إيه؟** في الداتا الأصلية فيه عملية واحدة SINGLE ITEM، وأربع REGULAR، وواحدة BULK PURCHASE.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `Cursor FOR LOOP` | المتغير sale بيمثّل الصف الحالي. اللوب بينتقل للصف اللي بعده تلقائيًا. |
| `IF / ELSIF / ELSE` | أول شرط بيتحقق هو اللي بيتنفذ. 10 أو أكتر بالجملة، من 2 لـ9 عادي، و1 قطعة واحدة. |
| `DBMS_OUTPUT` | بيطبع اسم العميل والمنتج والفئة والتاريخ والكمية والإجمالي والتصنيف. SET SERVEROUTPUT ON بيظهر السطور في Script Output. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/F_Reporting_Block) · `02`

<a id="task-g"></a>

## G · Customer Spending

DB2_ALL_Sections.pdf · pp. 3–4, 10, 125

اجمع المشتريات لكل عميل ورتّب العملاء من الأعلى إنفاقًا للأقل.

### POS_USER1

```sql
-- Task G | Customer Spending
-- Run as: USER1 (POS_USER1)
-- Purpose: Rank all customers by spending.
COLUMN name FORMAT A18
SELECT c.customerid, c.name, COUNT(s.purchaseid) AS purchases,
       NVL(SUM(s.total), 0) AS spending
FROM customers c
LEFT JOIN purchases s ON c.customerid = s.customerid
GROUP BY c.customerid, c.name
ORDER BY spending DESC, c.customerid;

-- LEFT JOIN keeps customers with no sales. COUNT ignores missing purchase IDs.
-- NVL replaces a missing sum with zero. DESC puts the largest total first.
```

**ورّي المعيدة إيه؟** Omar Sami الأول بإجمالي 32.25 من عمليتين. Tariq Ali ظهر في آخر صف برغم إنه ما اشترىش.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `LEFT JOIN` | بيحافظ على كل العملاء حتى لو مفيش عملية مرتبطة بالعميل. |
| `COUNT / SUM` | COUNT بيعد أرقام عمليات الشراء الموجودة، و SUM بيجمع قيمة العمليات. |
| `NVL` | لو مفيش مشتريات بيحوّل ناتج الجمع من NULL لصفر. |
| `GROUP BY / DESC` | صف واحد لكل عميل، والأكبر إنفاقًا بيظهر الأول. لو الاتنين متساويين بنرتب برقم العميل. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/G_SQL_Query) · `02`

<a id="task-h"></a>

## H · Details & Summary Views

DB2_ALL_Sections.pdf · pp. 178, 182

شغّل الاستعلامين مع بعض. قارن تفاصيل المشتريات بالملخص حسب الفئة.

### POS_USER1

```sql
-- Task H | Views
-- Run as: USER1 (POS_USER1)
-- Purpose: Show one row per purchase.
SET LINESIZE 175
SET PAGESIZE 50
COLUMN customername FORMAT A16
COLUMN productname FORMAT A16
COLUMN category FORMAT A12
SELECT * FROM v_purchases_details ORDER BY purchaseid;

-- Task H | Views
-- Run as: USER1 (POS_USER1)
-- Purpose: Show one row per product category.
SELECT * FROM v_purchases_summary ORDER BY category;

-- PURCHASECOUNT counts sales. TOTALQUANTITY counts units.
-- TOTALAMOUNT adds the money spent in each category.
```

**ورّي المعيدة إيه؟** ٦ صفوف في التفاصيل و٤ في الملخص. صف Dairy فيه ٣ عمليات، ٦ وحدات، وإجمالي 13.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `VIEW` | استعلام محفوظ بنقرأ منه زي الجدول. نتيجته بتتغير لما بيانات الجداول الأصلية تتغير. |
| `DETAILS` | كل صف عملية شراء واحدة ومعاها اسم العميل واسم المنتج والفئة. |
| `SUMMARY` | كل صف فئة منتجات كاملة. PURCHASECOUNT عدد العمليات و TOTALQUANTITY مجموع الوحدات و TOTALAMOUNT مجموع الفلوس. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/H_Views) · `01,02,04,05`

<a id="task-i"></a>

## I · Blocking

DB2_ALL_Sections.pdf · pp. 76, 191, 193, 196–197

افتح ٣ جلسات مستقلة. سيب USER2 مستني في الخطوة ٢ وانتقل للمدير عشان يعرض الجلستين في صف واحد.

### 1 · POS_USER1

اقفل صف عملية الشراء رقم 1 وسيب الجلسة مفتوحة.

```sql
-- Task I | Blocking
-- Run as: USER1 (POS_USER1)
-- Purpose: 1. Lock purchase 1 without committing.
SET AUTOCOMMIT OFF
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;
```

### 2 · POS_USER2

نفّذ التحديث وسيبه مستني. انتقل فورًا لشيت المدير.

```sql
-- Task I | Blocking
-- Run as: USER2 (POS_USER2)
-- Purpose: 2. Update the same row. Leave this session waiting.
SET AUTOCOMMIT OFF
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;
```

### 3 · POS_MANAGER

اعرض الجلستين أثناء الانتظار وخد لقطة للنتيجة.

```sql
-- Task I | Blocking
-- Run as: MANAGER_USER (POS_MANAGER)
-- Purpose: 3. Show the waiter and the real blocker while USER2 waits.
SET LINESIZE 210
SET PAGESIZE 50
COLUMN waiting_user FORMAT A12
COLUMN waiting_event FORMAT A30
COLUMN blocking_user FORMAT A13
COLUMN blocking_event FORMAT A29
SELECT w.username AS waiting_user, w.sid AS waiting_sid,
       w.serial# AS waiting_serial, w.event AS waiting_event,
       w.blocking_session,
       b.username AS blocking_user, b.sid AS blocking_sid,
       b.serial# AS blocking_serial, b.event AS blocking_event,
       b.blocking_session AS blocker_waits_for
FROM v$session w
JOIN v$session b ON w.blocking_session = b.sid
WHERE w.username = 'USER2' AND b.username = 'USER1';
```

### 4 · POS_USER1

فك القفل من شيت USER1.

```sql
-- Task I | Blocking
-- Run as: USER1 (POS_USER1)
-- Purpose: 4. Release the lock.
ROLLBACK;
```

### 5 · POS_USER2

استنى ظهور 1 row updated عند USER2، وبعدها نفّذ الخطوة.

```sql
-- Task I | Blocking
-- Run as: USER2 (POS_USER2)
-- Purpose: 5. Wait for the update to finish, then undo it.
ROLLBACK;
```

### 6 · POS_MANAGER

من حساب المدير اتأكد إن مفيش جلسة مستنية. النتيجة المتوقعة No rows selected.

```sql
-- Task I | Blocking
-- Run as: MANAGER_USER (POS_MANAGER)
-- Purpose: 6. Check that nobody is waiting. Expect no rows.
COLUMN username FORMAT A12
SELECT username, sid, serial#, blocking_session
FROM v$session
WHERE username IN ('USER1', 'USER2')
  AND blocking_session IS NOT NULL;
```

**ورّي المعيدة إيه؟** وقت الانتظار هتلاقي USER2 مستني USER1. قارن BLOCKING_SESSION مع BLOCKING_SID. بعد فك القفل والتراجع المفروض استعلام الانتظار يرجّع صفر صفوف.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `WAITING_USER` | USER2 حاول يعدّل نفس الصف اللي USER1 لسه ماسكه. |
| `BLOCKING_USER` | USER1 هو اللي ماسك القفل. حتى تحديث العمود بنفس قيمته بيحجز الصف لحد نهاية المعاملة. |
| `SID / SERIAL#` | كل جلسة ليها رقمين. WAITING_SERIAL و BLOCKING_SERIAL هما SERIAL# للجلستين. |
| `BLOCKING_SESSION` | رقم SID للجلسة اللي معطّلة USER2. لازم يساوي BLOCKING_SID في نفس الصف. |
| `WAITING_EVENT` | رسالة enq: TX - row lock contention معناها إن الجلسة مستنية قفل صف من معاملة تانية. |
| `BLOCKER_WAITS_FOR` | ده عمود BLOCKING_SESSION عند USER1. فاضي هنا لأن الجلسة ماسكة الصف ومش مستنية حد. |
| `BLOCKING_EVENT` | ممكن يظهر SQL*Net message from client. الجلسة مستنية أمر جديد من المستخدم ولسه محتفظة بالقفل. |
| `No rows selected` | بعد التراجع مفيش انتظار بين الجلسات المعروضة. لو ظهر في الخطوة ٣ اتأكد إن خطوة ٢ لسه مستنية وإن Auto Commit مقفول. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/I_Blocking) · `02,03,04,05,06,07`

<a id="task-j"></a>

## J · Deadlock

DB2_ALL_Sections.pdf · pp. 190, 201–203

خلّص I قبل ما تبدأ. شيت USER1 ماسك عملية شراء، وشيت USER2 ماسك منتج. كل واحد هيطلب الصف اللي مع التاني.

### 1 · POS_USER1

امسك صف رقم 1 في PURCHASES.

```sql
-- Task J | Deadlock
-- Run as: USER1 (POS_USER1)
-- Purpose: 1. Lock the purchase row.
SET AUTOCOMMIT OFF
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;
```

### 2 · POS_USER2

امسك صف رقم 1 في PRODUCTS.

```sql
-- Task J | Deadlock
-- Run as: USER2 (POS_USER2)
-- Purpose: 2. Lock the product row.
SET AUTOCOMMIT OFF
UPDATE user1.products SET stockquantity = stockquantity WHERE productid = 1;
```

### 3 · POS_USER1

اطلب صف المنتج وسيب الشيت مستني.

```sql
-- Task J | Deadlock
-- Run as: USER1 (POS_USER1)
-- Purpose: 3. Request the product. Leave this waiting.
UPDATE user1.products SET stockquantity = stockquantity WHERE productid = 1;
```

### 4 · POS_USER2

اطلب صف عملية الشراء. راقب الجلستين لحد ظهور ORA-00060.

```sql
-- Task J | Deadlock
-- Run as: USER2 (POS_USER2)
-- Purpose: 4. Request the purchase. Watch both sessions for ORA-00060.
UPDATE user1.purchases SET purchasedate = purchasedate WHERE purchaseid = 1;
```

### 5 · جلسة الخطأ

نفّذ ROLLBACK الأول في الجلسة اللي ظهر فيها الخطأ، سواء USER1 أو USER2.

```sql
-- Task J | Deadlock
-- Run as: The USER1 or USER2 session showing ORA-00060
-- Purpose: 5. Undo the earlier lock in the session with the error.
ROLLBACK;
```

### 6 · الجلسة التانية

استنى التحديث يخلص في الشيت التاني، وبعدها نفّذ فيه نفس الأمر.

```sql
-- Task J | Deadlock
-- Run as: The other USER1 or USER2 session
-- Purpose: 6. After the other update completes, undo it too.
ROLLBACK;
```

### 7 · POS_MANAGER

من حساب المدير اتأكد إن مفيش جلسة مستنية. النتيجة المتوقعة No rows selected.

```sql
-- Task J | Deadlock
-- Run as: MANAGER_USER (POS_MANAGER)
-- Purpose: 7. Check that nobody is waiting. Expect no rows.
COLUMN username FORMAT A12
SELECT username, sid, serial#, blocking_session
FROM v$session
WHERE username IN ('USER1', 'USER2')
  AND blocking_session IS NOT NULL;
```

**ورّي المعيدة إيه؟** استنى ORA-00060. نفّذ ROLLBACK في الجلسة اللي ظهر فيها الخطأ، وبعد ما التحديث التاني يخلص نفّذ ROLLBACK هناك كمان.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `DEADLOCK` | دائرة انتظار. كل جلسة ماسكة صف ومحتاجة صف ماسكاه الجلسة التانية. |
| `ORA-00060` | Oracle اكتشف التعارض وألغى أمر واحد. التعديلات الأقدم ممكن تكون لسه ماسكة أقفال، عشان كده بنرجع المعاملتين. |
| `1 row updated` | بعد التراجع الأول، التحديث اللي كان مستني قدر يكمّل. لسه لازم تتراجع عنه. |
| `No rows selected` | استعلام المدير مش شايف جلسة منتظرة. ده فحص للانتظار، وخطوتا التراجع مطلوبتين في كل الأحوال. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/J_Deadlock) · `02,03,04,05,06A,06B,07`

<a id="task-k"></a>

## K · Trigger & Log Table

DB2_ALL_Sections.pdf · pp. 118, 160, 170, 173–174, 190

اعرض التريجر، أضف عملية مؤقتة وعدّل تاريخها. اللوب بيقرأ من PURCHASES_LOG السطرين اللي ليهم نفس رقم العملية الجديدة.

### POS_USER2

```sql
-- Task K | Trigger and Log Table
-- Run as: USER2 (POS_USER2)
-- Purpose: Check when the audit trigger runs.
SET LINESIZE 175
SET PAGESIZE 50
COLUMN trigger_name FORMAT A18
COLUMN table_name FORMAT A12
COLUMN triggering_event FORMAT A18
SET AUTOCOMMIT OFF
SELECT trigger_name, table_name, trigger_type, triggering_event, status
FROM all_triggers
WHERE owner = 'USER1' AND trigger_name = 'PURCHASES_AUDIT';

-- Task K | Trigger and Log Table
-- Run as: USER2 (POS_USER2)
-- Purpose: Insert one purchase, update it, then print only its two log rows.
SET SERVEROUTPUT ON
DECLARE
  sale_id NUMBER;
  price_each NUMBER;
BEGIN
  sale_id := user1.purchase_seq.NEXTVAL;
  SELECT price INTO price_each FROM user1.products WHERE productid = 2;
  INSERT INTO user1.purchases
    (purchaseid, productid, customerid, purchasedate, quantity, total)
  VALUES (sale_id, 2, 1, SYSDATE, 2, 2 * price_each);
  UPDATE user1.purchases SET purchasedate = purchasedate + 1
  WHERE purchaseid = sale_id;
  DBMS_OUTPUT.PUT_LINE('LOGID | PURCHASEID | ACTIONTYPE | ACTIONTIME');
  FOR rec IN (SELECT * FROM user1.purchases_log
              WHERE purchaseid = sale_id ORDER BY logid) LOOP
    DBMS_OUTPUT.PUT_LINE(rec.logid || ' | ' || rec.purchaseid || ' | ' ||
                         rec.actiontype || ' | ' || rec.actiontime);
  END LOOP;
END;
/
ROLLBACK;

-- Both rows have the same purchase ID. INSERT and UPDATE have different log IDs.
-- ROLLBACK removes the test purchase and both log rows. Sequence IDs can skip.
```

**ورّي المعيدة إيه؟** ورّيها PURCHASES_AUDIT على PURCHASES وحالته ENABLED. تحتها هتلاقي INSERT وبعده UPDATE لنفس PURCHASEID. لكل حدث LOGID ووقت خاص بيه.

| المصطلح | معناه في النتيجة |
| --- | --- |
| `AFTER EACH ROW` | التريجر بيشتغل بعد كل صف اتأثر بالأمر. |
| `INSERT OR UPDATE` | الإضافة والتعديل بيشغّلوا التريجر تلقائيًا. مش بنضيف أي صف في السجل بإيدنا. |
| `FOR rec IN` | نفس فكرة اللوب في السكشن. الشرط بيختار سجلات العملية الجديدة بس وبنطبع كل سجل في سطر. |
| `NEXTVAL` | بيولّد رقم عملية شراء جديد. ممكن الأرقام يبقى فيها فجوات حتى بعد ROLLBACK. |
| `PURCHASEID / LOGID` | الأول رقم عملية الشراء، والتاني رقم الحدث في السجل. عملية واحدة ليها حدثين في التجربة. |
| `ACTIONTYPE / ACTIONTIME` | نوع التغيير وتوقيته. السجل بيظهر قبل التراجع، وبعده بيفضل الست سجلات الأصليين بس. |

[الكود الأصلي](https://github.com/AliMSHusseinDev/Database-project-2/tree/main/Tasks/K_Trigger) · `01,03,05,07`
