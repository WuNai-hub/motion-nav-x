#!/bin/bash
# Android 单款测量：确保专用 AVD 在线 → launch(auto=1200) → 等 onLoad → 采 N 秒 → 截图 → kill CLI
# usage: and_measure.sh <variant> [seconds] [tag]
source "$(dirname "$0")/lib.sh"
V="$1"; SECS="${2:-10}"; TAG="${3:-$V}"
LOG="$WORK_DIR/and_${TAG}.log"
SHOT="$WORK_DIR/and_${TAG}.png"
Q="variant=${V}&auto=1200"

SER=$(ensure_android) || { echo "ANDROID_NOT_READY"; exit 3; }
echo "using $SER"

cd "$PROJ"
"$CLI" launch app-android --project "$PROJ" --deviceId "$SER" \
  --pagePath /pages/index/index --pageQuery "$Q" > "$LOG" 2>&1 &
PID=$!
READY=0; ENTERED=0
for i in $(seq 1 300); do
  if grep -q "应用【motion-nav-x】已启动\|项目 \[motion-nav-x\] 已启动" "$LOG" 2>/dev/null; then READY=1; break; fi
  if grep -q "已停止运行\|编译失败\|Build failed\|FAILURE:" "$LOG" 2>/dev/null; then break; fi
  if ! kill -0 $PID 2>/dev/null; then break; fi
  sleep 1
done
if [ "$READY" != "1" ]; then
  echo "ANDROID_LAUNCH_FAILED $TAG"; grep -n "error\|Error\|报错\|失败\|已停止\|FAILURE" "$LOG" | tail -25
  kill $PID 2>/dev/null; exit 1
fi
if ! head -3 "$LOG" | grep -q "项目 motion-nav-x 开始编译"; then
  echo "WRONG_PROJECT $TAG"; kill $PID 2>/dev/null; exit 2
fi
for i in $(seq 1 40); do
  if grep -q "\[demo\] onLoad" "$LOG" 2>/dev/null; then ENTERED=1; break; fi
  sleep 0.5
done
sleep 5
python3 -c "import time; time.sleep(float('$SECS'))"
adb -s "$SER" exec-out screencap -p > "$SHOT"
kill $PID 2>/dev/null; wait $PID 2>/dev/null
AVGS=$(parse_avgs "$LOG" | tr '\n' ' ')
MED=$(parse_avgs "$LOG" | steady_median)
echo "ANDROID_MEASURE $TAG ser=$SER entered=$ENTERED steady_median=${MED} (skip-first,last5) all=[$AVGS] log=$LOG shot=$SHOT"
grep -n "mx-nav-err\|Error\|Exception" "$LOG" | head -5
