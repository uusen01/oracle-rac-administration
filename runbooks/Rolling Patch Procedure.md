# Rolling Patch Procedure (RAC)

Apply a quarterly Release Update to a RAC cluster **node by node**, keeping the
service available on the surviving node throughout. Examples use `racnode1` /
`racnode2`, database `ORCL_RAC`. Sanitized.

> Zero downtime on RAC is earned by the checklist, not granted by the architecture.
> Verify each node rejoins cleanly **before** touching the next.

## 1. Prepare
```
$ ./scripts/rac_cluster_status.sh            # clean baseline, all ONLINE
SQL> @scripts/rac_asm_diskgroup_check.sql    # storage healthy
$ $ORACLE_HOME/OPatch/opatch lspatches       # record current level (both homes)
```
Confirm a current RMAN backup. Check `opatch` meets the RU minimum first.

## 2. Drain and patch node 1
```
# Relocate services off racnode1 so connections don't drop:
$ ./scripts/rac_service_relocation.sh ORCL_RAC APP_SERVICE ORCL_RAC1 ORCL_RAC2
# Stop the instance on node 1:
$ srvctl stop instance -d ORCL_RAC -i ORCL_RAC1 -o immediate
# Patch GI + RDBMS on node 1 (opatchauto handles both homes, as root):
# ./opatchauto apply /path/to/RU
```
`opatchauto` stops the local CRS stack, patches the GI and RDBMS homes, and
restarts the stack on racnode1.

## 3. Verify node 1 rejoined BEFORE node 2
```
$ ./scripts/rac_cluster_status.sh            # racnode1 resources ONLINE again
$ srvctl status instance -d ORCL_RAC -i ORCL_RAC1   # running
```
Do not proceed until racnode1 is fully back. (Optionally relocate a service back.)

## 4. Patch node 2 the same way
Repeat steps 2-3 against `racnode2` / `ORCL_RAC2`.

## 5. Apply the database-side patch ONCE
The binaries rolled per node; the dictionary is patched a single time after the
**last** node rejoins:
```
$ $ORACLE_HOME/OPatch/datapatch -verbose
```

## 6. Final verification
```
$ ./scripts/rac_cluster_status.sh
$ $ORACLE_HOME/OPatch/opatch lspatches        # new RU on both homes
SQL> SELECT patch_id, status FROM dba_registry_sqlpatch ORDER BY action_time;
```

**Takeaway:** relocate services to drain a node, patch GI+RDBMS with opatchauto,
**prove the node is ONLINE before the next**, and run `datapatch` exactly once at
the end. The application stays up on the surviving node the entire time.
