# Supermarket POS · Project 17

1. Extract the whole ZIP into a new folder. Close all project connections.
2. Double-click **Launch_Project.bat** on the dedicated Windows XE 21c lab machine. It deletes and rebuilds the recognized demo, including matching older installations. Unverified accounts, other tables and active sessions stop the rebuild.
3. Open **Start_POS.sql** as **POS_USER1** and press **F5**. Use this worksheet for future visits without resetting data.

Requires SQL Developer desktop, SQL*Plus on PATH and local Oracle OS administrator access to XE. Keep the public demo passwords and powerful manager account on an isolated lab machine.

If Windows blocks PowerShell scripts, the launcher uses SQL*Plus directly. No policy change is needed. In this mode, import **Install/POS-connections.json** if needed and use the I and J worksheets for the live lock demos. SQL Developer may ask for credentials. See **%TEMP%\POS17-Setup.log** for the database results.

[Project guide](Documentation/Project_Documentation.pdf) · [Test report](Documentation/Review.md)
