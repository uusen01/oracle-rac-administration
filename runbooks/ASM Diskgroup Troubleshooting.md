# ASM Diskgroup Troubleshooting

Diagnosing shared-storage problems behind a RAC database — a diskgroup not mounted
on a node, space/redundancy pressure, a failed disk, or a stuck rebalance. Examples
use `+DATA` / `+FRA`, `racnode1` / `racnode2`. Sanitized.

## 1. Assess
```
SQL> @scripts/rac_asm_diskgroup_check.sql      # space, redundancy, rebalance, disks
$ ./scripts/rac_resource_summary.sh            # is a diskgroup OFFLINE on a node?
$ crsctl status resource ora.FRA.dg -t         # per-node diskgroup resource state
```

## 2. Common problems and fixes
| Symptom | Likely cause | Fix |
|---|---|---|
| Diskgroup **OFFLINE on one node** (ONLINE on the other) | ASM didn't mount it on that node; path/permission | `srvctl start diskgroup -g FRA -n racnode2` (or `ALTER DISKGROUP FRA MOUNT` on that +ASM); check ASM alert log |
| **USABLE_FILE_MB negative/low** (NORMAL/HIGH) | Not enough free space to survive a disk loss | Add disks (`ALTER DISKGROUP DATA ADD DISK ...`); reduce usage |
| **Disk OFFLINE / failed** | Hardware, path, or transient I/O | Confirm at OS/multipath; if transient, `ALTER DISKGROUP ... ONLINE DISK`; if dead, drop+replace and let rebalance run |
| **Rebalance stuck/slow** | Low power, contention | `SELECT * FROM v$asm_operation;` raise power: `ALTER DISKGROUP DATA REBALANCE POWER 6;` |
| **Diskgroup won't mount anywhere** | Missing/renamed disks, ASM discovery string | Check `asm_diskstring`; confirm device perms/ownership; review ASM alert log |

## 3. Handy ASM commands
```
$ asmcmd lsdg                                  # diskgroup list + free space
$ asmcmd lsdsk -k -G DATA                      # disks in a diskgroup
SQL> SELECT name, state, total_mb, free_mb FROM v$asm_diskgroup;
SQL> SELECT group_number, path, mode_status, state FROM v$asm_disk;
```

## 4. Add space safely (NORMAL redundancy example)
```sql
ALTER DISKGROUP DATA ADD DISK '/dev/oracleasm/disks/DATA05'
  REBALANCE POWER 4;
-- monitor:
SELECT operation, state, power, est_minutes FROM v$asm_operation;
```

**Takeaway:** read the diskgroup state per node first — "OFFLINE on one node" is a
mount problem, not data loss. Protect `USABLE_FILE_MB` so you can always survive a
disk failure, and let rebalance finish before assuming the worst.
