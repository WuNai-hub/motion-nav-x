#!/bin/bash
# usage: rec.sh <name> <query> <seconds>
NAME="$1"; QUERY="$2"; SECS="${3:-6}"
DIR=/tmp/mx-nav-main; LOG="$DIR/rec_$NAME.log"
UDID="${MX_IOS_UDID:?请设置 MX_IOS_UDID 指向 iPhone 模拟器}"
OUT="$DIR/rec_$NAME.mp4"
rm -rf "$DIR/rec_$NAME"; mkdir -p "$DIR/rec_$NAME"
if [ -n "$MX_PROJ" ]; then PROJ="$MX_PROJ"; else PROJ="$(cd "$(dirname "$0")/../.." && pwd)"; fi
if [ ! -d "$PROJ/uni_modules/dange-mx-bottom-nav" ]; then echo "请设置 MX_PROJ 指向 motion-nav-x 仓库根" >&2; exit 4; fi
cd "$PROJ"
/Applications/HBuilderX.app/Contents/MacOS/cli launch app-ios --project "$PROJ" --deviceId $UDID --iosTarget simulator --pagePath /pages/index/index --pageQuery "$QUERY" > "$LOG" 2>&1 &
PID=$!
for i in $(seq 1 120); do
  if grep -q "\[demo\] onLoad" "$LOG" 2>/dev/null; then break; fi
  if grep -q "已停止运行\|代码编译报错" "$LOG" 2>/dev/null; then echo LAUNCH_FAILED; grep -n "报错\|error" "$LOG" | tail -5; kill $PID; exit 1; fi
  sleep 0.5
done
python3 -c "import time; time.sleep(4.5)"
xcrun simctl io $UDID recordVideo --codec=h264 --force "$OUT" > "$DIR/rec_$NAME.vlog" 2>&1 &
RPID=$!
sleep 0.8
python3 -c "import time; time.sleep(float('$SECS'))"
kill -INT $RPID 2>/dev/null; sleep 1.2; kill -9 $RPID 2>/dev/null
kill $PID 2>/dev/null; wait $PID 2>/dev/null
ffmpeg -v error -i "$OUT" -vf fps=30 "$DIR/rec_$NAME/f_%03d.png"
echo "REC_OK $NAME frames=$(ls $DIR/rec_$NAME | wc -l | tr -d ' ') enter=$(grep -c 'onLoad' $LOG)"
