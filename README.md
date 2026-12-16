# Supermarket POS · Project 17

**فك الضغط بالكامل وافتح Open_Project.bat.** [دليل التشغيل بالعربي](Start_Here_AR.html)

**للمناقشة بعد التثبيت** افتح [Presentation/Present.html](Presentation/Present.html) من الفولدر في المتصفح لنسخ كود كل تاسك، أو [اعرض الكود مباشرة على GitHub](Presentation/README.md). [ورقة مراجعة الكفر شيت في صفحة واحدة](Presentation/Cover_Sheet.pdf)

1. Close SQL Developer and extract the entire ZIP to a new folder. Double-click **Open_Project.bat**. It detects the local Oracle service, installs on first use and preserves a ready demo. If both editions exist, choose **F** for Free or **X** for XE. If Windows login fails, enter this computer’s Oracle SYS password at the hidden prompt.
2. In SQL Developer open **Start_POS.sql**, select **POS_USER1** and press **F5**. The first result should show USER1 and the PDB below. The demo password is `Supermarket123`.
3. If connections are missing, right-click **Oracle Connections → Import Connections**. Import only the matching file. Choose **Strip** and replace only obsolete POS entries you recognize. Back up any same-name connections you still need.

| Windows service | Service name on localhost port 1521 | Import file |
|---|---|---|
| OracleServiceFREE | FREEPDB1 | [Install/POS-connections-FREE.json](Install/POS-connections-FREE.json) |
| OracleServiceXE | XEPDB1 | [Install/POS-connections.json](Install/POS-connections.json) |

**Launch_Project.bat resets the recognized project and deletes its demo data.** Use Open_Project.bat for normal visits. Check_Oracle.bat writes a read-only diagnostic report to `%TEMP%\POS17-Check.log`. Set_SQL_Developer.bat registers Oracle for .sql files. Choose Always if Windows asks.

Use a dedicated local Windows training machine with Oracle Database Free or XE, SQL Developer and Oracle administrator access. The demo accounts in Install/Demo.sql have public passwords and powerful grants. Use the I and J worksheets for the live lock exercises after direct or password setup.

[Project guide](Documentation/Project_Documentation.pdf) · [Test report](Documentation/Review.md)
