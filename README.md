# Supermarket POS · Oracle Database 21c XE

**فك الضغط بالكامل، اقفل SQL Developer وافتح Open_Project.bat.** [دليل التشغيل بالعربي](Start_Here_AR.html)

- **Open_Project.bat** checks the local XE listener, sets up a new demo or preserves a ready one, and tests USER1 over TCP before opening SQL Developer. Allow Windows to start the XE services if prompted. If the hidden SYS prompt appears, use the administrator password set on this PC.
- **Already installed and getting ORA-12541?** Run **Repair_XE.bat**. It reports the XE service states and starts stopped services. If XE is listening on a different local address, use the Hostname and Port shown with **XEPDB1 READY**. The optional POS-XE-Local-*.json import adds POS_USER1_LOCAL and three other local profiles. This tool never installs or resets the demo. **Check_Oracle.bat** writes a read-only report to %TEMP%\POS17-Check.log.
- In SQL Developer use **POS_USER1**, username `USER1`, demo password `Supermarket123`. Choose **Service name** XEPDB1, localhost, port 1521. Press **F5** on Start_POS.sql. The first row should show USER1 and XEPDB1.
- If needed, import [Install/POS-connections.json](Install/POS-connections.json) under Oracle Connections. Use Strip. Back up any conflicting entries and replace only the four old demo connections.

**Launch_Project.bat resets the recognized demo and deletes its data.** Use a dedicated training PC. The classroom accounts have public passwords and powerful privileges. Set_SQL_Developer.bat registers the Windows SQL file association.

[صفحة العرض والنسخ](Presentation/Present.html) · [الكود والشرح](Presentation/README.md) · [ورقة المناقشة](Presentation/Cover_Sheet.pdf) · [Project guide](Documentation/Project_Documentation.pdf) · [Test report](Documentation/Review.md)
