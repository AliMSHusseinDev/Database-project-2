# Supermarket POS · Project 17

**ابدأ من ملف Open_Project.bat بعد فك الضغط.** [دليل الفريق بالعربي](Start_Here_AR.html)

1. Extract the whole ZIP into a new folder. Close project connections. Double-click **Open_Project.bat**. It checks the XE listener, installs on first use and preserves a ready demo. Each computer has its own data. If Windows authentication fails, the owner can enter that machine’s Oracle SYS password once at the hidden prompt, exactly as set, without extra quotes.
2. Select **POS_USER1** in SQL Developer and run **Start_POS.sql** with **F5**. If needed, import **Install/POS-connections.json**. The public demo passwords are in Install/Demo.sql.
3. For connection errors, run **Check_Oracle.bat**. It writes a read-only diagnostic report to `%TEMP%\POS17-Check.log`. For a deliberate clean rebuild only, **Launch_Project.bat** removes the recognized demo and its data.

Use a dedicated Windows training machine with Oracle XE 21c, SQL Developer desktop and either Oracle OS administrator access or the local SYS password. Windows may ask for permission to start a service. The password route saves POS17-Setup.log beside the launcher. For later viewing, open Start_POS.sql directly as POS_USER1. Direct mode leaves connection import and live sessions I and J to the user. Do not expose the powerful classroom accounts to a shared network.

**Opening task files.** Double-click Set_SQL_Developer.bat to register Oracle SQL Developer for all .sql files in your Windows account. If Windows asks, choose Oracle SQL Developer and click Always or Set default. You can also drag one .sql file onto the helper to open it directly. It never runs SQL.

If you see "creator is null", reimport the updated Install/POS-connections.json with Strip and Replace for the four broken POS entries only.

[Project guide](Documentation/Project_Documentation.pdf) · [Test report](Documentation/Review.md)
