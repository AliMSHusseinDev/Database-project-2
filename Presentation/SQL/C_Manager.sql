-- POS_MANAGER | Run both statements together in a clean session.
COLUMN username FORMAT A16
ALTER USER user2 ACCOUNT LOCK;
ALTER USER user2 ACCOUNT UNLOCK;

SELECT username, sid, serial#
FROM v$session
WHERE sid = SYS_CONTEXT('USERENV', 'SID');
