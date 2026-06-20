<p align="center">
  <img src="screenshots/oracle-rac-administration-banner.png" width="100%">
</p>

# Oracle RAC Administration

A focused toolkit of **monitoring scripts and operational runbooks** for
administering Oracle **Real Application Clusters (RAC)** — cluster and database
status, services, ASM diskgroups, the interconnect, and cross-instance blocking,
plus the procedures for **rolling maintenance, service relocation, node-eviction
triage, ASM troubleshooting, and SCAN/listener problems**.

RAC is where availability and infrastructure meet, and it's exactly the scope of
senior, remote DBA roles. This repository shows how a Senior DBA actually runs a
cluster: **confirm cluster health with `crsctl`, manage the database layer with
`srvctl`, maintain node-by-node without an outage, and find the root cause when a
node leaves.**

---

## Purpose

A cluster doesn't fail loudly — it degrades. A diskgroup unmounts on one node, a
service stops cross-registering, the interconnect starts dropping blocks, a node
gets evicted at 2 a.m. The scripts here answer the cluster's health questions in
seconds (from the OS with `crsctl`/`srvctl`/`asmcmd` and from the database with
`GV$` views), and the runbooks turn those answers into rehearsed procedures any DBA
can follow during maintenance or an incident.

---

## Supported versions

| Oracle version | Status |
|---|---|
| Oracle Database / GI **11gR2** | ✅ Supported (11gR2 `srvctl` syntax noted inline) |
| Oracle Database / GI **12c** | ✅ Supported (Flex ASM / Flex Cluster aware) |
| Oracle Database / GI **19c** | ✅ Supported |
| Oracle Database / GI **21c** | ✅ Supported |

Scripts use Clusterware tools and `GV$` views stable across these releases. Where
syntax differs by version (e.g., service relocation `-i/-t` on 11gR2 vs.
`-oldinst/-newinst` on 12c+), the alternative is noted in the script.

---

## RAC scope

| Area | Covered |
|---|---|
| Clusterware | `crsctl` — stack health, node membership, `ora.*` resources |
| Database layer | `srvctl` — database, instances, services, listeners, SCAN |
| Storage | **ASM** diskgroup space, redundancy (`USABLE_FILE_MB`), rebalance, disks |
| Networking | Cluster **interconnect** (Cache Fusion) and **SCAN/listener** flow |
| Maintenance | **Rolling patching** and **service relocation** (no-outage node drain) |
| Incidents | **Node eviction** triage, cross-instance blocking, ASM problems |

---

## ⚠️ Disclaimer — sanitized & fictional by design

All scripts, sample outputs, and runbooks are **fully sanitized**. They contain
**no** real hostnames, IP addresses, ports, service names, DBIDs, SIDs,
schema/user names, or employer/company data. Node, database, service, and
diskgroup names (`racnode1`, `racnode2`, `ORCL_RAC`, `ORCL_RAC1`/`2`,
`APP_SERVICE`, `RPT_SERVICE`, `+DATA`, `+FRA`, `SCAN_LISTENER`) and every value are
**fictional**, written to show what an operation looks like and how to read it.

Interconnect IPs are shown as placeholders. **Cluster start/stop, patching, and
storage changes are high-impact** — validate every step in a non-production
environment and apply under your own change-control process.

---

## Repository structure

```
oracle-rac-administration/
├── README.md
├── LICENSE
├── .gitignore
├── banner.png
├── scripts/             # 10 scripts: 5 shell (crsctl/srvctl/asmcmd) + 5 SQL (GV$)
├── runbooks/            # 8 operational, reference, and troubleshooting procedures
├── sample_outputs/      # fictional, sanitized example output for every script
└── screenshots/         # sanitized terminal captures — see "Operational Screenshots"
```

---

## Script index

Shell scripts run as **grid** or **oracle**; SQL scripts run `AS SYSDBA` (ASM check
as `SYSASM`).

| Script | Type | What it answers |
|---|---|---|
| [`rac_cluster_status.sh`](scripts/rac_cluster_status.sh) | crsctl/olsnodes | Cluster up? nodes Active? all `ora.*` resources ONLINE? |
| [`rac_resource_summary.sh`](scripts/rac_resource_summary.sh) | crsctl | Compact rollup — is anything NOT online? |
| [`rac_database_status.sh`](scripts/rac_database_status.sh) | srvctl | DB config + which instances are running, where |
| [`rac_services_status.sh`](scripts/rac_services_status.sh) | srvctl | Service placement and preferred/available instances |
| [`rac_service_relocation.sh`](scripts/rac_service_relocation.sh) | srvctl | Relocate a service between instances (drain a node) |
| [`rac_instance_status.sql`](scripts/rac_instance_status.sql) | GV$ | Every instance, host, status, uptime |
| [`rac_sessions_by_instance.sql`](scripts/rac_sessions_by_instance.sql) | GV$ | Session balance across instances and services |
| [`rac_asm_diskgroup_check.sql`](scripts/rac_asm_diskgroup_check.sql) | V$ASM | Diskgroup space, redundancy, rebalance, failed disks |
| [`rac_interconnect_check.sql`](scripts/rac_interconnect_check.sql) | GV$ | Private interconnect in use + Cache Fusion latency |
| [`rac_blocking_sessions.sql`](scripts/rac_blocking_sessions.sql) | GV$ | Cross-instance blocker → waiter chains |

