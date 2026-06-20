-- ============================================================================
-- rac_interconnect_check.sql
-- Purpose      : Cluster interconnect health -- the private network Cache Fusion
--                uses. Confirms the interconnect in use and surfaces block-
--                transfer latency / 'gc' waits that signal interconnect trouble.
-- Compatibility: Oracle RAC 11g, 12c, 19c, 21c.
-- Run in       : SQL*Plus on any instance, AS SYSDBA.
-- Example      : sqlplus / as sysdba @rac_interconnect_check.sql
-- Expected     : Private interconnect IPs listed; low gc transfer times.
-- Sanitized    : interconnect IPs masked as priv-net placeholders.
-- ============================================================================
SET LINESIZE 150 PAGESIZE 100 FEEDBACK OFF
COLUMN inst_id   FORMAT 990
COLUMN name      FORMAT A14
COLUMN ip_address FORMAT A18
COLUMN is_public FORMAT A9

PROMPT ============== INTERCONNECT IN USE (GV$CLUSTER_INTERCONNECTS) =======
SELECT inst_id, name, ip_address, is_public
FROM   gv$cluster_interconnects
ORDER  BY inst_id, name;

PROMPT
PROMPT ============== CACHE FUSION BLOCK TRANSFER LATENCY =================
-- Average global cache block receive time (cs). Sustained high values point
-- at interconnect congestion, a flaky NIC, or it dropping to the public net.
COLUMN metric FORMAT A40
COLUMN avg_ms FORMAT 99990.00
SELECT inst_id,
       'avg gc cr block receive time (ms)' AS metric,
       10 * (SELECT value FROM gv$sysstat s
              WHERE s.inst_id = i.inst_id AND s.name='gc cr block receive time')
          / NULLIF((SELECT value FROM gv$sysstat s2
              WHERE s2.inst_id = i.inst_id AND s2.name='gc cr blocks received'),0) AS avg_ms
FROM   gv$instance i ORDER BY inst_id;

PROMPT
PROMPT -- Read: GV$CLUSTER_INTERCONNECTS should list your PRIVATE interconnect on
PROMPT -- every instance (is_public = NO). If it shows a public IP, the cluster is
PROMPT -- using the wrong network -- a serious misconfig. Rising gc block receive
PROMPT -- times (well above a few ms) indicate interconnect congestion or hardware
PROMPT -- trouble and usually precede instability or eviction.
SET FEEDBACK ON
