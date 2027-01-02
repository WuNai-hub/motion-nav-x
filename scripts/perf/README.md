# scripts/perf —— 性能采集脚本说明

用于采集 motion-nav-x 10 款底部导航在模拟器上的**每帧重绘平均耗时**（`avg=<ms>`），并做静态截图 / 录屏抽帧。脚本默认把工作根放在 `/tmp/mx-nav-perf`，产出在 `/tmp/mx-nav-perf/work/`。

## 0. 安装与目录约定

仓库内脚本是源码副本；`lib.sh` 内部以 `/tmp/mx-nav-perf` 为工作根，且会调用 `$PERF_DIR/<script>`，因此先把脚本安装到该目录：

```bash
mkdir -p /tmp/mx-nav-perf
cp scripts/perf/*.sh scripts/perf/flock /tmp/mx-nav-perf/
```

| 常量（lib.sh） | 值 |
|---|---|
| `PROJ` | `MX_PROJ`（未设置时按脚本位于仓库 `scripts/perf` 推导） |
| `PERF_DIR` / `WORK_DIR` | `/tmp/mx-nav-perf` / `/tmp/mx-nav-perf/work` |
| `LOCK` | `/tmp/mx-nav-perf/launch.lock` |
| `IOS_UDID` | 环境变量 `MX_IOS_UDID`（iPhone 16 Pro / iOS 18.6 / dpr3；不写入仓库） |
| `AVD_NAME` | 环境变量 `MX_AVD_NAME`（专用 Android AVD 名；serial 自动识别） |

## 1. 启动锁机制

- 锁文件：`/tmp/mx-nav-perf/launch.lock`。
- 包装器：`scripts/perf/flock`（macOS 自带无 `flock`，用 Python `fcntl.flock` 实现）。
  - 用法：`flock [-w <timeoutSec>] <lockfile> <cmd...>`；
  - `-w` 超时返回退出码 9（输出 `LOCK_TIMEOUT`）；拿到锁后把 `pid/cmd` 写入锁文件，执行完释放。
- 批量脚本用子 shell 持锁串行跑 10 款，避免多实例并发污染帧耗时：

```bash
# ios_baseline.sh
( flock -w 1800 "$LOCK" || { echo LOCK_TIMEOUT; exit 9; }
  set_debug true
  trap 'set_debug false' EXIT
  for v in "${VARIANTS[@]}"; do "$PERF_DIR/ios_measure.sh" "$v" 10 "base_$v"; sleep 4; done )
```

- 单款脚本（`ios_measure.sh` / `and_measure.sh`）**不自行加锁、不切换 DEBUG**，需由调用方串行执行，并自行保证测量时 `DEBUG_PERF=true`、结束后复位（可 `source lib.sh; set_debug true; trap 'set_debug false' EXIT`）。

## 2. 脚本清单与用途

| 脚本 | 用途 | 示例 |
|---|---|---|
| `lib.sh` | 公共库：路径/设备、AVD 检测与启动、DEBUG 开关、日志解析、中位数 | 被其它脚本 `source`，不直接运行 |
| `ios_measure.sh` | iOS 单款测量：launch(`auto=1200`)→等 onLoad→采 N 秒动画日志→截图→kill CLI；打印稳态中位数与全部 avg | `./ios_measure.sh expand 10 mytag` |
| `and_measure.sh` | Android 单款测量：确保专用 AVD 在线→launch→等 onLoad→采 N 秒→截图→kill CLI | `./and_measure.sh expand 10 mytag` |
| `ios_baseline.sh` | iOS 全量基线：持锁串行测 10 款（tag `base_<id>`），起点/终点打印 uptime | `./ios_baseline.sh` |
| `and_baseline.sh` / `and_baseline_inner.sh` | Android 全量基线：`and_baseline.sh` 持锁调用 inner；inner 负责 ensure AVD、设 DEBUG、循环 10 款 | `./and_baseline.sh` |
| `flock` | 上述启动锁包装器 | `flock -w 1800 /tmp/mx-nav-perf/launch.lock bash ./ios_baseline.sh` |
| `rec.sh` | iOS 单款录屏 + ffmpeg 抽帧（过渡帧证据），输出 `/tmp/mx-nav-main/rec_<name>/f_%03d.png` | `./rec.sh flip "variant=flip&auto=1200" 6` |
| `sheet.py` | 把抽帧裁导航带并拼成对比图（PIL） | `python3 sheet.py flip 0 0 0 960 320 1 9999 1 4` |

参数说明：

- `ios_measure.sh <variant> [seconds] [tag]` / `and_measure.sh <variant> [seconds] [tag]`
  - `variant` 取 `expand island line lens flip orbit drawer spot split ink`；
  - `seconds` 默认 10；`tag` 默认同 variant，决定输出文件名 `<prefix>_<tag>.log/.png`。
- 产物命名：iOS 前缀 `ios_`，Android 前缀 `and_`；终态批次可用 `tag=final_ios_<id>` / `final_and_<id>` 便于区分。

## 3. 设备与工程约定

- **iOS**：设备经 `MX_IOS_UDID` 注入，建议固定为 iPhone 16 Pro 模拟器；不要指向其它模拟器/真机。
- **Android**：只操作 `MX_AVD_NAME` 指定的专用 AVD。`detect_and_serial()` 通过 `adb -s <serial> emu avd name` 严格匹配 AVD 名；未运行时 `ensure_android()` 以 `-gpu swiftshader_indirect -no-snapshot-save -no-audio` 启动。**不要触碰其它模拟器或真机。**
- **工程**：仅针对 `motion-nav-x`（可用 `MX_PROJ` 显式指定）；每次 launch 校验日志头「项目 motion-nav-x 开始编译」，防跑错工程。
- 页面参数：`--pageQuery "variant=<id>&auto=1200"`（另有 `theme=<JSON>`、`preset=dark|brand|auto`、`items=<JSON>`、`locale=`、`reducedMotion=1`、`durationScale=`、`safeArea=1`、`active=<key>`、`scroll=<px>`、`motion=false`）。

## 4. 调试开关与口径

- `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue` L70/L71：`DEBUG_PERF` / `DEBUG_LOG`，交付状态必须为 `false`。
- `set_debug true|false` 用正则切换这两个常量；批量脚本 `trap 'set_debug false' EXIT` 保证退出即复位。
- 测量口径：每条 `[mx-bottom-nav] anim <N>f <总ms>ms avg=<每帧ms>ms ...` 为一个动画的平均每帧耗时；**剔除首个预热动画**，取**尾部 5 条**的中位数（单位 ms/帧，与 `docs/perf-report.md` §10 一致）。
- 解析函数：`parse_avgs <log>`（提取全部 avg）、`steady_median`（剔除首条 + 末 5 条中位数，可用 `STEADY_TAIL` 覆盖）、`median`（全量中位数，兼容保留）。

## 5. 常见问题

- 首次静止态截图选中态残留：CLI 复用已存活页面实例；先 `adb -s <serial> shell am force-stop io.dcloud.uniappx`（Android）或重启 App 后再截。
- HBuilderX CLI 伴随一条无害 Python traceback：内部空参数 subprocess 调用，不影响编译/部署/日志。
- 锁超时：确认没有遗留的 launch 进程/其它任务持锁；`launch.lock` 内容含持锁 `pid/cmd`。
