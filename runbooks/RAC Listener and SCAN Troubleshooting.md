# RAC Listener & SCAN Troubleshooting

Connectivity problems in a RAC cluster usually come down to the **SCAN**, the
**SCAN listeners**, the **node (local) listeners**, or **service registration** —
not the database. Examples use `SCAN_LISTENER`, `racnode1` / `racnode2`,
`APP_SERVICE`, `ORCL_RAC`. Sanitized.

## How RAC connections flow
```
client --> SCAN name (3 VIPs, round-robin DNS) --> a SCAN listener
       --> redirect to the LOCAL listener on the least-loaded node running the service
       --> instance
```
A break anywhere in that chain looks like "can't connect."

## 1. Check the SCAN and listeners (as grid)
```
$ srvctl status scan                  # 3 SCAN VIPs, each ONLINE on a node
$ srvctl status scan_listener         # SCAN listeners running
$ srvctl status listener              # node listeners running
$ srvctl config scan                  # SCAN name + the 3 VIP addresses
$ lsnrctl status LISTENER_SCAN1       # services registered with a SCAN listener
```

## 2. Common problems and fixes
| Symptom | Likely cause | Fix |
|---|---|---|
| `ORA-12545` / intermittent connect | One SCAN VIP/listener down, or DNS returns <3 IPs | Start the SCAN resource; confirm DNS round-robins all 3 SCAN IPs |
| `ORA-12514` "service not known" | Service not registered with the listener | Confirm the service is running (`srvctl status service`); `ALTER SYSTEM REGISTER`; check `remote_listener` = SCAN |
| Connects only to one node | `remote_listener` not set / SCAN misconfig | Set `remote_listener='<scan>:1521'` on each instance so they cross-register |
| SCAN listener up, no services | Instances not cross-registering to SCAN | Verify `remote_listener`; `ALTER SYSTEM REGISTER` on each instance |
| Local listener down on a node | Listener resource OFFLINE | `srvctl start listener -n racnode2`; check listener log |

## 3. Verify the fix
```
$ lsnrctl status LISTENER_SCAN1       # APP_SERVICE now listed, status READY
$ ./scripts/rac_services_status.sh ORCL_RAC
```

## Key parameters
- `remote_listener` → the SCAN (so every instance registers its services with all
  SCAN listeners). `local_listener` → the node VIP listener.
- DNS (or GNS) must resolve the SCAN name to **three** IPs for load balancing/HA.

**Takeaway:** triage the chain in order — SCAN VIPs up? SCAN listeners up? service
registered (`remote_listener` = SCAN)? local listener up? `ORA-12514` is almost
always a registration problem, not a listener-down problem.
