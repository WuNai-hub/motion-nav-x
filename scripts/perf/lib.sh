#!/bin/bash
# motion-nav-x 性能采集公共库（工作根 /tmp/mx-nav-perf，脚本安装副本见 README）
export PATH=$PATH:$HOME/Library/Android/sdk/platform-tools

# 工程根：优先 MX_PROJ；否则按「脚本位于仓库 scripts/perf」推导。
if [ -n "$MX_PROJ" ]; then
  PROJ="$MX_PROJ"
else
  PROJ="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
fi
if [ ! -d "$PROJ/uni_modules/dange-mx-bottom-nav" ]; then
  echo "请设置 MX_PROJ 指向 motion-nav-x 仓库根（当前解析为 $PROJ）" >&2
  exit 4
fi
# 设备标识只经环境变量注入，不写入仓库文件。
IOS_UDID="${MX_IOS_UDID:?请设置 MX_IOS_UDID 指向 iPhone 模拟器}"
AVD_NAME="${MX_AVD_NAME:?请设置 MX_AVD_NAME 指向专用 Android AVD}"
PERF_DIR=/tmp/mx-nav-perf
WORK_DIR=/tmp/mx-nav-perf/work
LOCK=$PERF_DIR/launch.lock
export PATH="$PERF_DIR:$PATH"
CLI=/Applications/HBuilderX.app/Contents/MacOS/cli
UVUE=$PROJ/uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue

VARIANTS=(expand island line lens flip orbit drawer spot split ink)

mkdir -p "$WORK_DIR"

# 目标 AVD 名严格匹配（可用 MX_AVD_NAME 覆盖）；端口以 adb devices 为准
detect_and_serial() {
  local ser n
  for ser in $(adb devices 2>/dev/null | awk '/emulator-/{print $1}'); do
    n=$(timeout 5 adb -s "$ser" emu avd name 2>/dev/null | head -1 | tr -d '\r')
    if [ "$n" = "$AVD_NAME" ]; then echo "$ser"; return 0; fi
  done
  return 1
}

if [ -z "$AND_SERIAL" ]; then
  AND_SERIAL=$(detect_and_serial)
fi
export AND_SERIAL

# 启动专用 AVD（若未运行）
ensure_android() {
  if [ -z "$AND_SERIAL" ] || ! adb devices | grep -q "$AND_SERIAL"; then
    cd "$HOME/Library/Android/sdk/emulator"
    nohup ./emulator -avd "$AVD_NAME" -no-snapshot-save -no-audio -gpu swiftshader_indirect \
      > "$PERF_DIR/emulator.log" 2>&1 < /dev/null &
    disown
  fi
  local ser
  for i in $(seq 1 180); do
    ser=$(detect_and_serial)
    if [ -n "$ser" ]; then
      export AND_SERIAL="$ser"
      local st
      st=$(timeout 5 adb -s "$ser" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
      if [ "$st" = "1" ]; then echo "$ser"; return 0; fi
    fi
    sleep 3
  done
  return 1
}

# 设置 DEBUG_PERF / DEBUG_LOG（测量时 true，交付前 false）
export MX_UVUE_PATH="$UVUE"
set_debug() {
  local val="$1"
  python3 - "$val" <<'PY'
import sys, re, os
p = os.environ['MX_UVUE_PATH']
s = open(p).read()
v = 'true' if sys.argv[1] == 'true' else 'false'
s = re.sub(r'const DEBUG_PERF = (true|false)', 'const DEBUG_PERF = ' + v, s)
s = re.sub(r'const DEBUG_LOG = (true|false)', 'const DEBUG_LOG = ' + v, s)
open(p, 'w').write(s)
PY
}

get_debug() {
  grep -o 'const DEBUG_PERF = \(true\|false\)' "$UVUE" | head -1
}

parse_avgs() {
  grep -o 'anim [0-9]*f [0-9.]*ms avg=[0-9.]*ms' "$1" 2>/dev/null | sed 's/.*avg=\([0-9.]*\)ms/\1/'
}

# 稳态中位数：按时间序剔除首条预热动画，取尾部 STEADY_TAIL 条的中位数（与 perf-report §10 口径一致）
steady_median() {
  local n="${STEADY_TAIL:-5}"
  python3 -c '
import sys
v=[float(x) for x in sys.stdin.read().split()]   # 保持时间序
n=int(sys.argv[1])
if len(v)<=1: print("NA")
else:
    tail=sorted(v[1:][-n:])
    m=len(tail)
    print(f"{tail[m//2]:.1f}" if m%2 else f"{(tail[m//2-1]+tail[m//2])/2:.1f}")
' "$n"
}

# 兼容旧调用：全部 avg 的中位数
median() {
  python3 -c '
import sys
v=sorted(float(x) for x in sys.stdin.read().split())
n=len(v)
if n==0: print("NA")
elif n%2: print(f"{v[n//2]:.1f}")
else: print(f"{(v[n//2-1]+v[n//2])/2:.1f}")
'
}
