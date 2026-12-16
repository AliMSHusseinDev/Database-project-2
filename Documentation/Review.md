# Execution and five review passes

## 1 · Assignment coverage

Compared Project 17 and the three General Rules pages against tasks A–K. The uploaded project brief matched the repository file byte for byte. The [checklist](../Requirements/Project_Requirements.pdf) maps the 12 marks to the scripts and observed outcomes. The original instructor files remain intact. The seed purchases are entered directly by USER2. Only the procedure reduces stock, as the rules permit.

## 2 · Course alignment and simplicity

Extracted text from all 204 pages of DB2_ALL_Sections.pdf and reviewed the examples by topic. This was a text-based review. Screenshot-only details were not verified. Matched the implementation to these sections.

| Pages | Project use |
|---|---|
| 1–15 | DDL, GROUP BY, inner joins, left join and foreign key indexes in B, F, G and H |
| 16–61 | PDB, local users, quotas, grants, dictionary queries, lock and unlock in A–C |
| 62–100 | ADMIN and GRANT options, role, SID and SERIAL#, SQL Developer |
| 101–139 | Blocks, output, SELECT INTO, exception handling, DUAL and functions in D |
| 140–163 | Procedure, IF / ELSIF / ELSE and implicit cursor FOR loop in E–F |
| 164–185 | Validation, row audit, INSERTING / UPDATING and views in B, H and K |
| 186–204 | Two transactions, manager observation, lock release and deadlock rollback in I–J |

Kept the short grouped query with FETCH FIRST for a deterministic winner. Kept FOR UPDATE for the stock check, the savepoint to preserve earlier caller work and a separate total check to protect historical prices. The assignment requires caller-controlled commits even where lab examples commit inside procedures. Consolidated four repeated failure scripts into one helper with nine calls. Removed display formatting from creation scripts. The launcher keeps multi-session coordination outside classroom SQL.

## 3 · Data and privileges

Oracle 21c XE, local XEPDB1, Linux x86-64, SQL*Plus and PowerShell 7.4.19. [Actual installation output](Evidence/Installation.txt) includes the dictionary results, queries, audit rows and lock observations. [Worksheet output](Evidence/Worksheets.txt) includes the account checks.

- Verified three open project users, manager role, eleven system grants, ten object grants including the role grant on V_$SESSION, both delegation options and owner quota. USER2 changed from OPEN to LOCKED to OPEN. The manager printed its SID and serial.
- Verified 16 named objects and seven indexes, all valid. Five products, five customers, six sales and six insert logs remained. Thirteen invalid constraint cases and two incorrect totals were rejected. A historical price correction succeeded.
- Checked all three functions, missing rows, an empty store and a forced tie. Verified all six report lines, all three labels, five ranked customers, six details and four category groups.
- A one-unit sale reduced milk stock from 40 to 39. An exact-stock sale reached zero. Both rolled back. All nine rejected calls produced their expected codes and left counts and stock unchanged. A separate committed sale raised the purchase count to seven before a rebuild. The audit test recorded INSERT and UPDATE and removed both by rollback. Sequence gaps after rollback are normal.

## 4 · Installation and compatibility

### XE listener recovery

The launcher uses the local OracleServiceXE home and localhost:1521/XEPDB1 only. [Test output](Evidence/XE_Listener.txt) comes from a separate Linux XE 21c instance. Two setup and session runs passed. The hidden prompt opened a ready demo, rejected a bad password and handled an explicit rebuild. Passing the wrong PDB to Reset.sql was rejected before cleanup.

Stopping the test listener reproduced ORA-12541. Full_Setup.sql stopped before account changes. After the listener restarted, the preflight registered XEPDB1 and the final TCP test connected as USER1. Account IDs, six receipts and six log entries were unchanged. The preflight also reopened a mounted XEPDB1. SQLcl imported four definitions and connected the three classroom users. POS_USER1 ran Start_POS.sql. POS_DBA was checked as metadata only.

Wine tests used simulated registry entries, service states and Oracle tools. They covered a non-default home number with spaces in its path, an unrelated Oracle home, ambiguous listeners, missing XE, stopped and running services, a denied start and authentication fallback. Physical Windows services, UAC and the SQL Developer desktop were unavailable.

### Repair v2

The repair reports RUNNING, STOPPED or START_PENDING and stops on an unreadable service state. When localhost fails, it checks the TCP bindings for the matched XE listener process and looks for XEPDB1 with an XE instance in READY state. An alternate address is for existing demos only. The installer still requires localhost:1521. No shared listener configuration is edited.

Wine with simulated services and utilities exercised stopped, running, ambiguous, access-denied, unreadable and alternate-address cases. PowerShell with simulated Windows service and socket information used actual Oracle 21c XE listener output on 127.0.0.1. The helper rejected an unrelated home, no sockets and a different database instance. A simulated second port produced its own connection file. SQLcl imported all four generated loopback profiles, connected USER1, USER2 and MANAGER_USER to XEPDB1 and ran Start_POS.sql. The actual Windows host binding and SQL Developer GUI remain unverified.

### Earlier XE checks

