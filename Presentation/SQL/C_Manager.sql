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
