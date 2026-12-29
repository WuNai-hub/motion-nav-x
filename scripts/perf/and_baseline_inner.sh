#!/bin/bash
source "$(dirname "$0")/lib.sh"
set_debug true
trap 'set_debug false' EXIT
echo "=== ENSURE ANDROID ==="
SER=$(ensure_android) || { echo "ANDROID_ENSURE_FAILED"; exit 3; }
echo "AND_SERIAL=$SER"
echo "=== HOST LOAD ==="; uptime
echo "=== DEBUG ==="; get_debug
for v in "${VARIANTS[@]}"; do
  "$PERF_DIR/and_measure.sh" "$v" 10 "base_$v"
  sleep 4
done
echo "=== HOST LOAD END ==="; uptime