| Actual run | Result |
|---|---|
| Fresh XE database | Passed in 10.6 seconds after database startup |
| Consecutive rebuilds | Passed in 7.3 and 6.7 seconds on the same database |
| Incomplete install | Removed USER2 and the summary view after the committed sale. Rebuild passed and restored the baseline. |
| Unrelated object and account | With a test table present, cleanup stopped and its value 17 survived. With USER2 switched to the default profile, cleanup stopped and all six sales survived. |
| Blocking | USER1 SID 38, serial 51299 held the row. USER2 SID 284, serial 2652 waited on TX row lock contention. Its update completed after rollback. |
| Deadlock | The two opposite updates raised ORA-00060. Both sessions reported FINISHED after rollback for each demo. The final session count was zero. |
| Paths and clients | SQL*Plus ran nested relative includes and an absolute worksheet path in a folder containing a space. PowerShell started separate SQL*Plus clients. A sample JSON profile passed merge, preservation, repeat and conflict checks. |

Timings include the session tests and exclude image download and startup. They are observations, not a benchmark. SQL*Plus diagnostics from intentionally rejected calls and the deadlock are expected. Failed assertions stop the run.

**Launcher update.** Ran the direct SQL*Plus startup command on Linux XE with standard input closed. Tested a simulated legacy installation with all three DEFAULT profiles and no demo profile. The installer recognized the original tables and grants, rebuilt the database and passed a second direct run. A mixed account group, extra table, altered column list and substituted privilege each stopped cleanup. A final PowerShell run passed both session demonstrations. Mocked policy and file stream checks selected direct SQL*Plus for Restricted, AllSigned and downloaded scripts, and the normal launcher for unmarked files under RemoteSigned.

Direct mode runs the database tests and tries to open SQL Developer. It uses the shared Windows file association helper and leaves the connection profile unchanged. Use Install/POS-connections.json and Tasks I and J for the separate live exercises in this mode.

**Listener and team update.** Stopped the listener in the isolated XE container and reproduced TNS-12541. The SQL preflight rejected the run before reset. The three user IDs and six receipts were unchanged. Restarted the listener, registered the service and verified XEPDB1 was listed at localhost on port 1521. Also tested opening a mounted XEPDB1. The inventory query distinguished an empty project, the interrupted first manager login, the ready installation and a missing view. The direct SQL rebuild and full session run both passed. The cloud host ran the Oracle commands. Windows service discovery, UAC and batch dispatch still need a Windows check.

Start with Open_Project.bat. For an existing project Repair_XE.bat runs only the XE service and registration checks. Check_Oracle.bat produces a read-only diagnostic report. The launcher can update the exact former local POS connection definitions with a backup. It discards saved credentials on an endpoint change and preserves unrelated profiles.

**Administrator login update.** An OS login rejection such as ORA-01017 now selects an interactive SQL*Plus prompt after the listener lists the selected PDB. The password route holds the value only in the SQL*Plus session for setup and final verification. Spooling is off for both SYS connections. Tested on a separate XE 21c container using a temporary password containing @ and a working directory with spaces. The incorrect password stopped before reset and preserved all user IDs and the receipt count. A ready project opened unchanged. A missing view stopped automatic opening. Explicit rebuild, clean install and repeat opening passed. The hidden input was absent from captured console output and the setup log. The regular OS-authenticated run also passed both live session tests. For the interactive path use the I and J worksheets separately.

**Connection repair and desktop checks.** Oracle SQLcl 26.3 rejected the old import with a null connection type. With the oraJDBC subtype it imported all four profiles. The three classroom accounts connected to XEPDB1 through the named profiles and POS_USER1 ran Start_POS.sql. Only the SYSDBA metadata was checked for POS_DBA. PowerShell passed a fresh merge, repair, repeat, backup, unrelated entry and conflict tests. Wine recorded the quoted per-user file command. A test executable received the correct paths for Start_POS.sql and a dragged worksheet with spaces. Wine could not resolve the per-user default via shell launch. Windows Explorer double-click and the Settings prompt remain unverified.

Windows, the team's installed Oracle instances, the desktop F5 runner, actual saved connections, the .sql default and double-click launching were **not tested**. The cloud host runs Linux. The Windows launcher uses local SYSDBA authentication and does not store a SYS password. It attempts to add connection metadata to one closed JSON profile with a backup. This depends on the desktop version. Unrecognized, ambiguous or conflicting profiles are left alone. First login may require credentials. Windows can require approval in Default apps. Unknown legacy ownership, a conflicting role or active sessions cause a safe stop. Oracle DDL commits immediately. Resolve ambiguous ownership before any migration.

## 5 · Package and documentation

The root contains the launcher, main setup and read-only worksheet. Install holds the local connection and reset logic. Verification holds result assertions and the multi-session driver. Task folders contain ordered worksheets and matching guides. Requirements preserves the source documents. The task guides reproduce selected statements from the final scripts. Rendered and visually inspected all 15 pages across 13 revised PDFs. Checked page bounds and preserved the original requirements. Installation and worksheet transcripts contain no administrator password.
