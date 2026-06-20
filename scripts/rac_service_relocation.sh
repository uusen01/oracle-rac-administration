#!/usr/bin/env bash
# ============================================================================
# rac_service_relocation.sh
# Purpose      : Relocate a RAC service from one instance to another (planned
#                rebalancing, or restoring a service after a node event).
#                Shows status before, relocates, and verifies after.
# Compatibility: Oracle RAC 11gR2, 12c, 19c, 21c.
# Run as       : oracle.
# Example      : ./rac_service_relocation.sh ORCL_RAC APP_SERVICE ORCL_RAC1 ORCL_RAC2
#                (db, service, from-instance, to-instance)
# Expected     : Service moves from the source to the target instance.
# Sanitized    : ORCL_RAC / APP_SERVICE / ORCL_RAC1 / ORCL_RAC2 -- fictional.
# ============================================================================
set -euo pipefail
DB="${1:?db}"; SVC="${2:?service}"; FROM="${3:?from-instance}"; TO="${4:?to-instance}"
ORACLE_HOME="${ORACLE_HOME:-/u01/app/oracle/product/19.0.0/dbhome_1}"
SRVCTL="$ORACLE_HOME/bin/srvctl"

echo "=== BEFORE ==="; "$SRVCTL" status service -d "$DB" -s "$SVC"

echo "=== RELOCATING $SVC : $FROM -> $TO ==="
"$SRVCTL" relocate service -d "$DB" -s "$SVC" -oldinst "$FROM" -newinst "$TO" -force
# 11gR2 syntax note: -d/-s/-i/-t ; 12c+ uses -oldinst/-newinst as above.

echo "=== AFTER ==="; "$SRVCTL" status service -d "$DB" -s "$SVC"

echo
echo "-- Read: the service should now report running on the target instance."
echo "-- Relocation drains and re-establishes connections; with FAN/FCF-aware"
echo "-- clients the move is transparent. Use this to rebalance load or to bring"
echo "-- a service back onto a recovered node after an eviction."
