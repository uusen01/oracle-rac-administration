# RAC Daily Health Check

The start-of-shift pass for an Oracle RAC cluster. Five minutes that catch a node,
instance, service, storage, or interconnect problem before users do. Examples use
`racnode1` / `racnode2`, database `ORCL_RAC`, services `APP_SERVICE` /
`RPT_SERVICE`, diskgroups `+DATA` / `+FRA`. Sanitized.

## 1. Cluster & resources (as grid)
```
$ ./scripts/rac_cluster_status.sh       # nodes Active, CRS online, ora.* ONLINE
$ ./scripts/rac_resource_summary.sh     # anything NOT online jumps out
```
Green = every node Active, CRS/CSS/EVM online, all `ora.*` resources ONLINE.

## 2. Database & instances (as oracle / SYSDBA)
```
$ ./scripts/rac_database_status.sh ORCL_RAC      # both instances running
SQL> @scripts/rac_instance_status.sql            # both OPEN, same uptime era
```
A recent, unexpected startup_time on one instance = investigate a crash/eviction.

## 3. Services (connectivity)
```
$ ./scripts/rac_services_status.sh ORCL_RAC      # each service running somewhere
```
Confirm `APP_SERVICE` / `RPT_SERVICE` are on their preferred instances.

## 4. Shared storage (as sysasm)
```
SQL> @scripts/rac_asm_diskgroup_check.sql        # +DATA/+FRA mounted, USABLE_GB > 0
```
For NORMAL/HIGH redundancy, watch `USABLE_GB` (free after surviving a disk loss).

## 5. Interconnect & contention
```
SQL> @scripts/rac_interconnect_check.sql         # private net, low gc receive times
SQL> @scripts/rac_blocking_sessions.sql          # no cross-instance blocking
```

## What "good" looks like (one line)
> Both nodes Active · all resources ONLINE · both instances OPEN · services on
> preferred instances · diskgroups mounted with positive USABLE space · private
> interconnect, sub-ms gc times · no blocking.

**Takeaway:** run the same pass every morning. The value is the baseline — a bad
line (an OFFLINE diskgroup, a restarted instance, a climbing gc time) stands out
immediately and turns a future 2 a.m. page into a daytime fix.
