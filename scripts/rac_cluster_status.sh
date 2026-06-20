#!/usr/bin/env bash
# ============================================================================
# rac_cluster_status.sh
# Purpose      : Cluster-wide health at a glance -- CRS up, node membership,
#                and the state of every clusterware resource (ora.* targets).
# Compatibility: Oracle Clusterware / Grid Infrastructure 11gR2, 12c, 19c, 21c.
# Run as       : grid (GI home owner). Requires $ORACLE_HOME (Grid) + PATH set.
# Example      : ./rac_cluster_status.sh
# Expected     : "CRS-4537: Cluster Ready Services is online" on all nodes;
#                all ora.* resources ONLINE on their target nodes.
# Sanitized    : racnode1 / racnode2 / ORCL_RAC -- fictional names only.
# ============================================================================
set -o pipefail
GRID_HOME="${ORACLE_HOME:-/u01/app/19.0.0/grid}"
CRSCTL="$GRID_HOME/bin/crsctl"
OLSNODES="$GRID_HOME/bin/olsnodes"

echo "=================== CLUSTER NODES (olsnodes -s -t) ==================="
"$OLSNODES" -s -t

echo
echo "=================== CRS STACK STATUS (per node) ====================="
"$CRSCTL" check cluster -all

echo
echo "=================== CLUSTER RESOURCES (crsctl stat res -t) =========="
"$CRSCTL" status resource -t

echo
echo "-- Read: every node should show Active/Online membership; the CRS stack"
echo "-- (CRS, CSS, EVM) should be online on all nodes; and all ora.* resources"
echo "-- (ASM, DATA/FRA diskgroups, listeners, SCAN, VIPs, DB instances, services)"
echo "-- should be ONLINE on their target nodes. An OFFLINE or INTERMEDIATE"
echo "-- resource, or a missing node, is the first thing to investigate."