A sanitized, annotated sample run of every script is in
[`sample_outputs/`](sample_outputs/).

---

## Runbook index

| Runbook | Use it to… |
|---|---|
| [RAC Daily Health Check](runbooks/RAC%20Daily%20Health%20Check.md) | Run the start-of-shift cluster/instance/service/storage/interconnect pass |
| [CRSCTL Command Reference](runbooks/CRSCTL%20Command%20Reference.md) | Manage the clusterware stack, nodes, and resources |
| [SRVCTL Command Reference](runbooks/SRVCTL%20Command%20Reference.md) | Manage databases, instances, services, listeners, SCAN |
| [Rolling Patch Procedure](runbooks/Rolling%20Patch%20Procedure.md) | Apply a Release Update node-by-node with no service outage |
| [Service Relocation Procedure](runbooks/Service%20Relocation%20Procedure.md) | Move a service to drain a node or rebalance load |
| [Node Eviction Troubleshooting](runbooks/Node%20Eviction%20Troubleshooting.md) | Find the root cause when Clusterware evicts a node |
| [ASM Diskgroup Troubleshooting](runbooks/ASM%20Diskgroup%20Troubleshooting.md) | Resolve unmounted diskgroups, space/redundancy, failed disks |
| [RAC Listener and SCAN Troubleshooting](runbooks/RAC%20Listener%20and%20SCAN%20Troubleshooting.md) | Fix "can't connect" — SCAN, listeners, registration |

---

## How a RAC cluster fits together

```
        racnode1                         racnode2          <- cluster nodes (olsnodes)
   ┌───────────────┐                 ┌───────────────┐
   │  ORCL_RAC1    │   interconnect  │  ORCL_RAC2    │      <- instances (GV$INSTANCE)
   │  (instance)   │ ◄═ Cache Fusion═► (instance)    │
   └───────┬───────┘                 └───────┬───────┘
           └───────────────┬─────────────────┘
                    ┌───────▼────────┐
                    │   ASM: +DATA   │  +FRA               <- shared storage (V$ASM_DISKGROUP)
                    └────────────────┘
   clients ─► SCAN (3 VIPs) ─► SCAN listeners ─► node listeners ─► least-loaded instance
                    │
              crsctl (Clusterware: ora.* resources)   srvctl (DB / services)
```

---

## Usage instructions

**Prerequisites:** OS access as **grid** (clusterware) and **oracle** (database)
with the Grid/RDBMS `$ORACLE_HOME` and `PATH` set; SQL\*Plus / SQLcl for the SQL
scripts (`SYSDBA`, or `SYSASM` for the ASM check).

**Daily pass:**
```
# as grid:
$ ./scripts/rac_cluster_status.sh
$ ./scripts/rac_resource_summary.sh
# as oracle:
$ ./scripts/rac_database_status.sh ORCL_RAC
$ ./scripts/rac_services_status.sh ORCL_RAC
SQL> @scripts/rac_instance_status.sql
SQL> @scripts/rac_asm_diskgroup_check.sql
SQL> @scripts/rac_interconnect_check.sql
```
Full sequence and "what good looks like" in the
[RAC Daily Health Check](runbooks/RAC%20Daily%20Health%20Check.md).

---

## Operational Screenshots (Proof of Work)

Scripts describe intent; these show the work. Real terminal sessions from a
sanitized lab cluster (`racnode1` / `racnode2`, database `ORCL_RAC`), covering the
healthy baseline, a no-outage service relocation, ASM storage health, and a
node-eviction triage. Every value is fictional — no hostnames, IPs, services, or
company data. The point is the **judgment**: confirm the baseline, maintain
node-by-node without an outage, and trace an eviction to its real cause.

---

### 1 · The cluster baseline (`crsctl status resource -t`)

![crsctl status resource -t on ORCL_RAC showing both nodes and all ora.* resources ONLINE](screenshots/cluster_status.png)

**What it demonstrates.** The single most recognizable RAC view — every
clusterware resource (diskgroups, ASM, SCAN/VIPs, both DB instances, the service)
ONLINE on both nodes.

**Why a senior DBA cares.** This one screen is the cluster's vital signs. Reading
it top to bottom — and knowing what *should* be ONLINE where — is the difference
between "the cluster is up" and "I've verified every layer is up."

**Action that should follow.** If all green, you have a clean baseline to start a
shift or a maintenance window. Any `OFFLINE`/`INTERMEDIATE` resource is the exact
thing to drill into with `crsctl status resource <name> -t` and the matching
runbook.

---

