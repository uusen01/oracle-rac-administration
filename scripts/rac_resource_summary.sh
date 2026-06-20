#!/usr/bin/env bash
# ============================================================================
# rac_resource_summary.sh
# Purpose      : Compact one-screen rollup of clusterware resources by state --
#                quickly answers "is anything not ONLINE?" across the cluster.
# Compatibility: Oracle Clusterware / GI 11gR2, 12c, 19c, 21c.
# Run as       : grid.
# Example      : ./rac_resource_summary.sh
# Expected     : All counts under ONLINE; zero OFFLINE/INTERMEDIATE/UNKNOWN.
# Sanitized    : generic resource names only.
# ============================================================================
set -o pipefail
GRID_HOME="${ORACLE_HOME:-/u01/app/19.0.0/grid}"
CRSCTL="$GRID_HOME/bin/crsctl"

echo "=================== RESOURCE STATE SUMMARY =========================="
"$CRSCTL" status resource -t 2>/dev/null \
  | awk '/^ora\./{res=$1} /ONLINE|OFFLINE|INTERMEDIATE|UNKNOWN/{
        for(i=1;i<=NF;i++){if($i ~ /ONLINE|OFFLINE|INTERMEDIATE|UNKNOWN/)s[$i]++}}
      END{for(k in s) printf "  %-14s %d\n", k, s[k]}'

echo
echo "=================== ANYTHING NOT ONLINE ============================="
"$CRSCTL" status resource -t 2>/dev/null \
  | grep -E "OFFLINE|INTERMEDIATE|UNKNOWN" || echo "  (none -- all resources ONLINE)"

echo
echo "-- Read: a healthy cluster shows only ONLINE states and an empty"
echo "-- 'not online' list. Any OFFLINE/INTERMEDIATE resource named here is the"
echo "-- exact thing to drill into with 'crsctl status resource <name> -t' and"
echo "-- the relevant runbook (ASM, listener/SCAN, instance, or service)."
