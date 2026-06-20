-- ============================================================================
-- rac_asm_diskgroup_check.sql
-- Purpose      : ASM diskgroup space, redundancy, and rebalance status -- the
--                shared-storage health behind a RAC database.
-- Compatibility: Oracle ASM 11g, 12c, 19c, 21c (Flex ASM aware).
-- Run in       : SQL*Plus on the ASM instance (+ASM) AS SYSASM, or via the DB
--                using V$ASM_DISKGROUP where licensed/visible.
-- Example      : sqlplus / as sysasm @rac_asm_diskgroup_check.sql
-- Expected     : +DATA / +FRA MOUNTED, healthy free space, no failed disks.
-- Sanitized    : +DATA / +FRA -- fictional diskgroup names only.
-- ============================================================================
SET LINESIZE 160 PAGESIZE 100 FEEDBACK OFF
COLUMN name            FORMAT A12
COLUMN state           FORMAT A10
COLUMN type            FORMAT A8
COLUMN total_gb        FORMAT 999990.0
COLUMN free_gb         FORMAT 999990.0
COLUMN pct_used        FORMAT 9990.0
COLUMN req_mir_free_gb FORMAT 99990.0
COLUMN usable_gb       FORMAT 999990.0

PROMPT ==================== ASM DISKGROUP USAGE ===========================
SELECT name,
       state,
       type,
       total_mb/1024                         AS total_gb,
       free_mb/1024                          AS free_gb,
       ROUND((total_mb-free_mb)*100/NULLIF(total_mb,0),1) AS pct_used,
       required_mirror_free_mb/1024          AS req_mir_free_gb,
       usable_file_mb/1024                   AS usable_gb
FROM   v$asm_diskgroup
ORDER  BY name;

PROMPT
PROMPT ==================== REBALANCE OPERATIONS (if any) =================
COLUMN operation FORMAT A10
COLUMN est_minutes FORMAT 99990
SELECT group_number, operation, state, power, est_minutes
FROM   v$asm_operation;

PROMPT
PROMPT ==================== DISK HEALTH (failed/offline) ==================
COLUMN dg FORMAT A10
COLUMN path FORMAT A28
SELECT dg.name AS dg, d.path, d.mode_status, d.state, d.failgroup
FROM   v$asm_disk d JOIN v$asm_diskgroup dg ON d.group_number = dg.group_number
WHERE  d.mode_status <> 'ONLINE' OR d.state <> 'NORMAL'
ORDER  BY dg.name, d.path;

PROMPT
PROMPT -- Read: diskgroups should be MOUNTED with comfortable free space. For
PROMPT -- NORMAL/HIGH redundancy, watch USABLE_FILE_MB (free space AFTER keeping
PROMPT -- enough to survive a disk failure) -- if it goes negative you cannot
PROMPT -- tolerate a failure. A running rebalance is normal after add/drop; any
PROMPT -- non-ONLINE disk in the last query needs attention (see ASM runbook).
SET FEEDBACK ON
