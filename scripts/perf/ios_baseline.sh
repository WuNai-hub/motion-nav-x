#!/bin/bash
# iOS 全量基线：持启动锁串行测量 10 款（自动轮播 auto=1200）
source "$(dirname "$0")/lib.sh"
(
  flock -w 1800 "$LOCK" || { echo "LOCK_TIMEOUT"; exit 9; }
  set_debug true
  trap 'set_debug false' EXIT
  echo "=== HOST LOAD ==="; uptime
  echo "=== DEBUG ==="; get_debug
  for v in "${VARIANTS[@]}"; do
    "$PERF_DIR/ios_measure.sh" "$v" 10 "base_$v"
    sleep 4
  done
  echo "=== HOST LOAD END ==="; uptime
)
echo "IOS_BASELINE_DONE"
