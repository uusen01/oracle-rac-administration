-- ============================================================================
-- rac_blocking_sessions.sql
-- Purpose      : Cluster-wide blocking chains -- waiters and the blocker,
--                ACROSS instances (a blocker on node 1 can hold a waiter on
--                node 2). Single-instance scripts miss this.
-- Compatibility: Oracle RAC 11g, 12c, 19c, 21c.
-- Run in       : SQL*Plus on any instance, AS SYSDBA.
-- Example      : sqlplus / as sysdba @rac_blocking_sessions.sql
-- Expected     : No rows on a healthy system.
-- Sanitized    : APP_USER / BATCH_USER -- fictional names only.
-- ============================================================================
SET LINESIZE 170 PAGESIZE 100 FEEDBACK OFF
COLUMN waiter   FORMAT A14
COLUMN w_user   FORMAT A12
COLUMN blocker  FORMAT A14
COLUMN b_user   FORMAT A12
COLUMN event    FORMAT A30
COLUMN secs     FORMAT 999990

PROMPT ============== BLOCKER -> WAITER CHAINS (CLUSTER-WIDE) =============
SELECT w.inst_id || ':' || w.sid       AS waiter,
       w.username                       AS w_user,
       b.inst_id || ':' || b.sid       AS blocker,
       b.username                       AS b_user,
       w.event                          AS event,
       w.seconds_in_wait                AS secs
FROM   gv$session w
JOIN   gv$session b
       ON b.inst_id = w.blocking_instance
      AND b.sid     = w.blocking_session
WHERE  w.blocking_session IS NOT NULL
ORDER  BY w.seconds_in_wait DESC;

PROMPT
PROMPT -- Read: this finds blocking ACROSS instances using BLOCKING_INSTANCE +
PROMPT -- BLOCKING_SESSION -- essential in RAC, where the blocker and waiter can
PROMPT -- live on different nodes. Walk to the ROOT blocker (one that is itself
PROMPT -- not blocked); it is often an idle, uncommitted transaction. Resolve with
PROMPT -- the owner before killing. Long 'gc'-flavored waits here can also point
PROMPT -- back to interconnect issues (see rac_interconnect_check.sql).
SET FEEDBACK ON
