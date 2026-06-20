# Screenshots

Optional terminal captures (crsctl / srvctl / SQL*Plus / asmcmd) used in the main
README and for portfolio presentation. Images are not required for the scripts and
runbooks to be useful — they exist to show recruiters and hiring managers real RAC
operations at a glance.

## Capture guidance

- Run commands against a **non-production / lab** RAC cluster and capture the
  terminal output (dark theme, monospaced font, wide enough that output doesn't
  wrap).
- **Sanitize before capturing.** Confirm no real hostnames, IPs, service names,
  DBIDs, SIDs, schema/user names, or company identifiers appear. Use fictional
  names only (`racnode1`, `racnode2`, `ORCL_RAC`, `+DATA`, `+FRA`, `APP_SERVICE`,
  `SCAN_LISTENER`), as in `sample_outputs/`.
- Save as PNG named to match the action, e.g. `cluster_status.png`,
  `asm_diskgroup_check.png`.

## Recommended screenshots (highest portfolio signal first)

1. **`cluster_status.png`** — `crsctl status resource -t` showing both nodes and
   all `ora.*` resources ONLINE. The instantly recognizable "I run RAC" view.
2. **`srvctl_database_status.png`** — `srvctl status database -d ORCL_RAC -v`
   showing both instances running on their nodes. Database-layer fluency.
3. **`service_relocation.png`** — `srvctl relocate service` before/after, moving a
   service between instances. Demonstrates controlled, no-outage maintenance.
4. **`asm_diskgroup_check.png`** — diskgroup usage with `USABLE_FILE_MB` /
   redundancy. Signals you understand shared-storage health, not just space.
5. **`node_eviction_triage.png`** — `gv$instance` showing a restarted instance
   (eviction timestamp) plus the interconnect check. Recovery/triage judgment —
   the scenario panels probe hardest.

Five well-chosen, sanitized screenshots beat capturing everything. The
`cluster_status` + `srvctl_database_status` pair establishes baseline competence;
`service_relocation` + `node_eviction_triage` show maintenance and incident skill.
