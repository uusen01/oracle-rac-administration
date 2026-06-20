#!/usr/bin/env bash
# ============================================================================
# rac_database_status.sh
# Purpose      : Database-level RAC status via SRVCTL -- config, running
#                instances, and database state across the cluster.
# Compatibility: Oracle RAC 11gR2, 12c, 19c, 21c.
# Run as       : oracle (RDBMS home owner).
# Example      : ./rac_database_status.sh ORCL_RAC
# Expected     : Each instance OPEN on its node; database "is running".
# Sanitized    : ORCL_RAC / racnode1 / racnode2 -- fictional names only.
# ============================================================================
set -o pipefail
DB="${1:-ORCL_RAC}"
ORACLE_HOME="${ORACLE_HOME:-/u01/app/oracle/product/19.0.0/dbhome_1}"
SRVCTL="$ORACLE_HOME/bin/srvctl"

echo "=================== DATABASE CONFIG (srvctl config) ================="
"$SRVCTL" config database -d "$DB"

echo
echo "=================== DATABASE STATUS (srvctl status) ================="
"$SRVCTL" status database -d "$DB" -v

echo
echo "-- Read: 'config' shows the registered instances, spfile, and policy;"
echo "-- 'status -v' shows which instances are running and on which node. All"
echo "-- instances should be 'Open'. An instance 'not running' is the headline"
echo "-- for a node or instance problem -- correlate with rac_cluster_status.sh."