### 2 · The database layer (`srvctl status database -d ORCL_RAC -v`)

![srvctl status and config for ORCL_RAC showing both instances Open on their nodes with AUTOMATIC management](screenshots/srvctl_database_status.png)

**What it demonstrates.** Both instances (`ORCL_RAC1`, `ORCL_RAC2`) running and
`Open` on their nodes, with the registered configuration (instances, policy,
role).

**Why a senior DBA cares.** `crsctl` shows clusterware; `srvctl` shows the database
that runs on it. Fluency with both — and knowing AUTOMATIC management means CRS
restarts the DB on boot — signals real RAC operations experience.

**Action that should follow.** Both `Open` = healthy. An "instance is not running"
line is the headline for a node/instance incident — pivot to `crsctl` and the
cluster alert log.

---

### 3 · No-outage maintenance (`srvctl relocate service`)

![srvctl relocate service moving APP_SERVICE from ORCL_RAC1 to ORCL_RAC2, before and after](screenshots/service_relocation.png)

**What it demonstrates.** Moving `APP_SERVICE` from `ORCL_RAC1` to `ORCL_RAC2`
cleanly — the controlled way to drain a node before patching or a reboot.

**Why a senior DBA cares.** This is how RAC delivers on its promise: with
FAN/FCF-aware clients, the relocation drains and re-establishes connections
transparently, so a node can be taken out with **no application outage**.

**Action that should follow.** Relocate services off the node, do the maintenance,
verify the node rejoined (`cluster_status`), then relocate services back to their
preferred instances. See
[Service Relocation Procedure](runbooks/Service%20Relocation%20Procedure.md).

---

### 4 · Shared-storage health (`rac_asm_diskgroup_check.sql`)

![ASM diskgroup check on +DATA and +FRA showing usage, redundancy, and positive USABLE_GB with no failed disks](screenshots/asm_diskgroup_check.png)

**What it demonstrates.** `+DATA` and `+FRA` mounted, with the number that actually
matters for redundancy — `USABLE_GB`, the free space remaining *after* reserving
enough to survive a disk failure.

**Why a senior DBA cares.** Reading raw free space isn't enough on NORMAL/HIGH
redundancy. A senior DBA watches `USABLE_FILE_MB`: if it goes negative, the
diskgroup can no longer tolerate a failed disk — a silent loss of protection.

**Action that should follow.** Positive `USABLE_GB` and no failed disks = healthy.
As it approaches zero, add disks before you lose redundancy. Any non-ONLINE disk
goes to [ASM Diskgroup Troubleshooting](runbooks/ASM%20Diskgroup%20Troubleshooting.md).

---

### 5 · Node-eviction root cause (`gv$instance` + interconnect)

![Node eviction triage showing a restarted instance on racnode2 plus rising interconnect latency pointing at the private network](screenshots/node_eviction_triage.png)

**What it demonstrates.** `ORCL_RAC2` restarted at 09:42 while `racnode1` has 16
days of uptime — node 2 was evicted. Interconnect block-receive times were spiking
just before, and the CSS log shows a missed network heartbeat.

**Why a senior DBA cares.** An eviction is a *symptom*; Clusterware fenced the node
to protect data. The value is finding *why* — and here the evidence points
squarely at the **interconnect**, not a database fault.

**Action that should follow.** Pin the timestamp, read the CSS log, classify the
cause (interconnect / voting disk / CPU starvation), and fix the root cause — here,
the private network (NIC/HAIP/switch). See
[Node Eviction Troubleshooting](runbooks/Node%20Eviction%20Troubleshooting.md).

---

> **All screenshots are fully sanitized and fictional.** Names like `racnode1`,
> `racnode2`, `ORCL_RAC`, `+DATA`, `+FRA`, `APP_SERVICE`, and all values are
> illustrative demo data — no production, employer, or confidential information is
> shown. Each capture mirrors the annotated output in
> [`sample_outputs/`](sample_outputs/), where every example ends with a **"Read:"**
> note explaining the finding and the action.

---

## Future enhancements

- **`opatchauto` GI+RDBMS** combined rolling-patch runbook with multi-node timing.
- **Flex ASM / Flex Cluster** monitoring notes (ASM cardinality, leaf/hub).
- **Server pools & policy-managed databases** (`srvctl` server-pool operations).
- **OCR / voting disk** maintenance runbook (backup, move, replace).
- **Application Continuity / TAF** configuration cookbook for transparent failover.
- **Cluster health monitor (CHM) / TFA** collection guide for incident evidence.

---

## Related repositories

Part of a broader Oracle DBA portfolio (github.com/uusen01):
`oracle-rman-scripts` · `oracle-patching-runbooks` · `oracle-performance-tuning` ·
`oracle-cdb-pdb-administration` · `oracle-health-checks` · `oracle-dba-runbooks` ·
`oracle-goldengate-configs` · `oracle-dataguard-runbooks`.

---

## License

Released under the [MIT License](LICENSE) — free to use, adapt, and share with
attribution.
