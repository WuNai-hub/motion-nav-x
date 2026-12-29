#!/bin/bash
# Android 全量基线：持启动锁串行测量 10 款（自动轮播 auto=1200）
source "$(dirname "$0")/lib.sh"
flock -w 1800 "$LOCK" bash "$PERF_DIR/and_baseline_inner.sh"
echo "ANDROID_BASELINE_DONE rc=$?"
