-- DBA creates a marked local account and its role after the safety checks.
CREATE USER manager_user IDENTIFIED BY "&manager_pw" PROFILE pos17_xe_demo;
CREATE ROLE manager_role;
GRANT manager_role TO manager_user;
GRANT CREATE SESSION, CREATE USER, ALTER USER, GRANT ANY PRIVILEGE TO manager_role;
GRANT SELECT ON sys.v_$session TO manager_role;
