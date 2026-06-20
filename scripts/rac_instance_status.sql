-- ============================================================================
-- rac_instance_status.sql
-- Purpose      : Cluster-wide instance status from the database -- every RAC
--                instance, its host, status, and uptime, in one query.
-- Compatibility: Oracle RAC 11g, 12c, 19c, 21c (GV$ = one row per instance).
-- Run in       : SQL*Plus / SQLcl on any instance, AS SYSDBA.
-- Example      : sqlplus / as sysdba @rac_instance_status.sql
-- Expected     : All instances OPEN, same startup era (no surprise restart).
-- Sanitized    : ORCL_RAC1 / ORCL_RAC2 / racnode1 / racnode2 -- fictional.
-- ============================================================================
SET LINESIZE 150 PAGESIZE 100 FEEDBACK OFF
COLUMN inst_id       FORMAT 990
COLUMN instance_name FORMAT A16
COLUMN host_name     FORMAT A18
COLUMN status        FORMAT A12
COLUMN startup_time  FORMAT A20
COLUMN uptime_days   FORMAT 9990.0

PROMPT ==================== RAC INSTANCES (GV$INSTANCE) ====================
SELECT inst_id,
       instance_name,
       host_name,
       status,
       TO_CHAR(startup_time,'YYYY-MM-DD HH24:MI') AS startup_time,
       (SYSDATE - startup_time) AS uptime_days
FROM   gv$instance
ORDER  BY inst_id;

PROMPT
PROMPT -- Read: every RAC instance should be OPEN. Compare startup_time across
PROMPT -- instances -- a recent, unexpected restart on one node points at an
PROMPT -- instance crash or node eviction (cross-check the cluster alert log and
PROMPT -- rac_cluster_status.sh). Differing host_name confirms which node runs
PROMPT -- which instance.
SET FEEDBACK ON
