-- ============================================================================
-- rac_sessions_by_instance.sql
-- Purpose      : Session distribution across RAC instances -- total, active,
--                and by service -- to spot imbalance or a hot node.
-- Compatibility: Oracle RAC 11g, 12c, 19c, 21c.
-- Run in       : SQL*Plus on any instance, AS SYSDBA.
-- Example      : sqlplus / as sysdba @rac_sessions_by_instance.sql
-- Expected     : Sessions reasonably balanced across instances per service.
-- Sanitized    : APP_SERVICE / RPT_SERVICE -- fictional names only.
-- ============================================================================
SET LINESIZE 150 PAGESIZE 100 FEEDBACK OFF
COLUMN inst_id FORMAT 990
COLUMN service_name FORMAT A22
COLUMN total   FORMAT 999990
COLUMN active  FORMAT 999990
COLUMN inactive FORMAT 999990

PROMPT ============== SESSIONS BY INSTANCE (GV$SESSION) ===================
SELECT inst_id,
       COUNT(*) AS total,
       SUM(CASE WHEN status='ACTIVE'   THEN 1 ELSE 0 END) AS active,
       SUM(CASE WHEN status='INACTIVE' THEN 1 ELSE 0 END) AS inactive
FROM   gv$session
WHERE  type = 'USER'
GROUP  BY inst_id ORDER BY inst_id;

PROMPT
PROMPT ============== SESSIONS BY SERVICE x INSTANCE ======================
SELECT inst_id, service_name, COUNT(*) AS total
FROM   gv$session
WHERE  type='USER' AND service_name NOT LIKE 'SYS%'
GROUP  BY inst_id, service_name ORDER BY service_name, inst_id;

PROMPT
PROMPT -- Read: a healthy RAC database spreads sessions across instances roughly
PROMPT -- in line with each service's preferred instances. A large skew (most
PROMPT -- sessions on one node) can mean a service isn't running where expected,
PROMPT -- a connection pool pinned to one node, or a node that recently rejoined
PROMPT -- and hasn't taken load yet. Cross-check rac_services_status.sh.
SET FEEDBACK ON
