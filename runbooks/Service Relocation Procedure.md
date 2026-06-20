# Service Relocation Procedure

Move a RAC database service from one instance to another — to drain a node for
maintenance, rebalance load, or restore a service after a node event. Examples use
`ORCL_RAC`, `APP_SERVICE`, instances `ORCL_RAC1` / `ORCL_RAC2`. Sanitized.

## When to relocate
- **Planned maintenance** — drain `racnode1` before patching/reboot.
- **Rebalance** — a service drifted onto one node and is causing a hot instance.
- **Post-event recovery** — a service didn't auto-fail-over, or you want it back
  on its preferred instance after a node rejoined.

## 1. Confirm current placement
```
$ ./scripts/rac_services_status.sh ORCL_RAC
$ srvctl status service -d ORCL_RAC -s APP_SERVICE
-- Service APP_SERVICE is running on instance(s) ORCL_RAC1
```

## 2. Relocate
```
$ ./scripts/rac_service_relocation.sh ORCL_RAC APP_SERVICE ORCL_RAC1 ORCL_RAC2
# (wraps: srvctl relocate service -d ORCL_RAC -s APP_SERVICE
#          -oldinst ORCL_RAC1 -newinst ORCL_RAC2 -force)
```
With FAN/FCF-aware clients (UCP/FCF or TAF), existing work drains and new
connections land on the target — transparent to the application.

## 3. Verify
```
$ srvctl status service -d ORCL_RAC -s APP_SERVICE
-- Service APP_SERVICE is running on instance(s) ORCL_RAC2
SQL> @scripts/rac_sessions_by_instance.sql   # sessions following the service
```

## Notes & gotchas
- **11gR2 syntax** differs: `srvctl relocate service -d <db> -s <svc> -i <from> -t <to>`.
- A service must have the **target as a preferred or available** instance, or the
  relocate fails — check `srvctl config service` first.
- Relocation is not failover; for failover behavior, set the service's TAF/failover
  policy (`-failovertype`, `-failovermethod`) when you add it.
- After maintenance, relocate the service back to its preferred instance so the
  layout matches the documented design.

**Takeaway:** service relocation is the clean way to take a node out without an
application outage. Confirm placement, relocate, verify sessions followed — and
move it back when the node returns.
