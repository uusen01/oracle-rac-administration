# CRSCTL Command Reference (Clusterware)

`crsctl` manages **Oracle Clusterware / Grid Infrastructure** — the cluster stack,
nodes, and all `ora.*` resources. Run as **grid** (some stack commands need root).
Examples use `racnode1` / `racnode2`. Sanitized.

## Status & health
| Command | Shows |
|---|---|
| `crsctl check cluster -all` | CRS/CSS/EVM online on every node |
| `crsctl check crs` | The local node's stack |
| `crsctl status resource -t` | All resources, by node (the everyday view) |
| `crsctl status resource ora.DATA.dg -t` | One resource in detail |
| `crsctl status server -f` | Cluster servers and their state |
| `olsnodes -s -t` | Node membership (Active/Inactive, Pinned) |

## Start / stop the stack (root)
| Command | Effect |
|---|---|
| `crsctl stop cluster -n racnode1` | Stop the stack on one node (maintenance) |
| `crsctl start cluster -n racnode1` | Start the stack on one node |
| `crsctl stop crs` / `crsctl start crs` | Stop/start CRS on the local node |
| `crsctl disable crs` / `crsctl enable crs` | Prevent/allow CRS auto-start on boot |

## Resources
| Command | Effect |
|---|---|
| `crsctl start resource ora.FRA.dg -n racnode2` | Start a resource on a node |
| `crsctl stop resource <name> -n <node>` | Stop a resource |
| `crsctl relocate resource <name> -n <node>` | Move a resource to another node |

## Voting disk & OCR (read-only checks)
| Command | Shows |
|---|---|
| `crsctl query css votedisk` | Voting disks and their state |
| `ocrcheck` | OCR integrity and location |

> **Caution:** `crsctl stop crs -f` and OCR/votedisk *changes* are high-impact and
> usually root-owned — read-only checks are safe; mutating commands belong in a
> change window with a rollback.

**Takeaway:** `crsctl status resource -t` is the command you live in; learn to read
it top to bottom (diskgroups, ASM, listeners/SCAN, VIPs, instances, services), and
use the node-scoped start/stop/relocate forms for controlled maintenance.
