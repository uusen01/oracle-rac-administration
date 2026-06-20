# SRVCTL Command Reference (Database, Instances, Services)

`srvctl` manages the **RAC database layer** registered in Clusterware — databases,
instances, services, listeners, and VIPs. Run as the **owner of the relevant home**
(oracle for the DB, grid for listeners/SCAN). Examples use `ORCL_RAC`,
`ORCL_RAC1/2`, `APP_SERVICE`. Sanitized.

## Database
| Command | Effect |
|---|---|
| `srvctl status database -d ORCL_RAC -v` | Which instances are running, where |
| `srvctl config database -d ORCL_RAC` | Registered instances, spfile, policy |
| `srvctl start database -d ORCL_RAC` | Start all instances |
| `srvctl stop database -d ORCL_RAC -o immediate` | Stop all instances |

## Instances
| Command | Effect |
|---|---|
| `srvctl status instance -d ORCL_RAC -i ORCL_RAC1` | One instance's state |
| `srvctl start instance -d ORCL_RAC -i ORCL_RAC1` | Start one instance (rolling) |
| `srvctl stop instance -d ORCL_RAC -i ORCL_RAC1 -o immediate` | Stop one instance |

## Services
| Command | Effect |
|---|---|
| `srvctl status service -d ORCL_RAC` | Where each service runs |
| `srvctl config service -d ORCL_RAC` | Preferred/available instances, TAF |
| `srvctl start service -d ORCL_RAC -s APP_SERVICE` | Start a service |
| `srvctl stop service -d ORCL_RAC -s APP_SERVICE` | Stop a service |
| `srvctl relocate service -d ORCL_RAC -s APP_SERVICE -oldinst ORCL_RAC1 -newinst ORCL_RAC2` | Move a service (12c+ syntax) |
| `srvctl add service -d ORCL_RAC -s NEW_SVC -preferred ORCL_RAC1 -available ORCL_RAC2` | Create a service |

## Listeners, SCAN, VIPs
| Command | Shows / does |
|---|---|
| `srvctl status scan` / `srvctl status scan_listener` | SCAN VIPs / SCAN listeners |
| `srvctl status listener` | Node listeners |
| `srvctl config scan` | SCAN name and VIP addresses |

> **Version note:** 11gR2 service relocation uses `-d/-s/-i/-t`; 12c+ uses
> `-oldinst/-newinst`. The scripts in this repo use the 12c+ form with an inline
> 11gR2 note.

**Takeaway:** `srvctl` is how you do *controlled* RAC operations — stop one
instance for rolling maintenance, relocate a service to drain a node, or confirm
where services run after an event. Pair it with `crsctl` (clusterware) for the
full picture.
