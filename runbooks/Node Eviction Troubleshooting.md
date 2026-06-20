# Node Eviction Troubleshooting

A **node eviction** is Clusterware removing a node from the cluster to protect data
integrity — it reboots (or fences) the node when it can't confirm the node is
healthy. Survivors keep running; the evicted node's instances restart elsewhere or
after it rejoins. Examples use `racnode1` / `racnode2`. Sanitized.

> Eviction is a *symptom*, not the root cause. The job is to find WHY CSS lost
> confidence in the node: network (interconnect), storage (voting disk), or CPU
> starvation.

## 1. Confirm what happened and when
```
$ ./scripts/rac_cluster_status.sh             # which node left / rejoined
SQL> @scripts/rac_instance_status.sql         # the restarted instance's startup_time
```
A fresh startup_time on one instance vs long uptime on the other = that node was
evicted/restarted at that time.

## 2. Read the cluster logs around that timestamp
- **CSS log** (`$ORACLE_BASE/diag/crs/<node>/crs/trace/ocssd.trc` on modern GI) —
  the eviction decision and reason.
- **Clusterware alert log** (`alert.log` under the CRS trace dir).
- **OS messages** (`/var/log/messages`, `dmesg`) — reboots, NIC flaps, OOM.
Use `$GRID_HOME/bin/diagcollection.sh` to bundle logs for a deeper look.

## 3. The three usual root causes
| Category | Tell-tale signs | Where to look |
|---|---|---|
| **Interconnect** (most common) | "network heartbeat" missed; gc times rising before; NIC errors | `rac_interconnect_check.sql`; OS NIC stats; switch logs |
| **Voting disk / storage** | "disk heartbeat" missed; multipath/SAN errors | `crsctl query css votedisk`; storage/multipath logs |
| **CPU / memory starvation** | node "hung"; CSS couldn't schedule; OOM killer | OS load, `vmstat`, OOM in messages; runaway process |

## 4. Stabilize and verify recovery
```
$ ./scripts/rac_cluster_status.sh             # evicted node Active + resources ONLINE
$ ./scripts/rac_services_status.sh ORCL_RAC   # services back on their instances
$ ./scripts/rac_service_relocation.sh ORCL_RAC APP_SERVICE ORCL_RAC2 ORCL_RAC1  # if needed
```

## 5. Prevent recurrence
- Interconnect: redundant NICs (HAIP / bonding), confirm private network and MTU,
  watch gc receive times as an early warning.
- Storage: redundant voting disks across failure groups; healthy multipath.
- Starvation: control runaway workloads; size the node; consider `oracle` priority.

**Takeaway:** an eviction protected your data — now find the cause. Pin the
timestamp from the restarted instance, read the CSS log, and classify it as
interconnect, voting-disk, or starvation. Fix the cause, not just the symptom.
