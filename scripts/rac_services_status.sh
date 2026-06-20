#!/usr/bin/env bash
# ============================================================================
# rac_services_status.sh
# Purpose      : Show RAC database services -- their preferred/available
#                instances and where each is currently running. Critical for
#                connectivity and for confirming services after a node event.
# Compatibility: Oracle RAC 11gR2, 12c, 19c, 21c.
# Run as       : oracle.
# Example      : ./rac_services_status.sh ORCL_RAC
# Expected     : APP_SERVICE running on its preferred instance(s).
# Sanitized    : APP_SERVICE / ORCL_RAC -- fictional names only.
# ============================================================================
set -o pipefail
DB="${1:-ORCL_RAC}"
ORACLE_HOME="${ORACLE_HOME:-/u01/app/oracle/product/19.0.0/dbhome_1}"
SRVCTL="$ORACLE_HOME/bin/srvctl"

echo "=================== SERVICE CONFIG (srvctl config service) =========="
"$SRVCTL" config service -d "$DB"

echo
echo "=================== SERVICE STATUS (srvctl status service) =========="
"$SRVCTL" status service -d "$DB"

echo
echo "-- Read: each service lists Preferred and Available instances. After a"
echo "-- node eviction or instance failure, a service should have failed over"
echo "-- to an Available instance -- confirm it is running SOMEWHERE. A service"
echo "-- that is not running anywhere is an application outage; relocate it"
echo "-- (see rac_service_relocation.sh / Service Relocation Procedure.md)."
