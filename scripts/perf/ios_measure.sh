#!/bin/bash
# iOS 单款测量：launch(auto=1200) → 等 onLoad → 采 N 秒动画日志 → 截图 → kill CLI
# usage: ios_measure.sh <variant> [seconds] [tag]
source "$(dirname "$0")/lib.sh"
V="$1"; SECS="${2:-10}"; TAG="${3:-$V}"
LOG="$WORK_DIR/ios_${TAG}.log"
SHOT="$WORK_DIR/ios_${TAG}.png"
Q="variant=${V}&auto=1200"

cd "$PROJ"
"$CLI" launch app-ios --project "$PROJ" --deviceId "$IOS_UDID" --iosTarget simulator \
  --pagePath /pages/index/index --pageQuery "$Q" > "$LOG" 2>&1 &
PID=$!
READY=0; ENTERED=0
for i in $(seq 1 180); do
  if grep -q "已启动" "$LOG" 2>/dev/null; then READY=1; break; fi
  if grep -q "已停止运行\|代码编译报错\|编译失败\|WRONG_PROJECT" "$LOG" 2>/dev/null; then break; fi
  if ! kill -0 $PID 2>/dev/null; then break; fi
  sleep 1
done
if [ "$READY" != "1" ]; then
  echo "IOS_LAUNCH_FAILED $TAG"; grep -n "error\|报错\|失败\|已停止" "$LOG" | tail -20
  kill $PID 2>/dev/null; exit 1
fi
if ! head -3 "$LOG" | grep -q "项目 motion-nav-x 开始编译"; then
  echo "WRONG_PROJECT $TAG"; kill $PID 2>/dev/null; exit 2
fi
for i in $(seq 1 30); do
  if grep -q "\[demo\] onLoad" "$LOG" 2>/dev/null; then ENTERED=1; break; fi
  sleep 0.4
done
sleep 4.5
python3 -c "import time; time.sleep(float('$SECS'))"
xcrun simctl io "$IOS_UDID" screenshot "$SHOT" >/dev/null 2>&1
kill $PID 2>/dev/null; wait $PID 2>/dev/null
AVGS=$(parse_avgs "$LOG" | tr '\n' ' ')
MED=$(parse_avgs "$LOG" | steady_median)
echo "IOS_MEASURE $TAG entered=$ENTERED steady_median=${MED} (skip-first,last5) all=[$AVGS] log=$LOG shot=$SHOT"
grep -n "mx-nav-err\|Error\|Exception" "$LOG" | head -5
