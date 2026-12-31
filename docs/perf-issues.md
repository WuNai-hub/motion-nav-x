# motion-nav-x 性能问题台账

- 目标：Android 模拟器 10 款稳态均值 ≤ 20ms/帧（无款 > 25ms）；iOS 模拟器 10 款稳态均值 ≤ 40ms/帧（或同负载相对基线降幅 ≥ 25%，且首动画无 >1s 预热停顿）。
- 测量口径：`variant=<id>&auto=1200`，剔除首条预热动画后取**尾部 5 条** `[mx-bottom-nav] anim ... avg=` 的中位数（与 `docs/perf-report.md` §10 一致）；记录宿主 `uptime` load。
- 日志格式：`[mx-bottom-nav] anim <N>f <总ms>ms avg=<每帧ms>ms dest=<idx> canvas=<w>x<h> backing=<px>`
- 设备：iOS iPhone 16 Pro 模拟器（iOS 18.6 / dpr 3）；Android AVD（Pixel 7 / 1080×2400 / dpr 2.625 / Android 14）。
- 采集脚本：`scripts/perf/{lib.sh,ios_measure.sh,and_measure.sh,ios_baseline.sh,and_baseline.sh}`；启动串行锁 `本地临时工作目录/launch.lock`。

---

## 基线（首轮实测稳态中位数，ms/帧）

| 款 | iOS 基线 ms/帧 | Android 基线 ms/帧 |
|---|---|---|
| 01 expand | 63.5 | 26.9 |
| 02 island | 63.1 | 22.7 |
| 03 line | 56.5 | 24.4 |
| 04 lens | 46.0 | 22.0 |
| 05 flip | 82.6 | 28.1 |
| 06 orbit | 67.3 | 22.8 |
| 07 drawer | 66.8 | 25.8 |
| 08 spot | 113.3 | 52.5 |
| 09 split | 43.3 | 24.7 |
| 10 ink | 52.1 | 22.9 |

（历史区间记录：iOS 36–113ms、Android 21–52.5ms；首轮精确采集见下方「iOS/Android 实测基线」小节。）

---

## PERF-IOS-ALL-01
状态: verified（相对口径达标；绝对口径仅 08 spot 未达标，见「残余限制」）
平台/款型: ios-sim；variant=ALL
现象与指标: 优化前 10 款稳态中位数 43.3–113.3ms/帧（多数 > 40ms 验收线）；优化后 19.4–83.0ms/帧，9/10 款 ≤ 40ms，仅 08 spot 83.0ms 超线。
复现步骤: `cli launch app-ios --project <你的项目路径> --deviceId "$MX_IOS_UDID" --iosTarget simulator --pagePath /pages/index/index --pageQuery "variant=<id>&auto=1200"`；等 onLoad + 4.5s 后采集 10s 动画日志。
基线数据: expand 63.5 / island 63.1 / line 56.5 / lens 46.0 / flip 82.6 / orbit 67.3 / drawer 66.8 / spot 113.3 / split 43.3 / ink 52.1（稳态中位数，ms/帧）
根因: iOS 模拟器软件光栅 + 宿主高负载；每帧重绘像素量（backing 尺寸）与绘制调用数偏高，大面积渐变/多层阴影逐帧重建。
优化动作: ① 外层 view scale + canvas `RES_SCALE` 0.75→0.62（像素面积 −61.5%）；② 各款绘制调用优化（渐变缓存、颜色 LUT、阴影层数压缩、路径重建合并，明细见 PERF-BOTH-ALL-03）；③ `roundRectPath` 改三次贝塞尔修复 arcTo SIGABRT（PERF-IOS-ALL-04）。
修改后数据: expand 24.3 / island 27.8 / line 23.0 / lens 20.9 / flip 33.5 / orbit 32.1 / drawer 32.1 / spot 83.0 / split 19.4 / ink 21.4（稳态中位数 ms/帧；起点 load 6.7，窗口内负载最高 26）。相对基线全部 ≥25%（spot −26.7%），达到「同负载相对降幅 ≥25%」验收口径。
视觉回归: 10 款静止态对照 PASS（`docs/preview/内部归档图（未随仓库公开）`，meanAbs/NCC 明细见 perf-report §证据索引）；过渡帧 02/05/09/10 无白屏/残影（`docs/preview/transition_frames_final.jpg`）；贝塞尔圆角改动 meanAbs 0.001–0.009（噪声级）。
证据: `本地临时采集目录/ios_base_*.log`、`final_ios_*.log/.json`、`ios_r075_ios_*.log`、`ios_r062_ios_*.log`、`docs/preview/内部归档图（未随仓库公开）`、`docs/preview/transition_frames_final.jpg`
尝试记录: `RES_SCALE=0.65` 被 0.62 支配，未采用；canvas 自身 `transform-origin` 在 iOS 蒸汽模式不生效，改为外层 view 包装；冷启动预热无效已回退（PERF-BOTH-ALL-02）。

## PERF-AND-ALL-01
状态: blocked（阈值未达成）
平台/款型: android-emu；variant=ALL
现象与指标: 目标为 10 款稳态均值全部 ≤ 20ms 且无款 > 25ms；优化后终态中位约 19.3–23.7ms，7/10 款 > 20ms（无款 > 25ms），未过「全部 ≤ 20」判定线。
复现步骤: `cli launch app-android --project <你的项目路径> --deviceId <AVD serial> --pagePath /pages/index/index --pageQuery "variant=<id>&auto=1200"`，等 onLoad + 5s 采集 10s；专用 AVD（脚本按 AVD 名识别 serial）。
基线数据: expand 26.9 / island 22.7 / line 24.4 / lens 22.0 / flip 28.1 / orbit 22.8 / drawer 25.8 / spot 52.5 / split 24.7 / ink 22.9
根因: 模拟器 `swiftshader_indirect` 软件渲染 + 宿主负载波动；继续下调分辨率边际收益很小（像素 −32% 仅换 ~5–10% 帧耗时）；验证代理首测 orbit 33.3ms、drawer 26.2ms、flip 25.5ms 受负载离群偏高，复测回落（见修改后数据括注）。
优化动作: 同 PERF-IOS-ALL-01 的降分辨率 + 绘制调用优化 + 崩溃修复；Android 侧 04 关闭原生毛玻璃层、改用 canvas 半透明玻璃底。
修改后数据: expand 21.4 / island 21.0 / line 21.4 / lens 20.1 / flip ~23.5（复测 22.5/24.6）/ orbit ~20.1（复测 19.7/20.6）/ drawer ~22.2（复测 21.4/23.1）/ spot 23.7 / split 21.9 / ink 19.3（终点 load 6.8）。
视觉回归: 10 款静止态对照 PASS（`docs/preview/内部归档图（未随仓库公开）`）；`input tap` 命中正确（`docs/preview/android_tap_hit.jpg`）；总览滚动 PASS。
证据: `本地临时采集目录/vand_final_and_*.log`、`and_rec_and_{flip,orbit,drawer}_*.log`、`and_ab075_and_*.log`、`and_ab062_and_*.log`、`docs/preview/内部归档图（未随仓库公开）`
尝试记录: 判定 blocked。主因是模拟器软件渲染与宿主负载，组件绘制逻辑已压到边际收益很低的区间；不再以降分辨率为手段冲击 20ms 线。

## PERF-BOTH-ALL-02
状态: wontfix（已回退）
平台/款型: both；variant=ALL
现象与指标: 页面加载后首次切换动画 1.5–4.2s 才跑 3 帧（首动画 avg 高达 540ms/帧），首个合成/光栅开销落在用户可见的首帧。
复现步骤: 同上启动参数，观察日志首条 `anim` 行。
基线数据: 首动画 avg ≈ 541.6ms（01 expand，iOS 历史日志）；本轮 iOS expand 首动画 356.9ms、spot 804.5ms。
根因: 新建原生 canvas 层/首帧合成的冷启动开销；iOS 蒸汽模式启动期另有约 2.5–6s 的主线程/rAF 停摆，非组件可解。
优化动作: 挂载画完首帧后静默跑少量 rAF 预热帧（规范方案：6 帧），把首次合成开销挪到加载期。
修改后数据: 无可测收益（iOS 首动画 592→626ms 等，部分样本反而变慢）；代码已回退。
视觉回归: 不涉及（已回退）。
证据: `本地临时采集目录/ios_pre_expand.log`、`ios_post_expand.log`、`warm_*.log`、`本地临时工作目录/mx-bottom-nav.uvue.prewarm_base`
尝试记录: 结论——启动期停摆来自运行时/宿主而非组件绘制逻辑，预热无法消除；本项放弃。

## PERF-BOTH-ALL-03
状态: verified
平台/款型: both；variant=ALL
现象与指标: 每帧 backing = cssW×dpr（iPhone 3× → 1080×~266；Android 2.625× → 945×~xxx），像素量为帧耗时主因。
复现步骤: 日志 `canvas=` / `backing=` 字段。
基线数据: iOS backing 宽 1080（01 expand 1080×266）；Android backing 宽 945（03 line 945×282 等）。
根因: 渲染分辨率过高。
优化动作: 外层普通 view 布局 0.75×/0.62× + `transform: scale(1/RES_SCALE)`、`transform-origin: left top`；canvas 用显式 px 尺寸（iOS 蒸汽模式 canvas 自身 transform-origin 不生效，故变换放在外层 view）。最终 `RES_SCALE=0.62`。
修改后数据:
- iOS backing 宽 1080 → 810（0.75）→ 670（0.62）；同负载配对 A/B：expand 62.0→39.7ms（−36%）、flip 84.2→46.5ms（−45%），即 0.75 阶段约 −36%~−44%；0.75→0.62 阶段 expand 34.0→23.9ms（−30%）、island 38.8→28.4ms（−27%）、drawer 41.6→32.0ms（−23%），约 −26%。
- Android backing 宽 945 → 709（0.75）→ 586（0.62）；同负载配对 A/B：expand 26.5→25.0ms（−5.7%）、flip 28.5→26.5ms（−7.0%）、spot 28.4→25.6ms（−9.9%），约 −5%~−10%。
- 像素面积整体 −61.5%（两端一致）。
视觉回归: 降分辨率后静止态对照全部 PASS；缩放视觉拼图见 `docs/preview/内部归档图（未随仓库公开）`。
证据: `本地临时采集目录/ios_pre_res_*`、`ios_post_res_*`、`ios_r075_ios_*`、`ios_r062_ios_*`、`and_and_pre_res_*`、`and_and_post_res_*`、`and_r075_and_*`、`and_r062_and_*`、`docs/preview/内部归档图（未随仓库公开）`
尝试记录: `RES_SCALE=0.65` 被 0.62 支配，未采用；历史曾直接对 canvas 加 transform-origin 失败并回退。

### 绘制调用优化明细（各款）

| 款 | 优化动作 | 终态 iOS / Android（ms/帧） |
|---|---|---|
| 01 expand | 阴影 26→13 层 + 标签颜色 LUT | 24.3 / 21.4 |
| 02 island | 路径 3→1 次重建 + 缺口点集表 + 渐变缓存 | 27.8 / 21.0 |
| 03 line | 颜色 LUT + 分桶合并 stroke（249→≤30 次） | 23.0 / 21.4 |
| 04 lens | 常量渐变缓存 | 20.9 / 20.1 |
| 05 flip | 外壳/托盘渐变缓存 + 投影 4→3 层 | 33.5 / ~23.5 |
| 06 orbit | 静态渐变缓存 + 合并重复循环 | 32.1 / ~20.1 |
| 07 drawer | 投影 10→5 层 + 卡片渐变复用 | 32.1 / ~22.2 |
| 08 spot | 常量渐变缓存 + 光锥 7→5 层 + 消字符串拼接 | 83.0 / 23.7 |
| 09 split | 白岛渐变缓存 + 投影 8→5 层 | 19.4 / 21.9 |
| 10 ink | 修 `const pieces` 再赋值运行时报错 + 阴影 21→13 层 + 颈部圆链 59→29 | 21.4 / 19.3 |

## PERF-BOTH-03-01
状态: verified
平台/款型: both；variant=line
现象与指标: 03 line 红线 249 次分段 stroke（每 3px 小段各一次 beginPath/stroke + 两次 hex 解析），绘制调用多。
复现步骤: `variant=line&auto=1200`
基线数据: 首动画 avg 512.4ms（iOS）/ 34.2ms（Android）；稳态中位数 iOS 56.5ms / Android 24.4ms。
根因: 逐段 stroke 的状态切换与颜色解析开销。
优化动作: 红线颜色 LUT（64 档 lerpColor）+ 分桶合并 stroke（249→≤30 次）。
修改后数据: 稳态中位数 iOS 23.0ms / Android 21.4ms。
视觉回归: 静止态对照 PASS（`docs/preview/verify_ios_compare_all.jpg` / verify 图）；无白屏/残影。
证据: `本地临时采集目录/final_ios_line.log`、`vand_final_and_line.log`、`uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-line.uts`
尝试记录: 无。

## PERF-BOTH-05-01
状态: verified
平台/款型: both；variant=flip
现象与指标: 05 flip 外壳大渐变每帧重建/填充，iOS 基线最高 82.6ms/帧；且触发 arcTo SIGABRT（见 PERF-IOS-ALL-04）。
复现步骤: `variant=flip&auto=1200`
基线数据: 首动画 avg 632.0ms（iOS）/ 40.3ms（Android）；稳态中位数 iOS 82.6ms / Android 28.1ms。
根因: 大面积渐变填充开销 + 原生 arcTo 路径断言崩溃。
优化动作: 外壳/托盘渐变缓存 + 投影 4→3 层；`roundRectPath` 改三次贝塞尔圆角并加数值保护。
修改后数据: 稳态中位数 iOS 33.5ms（复跑 33.3ms）/ Android ~23.5ms（复测 22.5/24.6）；连续 6 次无崩溃。
视觉回归: 静止态对照 PASS；贝塞尔改动 meanAbs 0.001–0.009（噪声级），`内部归档证据（未随仓库公开）cubic_visual_flip.jpg`。
证据: `本地临时采集目录/final_ios_flip*.log`、`vand_final_and_flip.log`、`and_rec_and_flip_*.log`、`uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-flip.uts`
尝试记录: 早期「改纯色 + 亮暗带叠层」方案被渐变缓存替代；arcTo 崩溃定位见 PERF-IOS-ALL-04。

## PERF-BOTH-07-01
状态: verified
平台/款型: both；variant=drawer
现象与指标: 07 drawer 抽屉面大渐变每帧重建开销。
复现步骤: `variant=drawer&auto=1200`
基线数据: 首动画 avg 1059.4ms（iOS）/ 52.8ms（Android）；稳态中位数 iOS 66.8ms / Android 25.8ms。
根因: 大面积渐变填充 + 多层投影开销。
优化动作: 投影 10→5 层 + 卡片渐变复用。
修改后数据: 稳态中位数 iOS 32.1ms / Android ~22.2ms（复测 21.4/23.1）。
视觉回归: 静止态对照 PASS；无白屏/残影。
证据: `本地临时采集目录/final_ios_drawer.log`、`vand_final_and_drawer.log`、`and_rec_and_drawer_*.log`、`uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-drawer.uts`
尝试记录: 早期「改纯色 + 亮暗带」方案被渐变复用替代。

## PERF-BOTH-10-01
状态: verified
平台/款型: both；variant=ink
现象与指标: 10 ink 颈部圆链 60 个、阴影层 21 个，绘制调用多；且运行时报 `Assignment to constant variable` / `Attempted to assign to readonly property`（`const pieces` 再赋值，mx-bottom-nav.uvue drawNav catch 输出 `[mx-nav-err]`）。
复现步骤: `variant=ink&auto=1200`
基线数据: 首动画 avg 515.0ms（iOS）/ 27.8ms（Android）；稳态中位数 iOS 52.1ms / Android 22.9ms；基线日志 4 条 `[mx-nav-err]`。
根因: 圆链/阴影层数量过多 + `pieces` 常量重复赋值。
优化动作: 修 `const pieces` 再赋值运行时报错 + 阴影 21→13 层 + 颈部圆链 59→29。
修改后数据: 稳态中位数 iOS 21.4ms / Android 19.3ms；终态日志 0 条 `[mx-nav-err]/Error/Exception`。
视觉回归: 静止态对照 PASS（墨滴/收腰形态一致）。
证据: `本地临时采集目录/final_ios_ink.log`、`vand_final_and_ink.log`、`ios_base_ink.log`（异常样本）、`uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-ink.uts`
尝试记录: 无。

## PERF-BOTH-08-01
状态: verified（iOS 绝对值仍偏高，见残余限制）
平台/款型: both；variant=spot
现象与指标: 08 spot 光锥 7 层渐变 + 每帧字符串拼接。
复现步骤: `variant=spot&auto=1200`
基线数据: 首动画 avg 1371.3ms（iOS）/ 60.4ms（Android）；稳态中位数 iOS 113.3ms / Android 52.5ms（Android 基线曾从 ~30ms 爬升至 ~60ms）。
根因: 多层渐变叠加 + rgba 字符串逐帧拼接开销。
优化动作: 常量渐变缓存 + 光锥 7→5 层 + 消字符串拼接。
修改后数据: 稳态中位数 iOS 83.0ms / Android 23.7ms；相对基线 iOS −26.7%、Android −55.8%。
视觉回归: 静止态对照 PASS；光锥形态一致。
证据: `本地临时采集目录/final_ios_spot.log`、`vand_final_and_spot.log`、`ios_base_spot.log`、`and_base_spot.log`
尝试记录: iOS 仍为十款最高（绝对值超 40ms 线），后续未再压层（边际收益低且风险高）。

## PERF-BOTH-02-01
状态: verified
平台/款型: both；variant=island
现象与指标: 02 island 大渐变/镂空开销，iOS 基线 63.1ms/帧。
复现步骤: `variant=island&auto=1200`
基线数据: 首动画 avg 50.3ms（iOS）/ 69.0ms（Android）；稳态中位数 iOS 63.1ms / Android 22.7ms。
根因: evenodd 镂空 + 大渐变 + 每帧重复重建路径与颜色拼接。
优化动作: 路径 3→1 次重建 + 缺口点集表 + 渐变缓存。
修改后数据: 稳态中位数 iOS 27.8ms / Android 21.0ms。
视觉回归: 静止态对照 PASS；浮岛/缺口形态一致。
证据: `本地临时采集目录/final_ios_island.log`、`vand_final_and_island.log`、`uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-island.uts`
尝试记录: 早期「减层/改纯色」方案被路径重建+缓存替代。

---

## 验证阶段结论（终态回填）

- 静态 lint / DEBUG 开关复位：**PASS**——13 个文件 `cli lsp lint` 0 诊断；宿主 L70/L71 `DEBUG_PERF=false`、`DEBUG_LOG=false`。
- iOS 静止态对照 / 动画帧抽查 / 点击命中：**PASS**——10 款静止态对齐参考下半（meanAbs/NCC 见 perf-report）；10 款动画稳态采样 ≥4 条；过渡帧无白屏/残影；总览滚动正常。
- Android 截图 / 动画日志 / input tap：**PASS**——10 款静止态对照一致；10 款动画稳态 ≥12 条；input tap 命中准确；总览滚动正常。
- 全量复测对比：iOS **PASS**（相对口径达标），Android **blocked**（全部 ≤20ms 未达成）。
- 两端终态日志均无 `[mx-nav-err]` / `Error` / `Exception`。

## PERF-IOS-ALL-04
状态: verified（fixed）
平台/款型: ios-sim；variant=split,flip
现象与指标: iOS 原生 `DCloudUniCanvas GPath::Arc/NormalizeAngles` 断言导致 split/flip SIGABRT（渲染线程崩溃）；历史 flip 只出 1 帧即停。
复现步骤: `variant=split&auto=1200` / `variant=flip&auto=1200`，多次 launch。
基线数据: iOS flip 首测仅 1 条 anim（avg 639.5ms）后无帧；split 曾崩溃。
根因: `roundRectPath` 使用 `ctx.arcTo`，原生路径在部分几何下算出非有限角度并在 `NormalizeAngles` 断言。
优化动作: `roundRectPath` 改 kappa≈0.5522847 的三次贝塞尔圆角（nav-math.uts），并加数值保护（isFin/safeScale/半径钳制）；移除 flip/split 中残留 diag 输出。
修改后数据: split/flip 各连续 6 次运行无崩溃、无缺帧（final_ios_split/_r2、final_ios_flip/_r2 各 6–7 条稳态帧）；稳态中位 split 19.4ms、flip 33.5ms。
视觉回归: 贝塞尔圆角 vs 原圆弧逐像素差 meanAbs 0.001–0.009（噪声级）。
证据: `内部归档证据（未随仓库公开）cubic_visual_flip.jpg`、`cubic_visual_split.jpg`、`本地临时采集目录/cubic_*.log`、`final_ios_flip*.log`、`final_ios_split*.log`
尝试记录: 先以多组 flip 探测日志（ios_flip_*）定位 arcTo 断言，再改贝塞尔。

## PERF-ALL-05
状态: verified（fixed）
平台/款型: both；页面 pages/index/index.uvue
现象与指标: 页面模板仅绑定 `:variant` / `v-model`，未解析也未透传 `motion`；`?motion=false` 被忽略（与默认截图 meanAbs 0.038，`auto=1200&motion=false` 仍轮播）。
复现步骤: `--pageQuery "variant=expand&motion=false"` 与 `variant=expand` 截图对比。
基线数据: 组件 `motion` prop 默认 true；页面未接线。
根因: onLoad 不解析 motion、模板不绑定。
优化动作: onLoad 解析 query `motion`（`false`/`0` → false，缺省 true）存入 `motionOn`，两个 `<mx-bottom-nav>` 实例绑定 `:motion="motionOn"`。
修改后数据: `cli lsp lint` 该文件 0 诊断；默认行为不变。
视觉回归: 不涉及（仅新增参数透传）。
证据: `pages/index/index.uvue`（单款实例与总览实例 `:motion`、onLoad 解析、`motionOn` 声明）
尝试记录: 无。

## iOS 实测基线（子代理回填）

- 采集时间：2026-12-27 11:32–11:36；设备：iPhone 16 Pro 模拟器（iOS 18.6，dpr 3；UDID 经 `MX_IOS_UDID` 注入）；HBuilderX 5.39（uni-app x）蒸汽模式，编译日志头部确认「项目 motion-nav-x 开始编译」。
- 口径：variant=<v>&auto=1200，launch 后等 onLoad，等待 4.5s + 采集 10s 动画日志；每款首条 anim 为预热动画单独标出，中位数取其后全部稳态行（按完整日志计）。
- 主机负载：起始 uptime load 7.32 / 6.93 / 7.02（11:32）；结束 49.39 / 34.96 / 19.29（11:36，末段编译/模拟器收尾导致尖峰）。
- 结果总表（avg 单位 ms，为每帧重绘平均耗时）：

| variant | 首动画avg | 稳态中位数avg | 稳态采样帧数 | canvas / backing | 日志路径 |
|---|---|---|---|---|---|
| expand | 515.2 | 63.5 | 9 | 360.0x88.5 / 1080x266 | 本地临时采集目录/ios_base_expand.log |
| island | 50.3 | 63.1 | 5 | 360.0x119.3 / 1080x358 | 本地临时采集目录/ios_base_island.log |
| line | 512.4 | 56.5 | 9 | 360.0x107.3 / 1080x322 | 本地临时采集目录/ios_base_line.log |
| lens | 937.1 | 46.0 | 8 | 360.0x90.8 / 1080x272 | 本地临时采集目录/ios_base_lens.log |
| flip | 632.0 | 82.6 | 3 | 360.0x109.5 / 1080x329 | 本地临时采集目录/ios_base_flip.log |
| orbit | 662.9 | 67.3 | 8 | 360.0x103.5 / 1080x311 | 本地临时采集目录/ios_base_orbit.log |
| drawer | 1059.4 | 66.8 | 4 | 360.0x142.5 / 1080x428 | 本地临时采集目录/ios_base_drawer.log |
| spot | 1371.3 | 113.3 | 5 | 360.0x99.8 / 1080x299 | 本地临时采集目录/ios_base_spot.log |
| split | 718.4 | 43.3 | 8 | 360.0x98.3 / 1080x295 | 本地临时采集目录/ios_base_split.log |
| ink | 515.0 | 52.1 | 11 | 360.0x91.5 / 1080x275 | 本地临时采集目录/ios_base_ink.log |

- 验收核对：10 款全部 entered=1（[demo] onLoad）、稳态行数均 ≥3；无 WRONG_PROJECT；DEBUG_PERF/DEBUG_LOG 已复位 false（mx-bottom-nav.uvue:44/45）。
- 异常：ink 在 11:36:48.193 出现 1 条 `[mx-nav-err] ink TypeError: Attempted to assign to readonly property. at uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue:144`（被组件 drawNav 的 try/catch 捕获，后续动画帧正常继续，未中断采集）；其余 9 款无 mx-nav-err、Error、Exception。

## Android 实测基线（子代理回填）

- 采集时间：2026-12-27 11:43–11:48；设备：本任务专用 AVD（Pixel 7 / 1080×2400 / dpr 2.625 / Android 14），AND_SERIAL=<serial>（脚本按 adb devices 自动识别，未触碰 <serial> 与真机 <序列号>）；HBuilderX 5.39（uni-app x）蒸汽模式，日志头部确认「项目 motion-nav-x 开始编译」+「编译器版本：5.39（uni-app x）蒸汽模式」，Android 侧出现「应用【motion-nav-x】已启动」。
- 口径：variant=<v>&auto=1200，串行持锁测量；每款 launch 后等 onLoad，再等待 5s + 采集 10s；首条 anim 为预热动画剔除，稳态取尾部 5 条中位数。
- 主机负载：起始 uptime load 6.37 / 13.09 / 14.10（11:43）；结束 11.82 / 12.39 / 13.51（11:48）。
- 结果总表（avg 单位 ms，为每帧重绘平均耗时）：

| variant | 首动画avg | 稳态中位数avg | 采样帧数(总/稳态) | canvas / backing | 日志路径 |
|---|---|---|---|---|---|
| expand | 312.5 | 26.9 | 14 / 13 | 360.0x88.5 / 945x232 | 本地临时采集目录/and_base_expand.log |
| island | 69.0 | 22.7 | 12 / 11 | 360.0x119.3 / 945x313 | 本地临时采集目录/and_base_island.log |
| line | 34.2 | 24.4 | 13 / 12 | 360.0x107.3 / 945x282 | 本地临时采集目录/and_base_line.log |
| lens | 55.6 | 22.0 | 13 / 12 | 360.0x90.8 / 945x238 | 本地临时采集目录/and_base_lens.log |
| flip | 40.3 | 28.1 | 14 / 13 | 360.0x109.5 / 945x287 | 本地临时采集目录/and_base_flip.log |
| orbit | 40.3 | 22.8 | 13 / 12 | 360.0x103.5 / 945x272 | 本地临时采集目录/and_base_orbit.log |
| drawer | 52.8 | 25.8 | 13 / 12 | 360.0x142.5 / 945x374 | 本地临时采集目录/and_base_drawer.log |
| spot | 60.4 | 52.5 | 13 / 12 | 360.0x99.8 / 945x262 | 本地临时采集目录/and_base_spot.log |
| split | 41.7 | 24.7 | 13 / 12 | 360.0x98.3 / 945x258 | 本地临时采集目录/and_base_split.log |
| ink | 27.8 | 22.9 | 14 / 13 | 360.0x91.5 / 945x240 | 本地临时采集目录/and_base_ink.log |

- 验收核对：10 款全部 entered=1（[demo] onLoad）、无 WRONG_PROJECT、稳态行数均 ≥11；DEBUG_PERF/DEBUG_LOG 已复位 false（mx-bottom-nav.uvue:44/45，脚本 trap EXIT 自动执行）。
- 异常：ink 出现 4 条 `[mx-nav-err] ink TypeError: Assignment to constant variable. at uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue:144`（被组件 try/catch 捕获，动画帧仍正常输出，未中断采集）；spot 稳态 avg 从约 30ms 持续爬升至约 60ms（疑似存在累积开销，建议复测）；其余 8 款无 mx-nav-err、Error、Exception。

## 全量复测（当前代码）

- 采集时间：2026-12-27；口径：variant=<v>&auto=1200，分批整体持锁串行测量；每款 launch 后等 onLoad，再等待 4.5–5s + 采集 12s；首条 anim 为预热动画剔除，稳态取尾部 5 条中位数（单位 ms，为每帧重绘平均耗时）。设备：iOS iPhone 16 Pro 模拟器（UDID 经 `MX_IOS_UDID` 注入）；Android 专用 AVD（AND_SERIAL=<serial>，未触碰 <serial>/Pixel 与真机 <序列号>）。
- 主机负载：iOS 批次 起始 15:20 load 10.82 / 22.49 / 27.78，结束 15:26 load 21.42 / 24.36 / 26.84；Android 批次 起始 15:26 load 19.85 / 23.86 / 26.62，结束 15:32 load 10.45 / 14.72 / 21.08。

### iOS 复测结果

| variant | 首动画avg | 稳态中位数avg | 采样帧数(总/稳态) | css / draw / backing | 日志路径 |
|---|---|---|---|---|---|
| expand | 58.8 | 39.2 | 11 / 10 | 360.0x88.5 / 270.0x66.4 / 810x199 | 本地临时采集目录/ios_cur1_expand.log |
| island | 150.3 | 39.2 | 10 / 9 | 360.0x119.3 / 270.0x89.4 / 810x268 | 本地临时采集目录/ios_cur1_island.log |
| line | 530.9 | 33.3 | 13 / 12 | 360.0x107.3 / 270.0x80.4 / 810x241 | 本地临时采集目录/ios_cur1_line.log |
| lens | 594.5 | 28.4 | 11 / 10 | 360.0x90.8 / 270.0x68.1 / 810x204 | 本地临时采集目录/ios_cur1_lens.log |
| flip | 639.5 | NA | 1 / 0 | 360.0x109.5 / 270.0x82.1 / 810x246 | 本地临时采集目录/ios_cur1_flip.log |
| orbit | 546.1 | 43.7 | 12 / 11 | 360.0x103.5 / 270.0x77.6 / 810x233 | 本地临时采集目录/ios_cur1_orbit.log |
| drawer | 70.7 | 42.4 | 10 / 9 | 360.0x142.5 / 270.0x106.9 / 810x321 | 本地临时采集目录/ios_cur1_drawer.log |
| spot | 1123.9 | 51.4 | 8 / 7 | 360.0x99.8 / 270.0x74.8 / 810x224 | 本地临时采集目录/ios_cur1_spot.log |
| split | 174.4 | 25.8 | 12 / 11 | 360.0x98.3 / 270.0x73.7 / 810x221 | 本地临时采集目录/ios_cur1_split.log |
| ink | 455.8 | 28.2 | 13 / 12 | 360.0x91.5 / 270.0x68.6 / 810x206 | 本地临时采集目录/ios_cur1_ink.log |

- 验收核对：10 款全部 entered=1（[demo] onLoad）、无 WRONG_PROJECT、日志无 [mx-nav-err]/Error/Exception；除 flip 外 9 款稳态行数均 ≥7。
- 异常：flip 在 onLoad 后仅输出 1 条 anim（15:23:05.400，avg=639.5ms）便不再出帧，采集窗口内无崩溃/错误行，稳态采样数 0，不满足「≥3 条稳态行」验收——与历史记录一致，建议单独立项排查。

### Android 复测结果

| variant | 首动画avg | 稳态中位数avg | 采样帧数(总/稳态) | css / draw / backing | 日志路径 |
|---|---|---|---|---|---|
| expand | 32.2 | 25.9 | 14 / 13 | 360.0x88.5 / 270.0x66.4 / 709x174 | 本地临时采集目录/and_and_cur1_expand.log |
| island | 57.4 | 21.4 | 15 / 14 | 360.0x119.3 / 270.0x89.4 / 709x235 | 本地临时采集目录/and_and_cur1_island.log |
| line | 31.1 | 22.8 | 14 / 13 | 360.0x107.3 / 270.0x80.4 / 709x211 | 本地临时采集目录/and_and_cur1_line.log |
| lens | 91.7 | 21.7 | 14 / 13 | 360.0x90.8 / 270.0x68.1 / 709x179 | 本地临时采集目录/and_and_cur1_lens.log |
| flip | 30.0 | 28.1 | 15 / 14 | 360.0x109.5 / 270.0x82.1 / 709x216 | 本地临时采集目录/and_and_cur1_flip.log |
| orbit | 48.3 | 27.1 | 14 / 13 | 360.0x103.5 / 270.0x77.6 / 709x204 | 本地临时采集目录/and_and_cur1_orbit.log |
| drawer | 34.8 | 25.0 | 15 / 14 | 360.0x142.5 / 270.0x106.9 / 709x281 | 本地临时采集目录/and_and_cur1_drawer.log |
| spot | 64.6 | 25.6 | 15 / 14 | 360.0x99.8 / 270.0x74.8 / 709x196 | 本地临时采集目录/and_and_cur1_spot.log |
| split | 24.4 | 20.6 | 16 / 15 | 360.0x98.3 / 270.0x73.7 / 709x193 | 本地临时采集目录/and_and_cur1_split.log |
| ink | 25.0 | 21.6 | 14 / 13 | 360.0x91.5 / 270.0x68.6 / 709x180 | 本地临时采集目录/and_and_cur1_ink.log |

- 验收核对：10 款全部 entered=1、无 WRONG_PROJECT、日志无 [mx-nav-err]/Error/Exception；稳态行数均 ≥13；DEBUG_PERF/DEBUG_LOG 已复位 false（trap EXIT 自动执行）。
- 异常：无。与基线相比 spot 稳态中位数由 52.5ms 回落至 25.6ms，未复现持续爬升；flip 在 Android 侧正常（15 条帧）。

## Android 最终复测（验证代理）

- 采集时间：2026-12-27 22:36–23:05；设备：本任务专用 AVD（Pixel 7 / 1080×2400 / dpr 2.625 / Android 14），AND_SERIAL=<serial>（按 AVD 名严格识别；全程未操作 <serial>、真机 <序列号>，未触碰其它在研工程）；HBuilderX 5.39（uni-app x）蒸汽模式。共 34 次 launch 全部通过日志头校验：「项目 motion-nav-x 开始编译」+「编译器版本：5.39（uni-app x）蒸汽模式」，Android 侧 34/34 出现「应用【motion-nav-x】已启动」，0 次 WRONG_PROJECT。
- 口径：静止态 `--pageQuery "variant=<id>"`（另补同选中态的 `variant=<id>&active=<key>`）；动画 `--pageQuery "variant=<id>&auto=1200"`，等 onLoad+5s 后采集 10s。DEBUG_PERF/DEBUG_LOG 由脚本自动管理（测量时 true、每跑结束即复位 false，终态 L70/71 均为 false）。
- 主机负载：驱动未采样起点 load（未记录）；终点 uptime load 6.81 / 7.40 / 9.47（23:05）。批次窗口内主机另有其他任务负载，load 数值仅供相对参考。

### ① 静态检查（cli lsp lint，未加 --platform）

| 文件 | 诊断数 |
|---|---|
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/nav-math.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/nav-icons.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-expand.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-island.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-line.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-lens.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-flip.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-orbit.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-drawer.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-spot.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-split.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-ink.uts | 0 |

- 宿主 L70/L71 `DEBUG_PERF=false`、`DEBUG_LOG=false`；源码仅 3 处 console 且全部在 DEBUG 守卫 / try-catch 内，无残留调试输出。

### ② 静止态 10 款（PASS/FAIL）

预期观感说明：对照图已作为内部归档保存（未随仓库公开）：上半为预期观感、下半为本组件实现帧。meanAbs 口径：参考上半/下半统一缩放至 1080 宽，以行边缘剖面 NCC 垂直对齐后裁同尺寸导航带比较（PIL，RGB 最大通道差）。

| variant | 默认静止态截图 | 参考对齐截图(active) | meanAbs 设计帧/上一代帧 | NCC 设计帧/上一代帧 | 判定 |
|---|---|---|---|---|---|
| expand | vand_static_expand.png | vand_static_ref_expand.png (person) | 23.76 / 24.23 | 0.939 / 0.950 | PASS |
| island | vand_static_island.png | vand_static_ref_island.png (home) | 19.21 / 18.18 | 0.864 / 0.880 | PASS |
| line | vand_static_line.png | vand_static_ref_line.png (discover) | 18.35 / 15.49 | 0.896 / 0.924 | PASS |
| lens | vand_static_lens.png | vand_static_ref_lens.png (home) | 45.10 / 59.31 | 0.931 / 0.950 | PASS |
| flip | vand_static_flip.png | vand_static_ref_flip.png (discover) | 40.73 / 38.29 | 0.905 / 0.895 | PASS |
| orbit | vand_static_orbit.png | vand_static_ref_orbit.png (discover) | 17.95 / 15.19 | 0.913 / 0.903 | PASS |
| drawer | vand_static_drawer.png | vand_static_ref_drawer.png (bookmark) | 22.67 / 20.84 | 0.919 / 0.916 | PASS |
| spot | vand_static_spot.png | vand_static_ref_spot.png (message) | 17.89 / 17.67 | 0.857 / 0.868 | PASS |
| split | vand_static_split.png | vand_static_ref_split.png (message) | 22.37 / 19.16 | 0.909 / 0.927 | PASS |
| ink | vand_static_ink.png | vand_static_ref_ink.png (message) | 23.86 / 22.73 | 0.940 / 0.913 | PASS |

（截图目录 本地临时采集目录/；证据拼图 内部归档图（未随仓库公开）；统计 本地临时采集目录/vand_compare_stats.json）
- 10 款默认态均为「首页」选中且渲染正确；对齐态的选中项、图标、结构布局逐一核对一致。lens/flip 数值偏高来自设计渲染帧的玻璃高光/立体卡片风格差，非结构偏差。
- 关键修正：CLI 会复用已存活页面实例（首次默认态截图选中态残留为 bookmark）→ 每次 launch 前 `am force-stop io.dcloud.uniappx` 后复测，默认态全部正确。

### ③ 动画日志与性能表（10s，tag final_and_<id>）

| variant | 首动画avg | 稳态中位数avg | 稳态条数 | mx-nav-err/Error/Exception | 日志 |
|---|---|---|---|---|---|
| expand | 38.9 | 21.4 | 12 | 0 | 本地临时采集目录/vand_final_and_expand.log |
| island | 37.2 | 21.0 | 12 | 0 | 本地临时采集目录/vand_final_and_island.log |
| line | 33.3 | 21.4 | 12 | 0 | 本地临时采集目录/vand_final_and_line.log |
| lens | 48.5 | 20.1 | 13 | 0 | 本地临时采集目录/vand_final_and_lens.log |
| flip | 38.9 | 25.5 | 13 | 0 | 本地临时采集目录/vand_final_and_flip.log |
| orbit | 43.3 | 33.3 | 13 | 0 | 本地临时采集目录/vand_final_and_orbit.log |
| drawer | 28.8 | 26.2 | 12 | 0 | 本地临时采集目录/vand_final_and_drawer.log |
| spot | 47.2 | 23.7 | 12 | 0 | 本地临时采集目录/vand_final_and_spot.log |
| split | 28.2 | 21.9 | 13 | 0 | 本地临时采集目录/vand_final_and_split.log |
| ink | 30.8 | 19.3 | 13 | 0 | 本地临时采集目录/vand_final_and_ink.log |

- 10 款 entered=1（[demo] onLoad）、稳态条数均 ≥12（要求 ≥3）、无 [mx-nav-err]/Error/Exception；Android 侧 flip 正常（14 条帧），历史 iOS flip 缺帧问题未在 Android 复现。
- 稳态中位数 19.3–33.3ms；orbit 33.3ms 为最高（上一轮复测 27.1ms），仍在同量级、无错误帧。

### ④ 点击命中（island）

- 初始态 `variant=island&active=home`，点击坐标 (545, 687)（画面坐标，目标「消息」）；绿色选中圆斑质心 x 264.6 → 539.8（≈2 个槽位），页面文案由「当前选中：首页」变为「当前选中：消息」。
- 证据：本地临时采集目录/vand_tap_before.png、本地临时采集目录/vand_tap_after.png。结论：PASS（命中准确、选中态联动正确）。

### ⑤ 总览页（scroll=0/1300/2000）

- scroll=0 → 展台 01–04；scroll=1300 → 06–08；scroll=2000 → 07–10；懒挂载按视口正常挂载，各卡选中态/标题/副标题渲染正确。
- 证据：本地临时采集目录/vand_overview_0.png、vand_overview_1300.png、vand_overview_2000.png。结论：PASS。

### ⑥ 异常与说明

- `docs/preview/NN_*_and.jpg` 不存在，改用 `NN_*_compare.jpg` 双参考口径（设计帧 + 上一代实现帧）。
- HBuilderX CLI 每次 launch 会在终端伴随一条无害 Python traceback（内部空参数 subprocess 调用，不影响编译/部署/日志），日志与运行均正常。
- 静止态首次采集曾因调试基座复用存活页面导致选中态残留，已通过 force-stop 复测修正（该现象属采集方式问题，非组件缺陷）。

### ⑦ 总体结论

Android 部分 **PASS**：静态 0 诊断、DEBUG 开关复位、10 款静止态对照一致、10 款动画稳态采样充足且无错误、点击命中正确、总览页滚动渲染正常。结束时已关闭本任务 AVD（<serial>）；<serial>、真机 <序列号> 全程未触碰。

## iOS 最终复测（复验代理）

- 采集时间：2026-12-27 23:11–23:48；设备：iPhone 16 Pro 模拟器（iOS 18.6，dpr 3；UDID 经 `MX_IOS_UDID` 注入）；HBuilderX 5.39（uni-app x）蒸汽模式。共 43 次 launch 全部通过日志头校验：「项目 motion-nav-x 开始编译」+「编译器版本：5.39（uni-app x）蒸汽模式」，0 次 WRONG_PROJECT；相邻 launch 最小间隔 20s（要求 ≥4s）。DEBUG_PERF/DEBUG_LOG 由脚本自动管理（测量时 true、每批结束即复位 false，终态 L70/L71 均为 false）。
- 主机负载：总窗口起点 23:11 uptime load 6.69 / 6.08 / 8.11；性能批次 23:25 load 6.40 / 11.33 / 11.45 → 23:30 load 11.49 / 12.20 / 11.92；过渡帧批次 23:31 load 8.07 / 11.21 / 11.57 → 23:41 load 15.56 / 12.44 / 11.82；总窗口结束 23:48 load 26.05 / 16.75 / 13.66（末段为主机其他负载尖峰，数值仅供相对参考）。
- 口径：静止态 `--pageQuery "variant=<id>"`（另补同参考选中态 `variant=<id>&active=<key>`）；动画 `--pageQuery "variant=<id>&auto=1200"`，等 onLoad 后采集 10s；首条 anim 为预热动画剔除，稳态取尾部 5 条中位数；split / flip 各跑 2 次。

### ① 静态检查（cli lsp lint，未加 --platform）

| 文件 | 诊断数 |
|---|---|
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/nav-math.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/nav-icons.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-expand.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-island.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-line.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-lens.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-flip.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-orbit.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-drawer.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-spot.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-split.uts | 0 |
| uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/variants/nav-ink.uts | 0 |

- 宿主 L70/L71 `DEBUG_PERF=false`、`DEBUG_LOG=false`；源码仅 3 处 console（1 处在 drawNav try/catch 内、2 处在 DEBUG_LOG 守卫内），无残留调试输出。

### ② 静止态 10 款（PASS/FAIL）

预期观感说明：`内部归档图（未随仓库公开）` 下半部分为上一代实现帧，且各款选中项不同（01 person、02 home、03 discover、04 home、05 discover、06 discover、07 bookmark、08 message、09 message、10 message）。因此除默认态截图外，另按同选中态补拍对齐帧；meanAbs/NCC 口径：参考下半缩放至导航带同宽，行边缘剖面 NCC 垂直对齐后裁同尺寸比较（PIL）。

| variant | 默认态截图 | 对齐态截图 | meanAbs 默认/对齐 | NCC 默认/对齐 | 判定 |
|---|---|---|---|---|---|
| expand | fios_static_expand.png | fios_static_ref_expand.png | 51.54 / 22.54 | 0.981 / 0.989 | PASS |
| island | fios_static_island.png | fios_static_ref_island.png | 10.52 / 10.52 | 0.977 / 0.977 | PASS |
| line | fios_static_line.png | fios_static_ref_line.png | 20.19 / 19.73 | 0.935 / 0.949 | PASS |
| lens | fios_static_lens.png | fios_static_ref_lens.png | 11.03 / 11.03 | 0.998 / 0.998 | PASS |
| flip | fios_static_flip.png | fios_static_ref_flip.png | 37.58 / 22.36 | 0.980 / 0.993 | PASS |
| orbit | fios_static_orbit.png | fios_static_ref_orbit.png | 9.60 / 9.16 | 0.898 / 0.955 | PASS |
| drawer | fios_static_drawer.png | fios_static_ref_drawer.png | 13.25 / 7.02 | 0.984 / 0.992 | PASS |
| spot | fios_static_spot.png | fios_static_ref_spot.png | 30.38 / 11.67 | 0.941 / 0.980 | PASS |
| split | fios_static_split.png | fios_static_ref_split.png | 38.38 / 19.75 | 0.965 / 0.983 | PASS |
| ink | fios_static_ink.png | fios_static_ref_ink.png | 48.98 / 27.91 | 0.954 / 0.951 | PASS |

- 逐款目视（证据拼图 内部归档图（未随仓库公开））：对齐帧与实现帧的选中项、图标、结构布局一致，无缺项/错位；默认态差异仅来自选中项不同（页面默认 home）。lens/spot/ink 数值偏高来自玻璃高光/光锥/墨滴边缘的风格差，非结构偏差。
- 统计 JSON：本地临时采集目录/fios_compare_stats.json。

### ③ 动画与性能表（10s，tag final_ios_<id>，单位 ms/帧）

| variant | 首动画avg | 稳态中位数avg | 稳态条数 | onLoad→首anim(s) | mx-nav-err / Error / SIGABRT |
|---|---|---|---|---|---|
| expand | 356.9 | 24.3 | 6 | 3.01 | 0 / 0 / 0 |
| island | 122.1 | 27.8 | 4 | 5.97 | 0 / 0 / 0 |
| line | 345.2 | 23.0 | 6 | 2.88 | 0 / 0 / 0 |
| lens | 423.1 | 20.9 | 6 | 3.13 | 0 / 0 / 0 |
| flip | 501.7 | 33.5 | 7 | 4.00 | 0 / 0 / 0 |
| flip（复跑） | 498.6 | 33.3 | 6 | 3.99 | 0 / 0 / 0 |
| orbit | 449.2 | 32.1 | 7 | 3.50 | 0 / 0 / 0 |
| drawer | 521.6 | 32.1 | 6 | 4.02 | 0 / 0 / 0 |
| spot | 804.5 | 83.0 | 4 | 5.52 | 0 / 0 / 0 |
| split | 367.7 | 19.4 | 7 | 2.96 | 0 / 0 / 0 |
| split（复跑） | 346.1 | 19.4 | 7 | 3.01 | 0 / 0 / 0 |
| ink | 348.2 | 21.4 | 7 | 2.38 | 0 / 0 / 0 |

- 12 次采集全部 entered=1（[demo] onLoad）、稳态条数均 ≥4（要求 ≥3）、无 [mx-nav-err]/Error/Exception、无新增模拟器崩溃报告（DiagnosticReports 23:00 后 0 条 .ips）。
- **split 与 flip 不再崩溃**：两款各跑 2 次均完整输出 6–7 条稳态帧，无 SIGABRT / 缺帧；历史 iOS flip 只出 1 帧即停的问题未复现。
- 稳态中位数 19.4–83.0ms；spot 最高（83.0ms，首动画 804.5ms），island 稳态条数最少（4 条），均满足验收下限。日志：本地临时采集目录/final_ios_*.log（JSON：final_ios_*.json）。

### ④ 过渡帧（动画中连拍）

- 方法：`auto=1200` 运行中用 `simctl io screenshot` 连拍（间隔约 0.55s）+ 屏幕录像抽帧互证；每款取 3 张处于运动过程的中间帧，拼图 本地临时采集目录/fios_transition_final.jpg。
- island：连拍 #8/#9/#12（圆斑移动、胶囊变形中）无白屏/残影；flip：#8/#9/#10（翻面压扁、新块金色高亮中间态，#10 可见 squash 重叠中间帧）无白屏/残影；split：#8/#11/#12（蓝圆跨槽、白胶囊开合中间态）无白屏/残影；ink：#6/#9/#12（墨滴拉伸、收腰、覆盖图标中间态）无白屏/残影。
- 全量帧亮度检查：无任何过渡帧为白屏（浅色系背景均值 223–238，深色系 62–64）；仅连拍首帧（onLoad+0.2s）拍到应用启动白屏（launch screen），属启动画面、非动画期白屏，已排除。原始帧目录 本地临时采集目录/fburst_*、fmid_*。

### ⑤ 总览页与 motion 分支

- scroll=0 → 展台 01–04；scroll=1300 → 06–08（09 露头）；scroll=2000 → 07–10。证据：本地临时采集目录/fios_overview_late_{0,1300,2000}.png（另存早期截图 fios_overview_{0,1300,2000}.png）。
- 现象说明：+4.5s 截图时 06–08 画布尚未绘制（卡片标题/背景在、导航空白）；等待至约 +12s 后 10 款画布全部绘制完成、选中态与布局正确。属多画布并行首次初始化的预热耗时（单画布约 1–3s），非白屏/残影类渲染缺陷。
- motion 分支：页面模板仅绑定 `:variant` 与 `v-model`，**未把 motion 传给组件**（pages/index/index.uvue L14/L32），onLoad 也不解析 `motion` 参数。因此 `variant=expand&motion=false` 与默认 `variant=expand` 截图完全一致（meanAbs 0.038，差异为渲染噪声）；`variant=expand&auto=1200&motion=false` 仍在轮播（日志出现 3 条 anim，dest 递进），证实该参数被忽略、组件默认 motion=true。证据：fios_motion_default.png / fios_motion_false.png / fios_motion_false_auto_a/b.png。

### ⑥ 异常与说明

- split / flip 复跑各 2 次无崩溃、无 SIGABRT、无缺帧；历史 flip 缺帧问题已缓解。
- 连拍首帧的应用启动白屏（launch screen）已在过渡帧判定中排除。
- 总览页懒挂载画布在 +4.5s 未绘制完成，+12s 后正常（见 ⑤）。
- HBuilderX CLI 日志中的「已停止运行」出现在每轮采集结束 kill 进程时，为 CLI 服务退出提示，非应用崩溃。
- 项目根目录存在历史遗留未跟踪文件 `9`（早前脚本误写的 flock 内容），非业务源码，本次未改动。
- 本任务全程只操作 iPhone 16 Pro 模拟器（UDID 经 `MX_IOS_UDID` 注入）；未触碰任何 Android 模拟器/真机，未修改业务源码（DEBUG 由脚本临时切换并已复位）。

### ⑦ 总体结论

iOS 部分 **PASS**：13 个文件 0 诊断、DEBUG 开关复位、10 款静止态目视核对一致、10 款动画稳态采样充足（≥4 条）且无错误、split/flip 连续 2 次复跑不再崩溃、过渡帧无白屏/残影、总览页滚动与 motion 分支行为已如实记录（页面未透传 motion）。

证据清单（均为绝对路径）：
- 截图：本地临时采集目录/fios_static_<id>.png、fios_static_ref_<id>.png、fios_overview_late_<scroll>.png、fios_motion_{default,false,false_auto_a,false_auto_b}.png
- 拼图：内部归档图（未随仓库公开）、fios_transition_final.jpg、fios_overview_late_all.jpg
- 性能：本地临时采集目录/final_ios_<id>.log / .json（含 final_ios_{flip,split}_r2）
- 过渡帧原始数据：本地临时采集目录/fburst_*/、fburst2_*/、fmid_*/
- 统计：本地临时采集目录/fios_compare_stats.json、fios_transition_stats.json

---

## Android 真机复测（2026-12-31，HONOR REP-AN00 / Android 15）

- 范围：10 款静止态（`RES_SCALE=1.0`，默认选中 home）逐款截图目检；10 款 `auto=1200` 动画日志（`DEBUG_PERF/DEBUG_LOG` 临时开启，测后复位）；10 款点击命中（发现 / 我的两个槽位）；island 快速连点与空白区点击。
- 静止态：10 款渲染清晰，无裁切 / 错位 / 遮挡。
- 动画：10 款各 8–9 条 anim，稳态中位 10.5–10.9ms；日志无 `[mx-nav-err]` / Error / Exception。
- 命中：9/10 款通过（expand / island / line / lens / flip / drawer / spot / split / ink）；**orbit 点击无响应**（见下方 PERF-AND-ORBIT-HIT-01）。
- island 快速连点（0.1s 间隔 4 连击）最终停在被点的最后一个槽位，无卡死 / 卡帧；点击导航外空白区不改变选中。
- **点击 + 录屏逐帧复核**：10 款各用 `screenrecord` 录屏并注入真实 `input tap`，依次点击 5 个槽位（发现 → 收藏 → 我的 → 首页 → 消息），共 50 次切换；按 15fps 抽帧逐帧核对中间帧与落定帧——
  - 每款 5 次切换均检测到完整动画段，落定帧的选中态与页面「当前选中」文案全部一致；
  - 全帧平均亮度无白屏 / 黑屏闪帧（相对中位最大偏差 ≤3.6，flip 中段露深色托槽属设计内效果）；
  - 过渡形态符合各款设计（expand 胶囊滑动、island 圆斑让位、lens 透镜滑动、flip 翻面、orbit 环排重排、drawer 抽屉弹起、spot 光锥追踪、split 蓝圆飞行 + 图标绕竖轴侧立成细线、ink 墨滴相连）；
  - orbit 修复后 5 个槽位全部命中。
- 证据：本地临时采集目录（截图、录屏与抽帧不入库）。

## PERF-AND-NAV-STACK-SCALE-01（页面栈进入整页宽底栏时导航被放大裁切）

- 现象：`showcase/list` 点卡片 `navigateTo` 进入 `scene` 后，底栏首帧按约 1.12 倍放大并在屏幕右侧裁切；直接启动 `scene` 页则正常。
- 根因：组件初始化按估算宽度建立绘制表面，`nextTick` 只在宽度/高度不符时才重设 backing；整页宽（377 CSS）与估算宽度（337 CSS）场景下，布局样式已生效但未补绘，导致画布被按宽度比拉伸。
- 修复：`initCanvas` 的 `nextTick` 在布局稳定后无条件 `setupBacking()` + `render()` 补绘一帧。
- 回归：真机 list→scene 首帧截图底栏范围 112..1111（完整左右圆角），点击详情 / 返回链路正常。

## PERF-AND-RENDERSCALE-RT-01（运行期切换 renderScale 后缩放错乱）

- 现象：`renderScale` 从默认切到 0.6 后导航条缩小到 0.6 倍停在左侧；从 0.6 切回默认后导航条放大并裁切。
- 根因：Android 蒸汽模式下运行期更新外层 scaler 的 `transform: scale()` 未被首次样式补丁应用，新宽度配合旧 transform 显示。
- 修复：`renderScale` watch 在首次 `applyLayout` 后延迟 120ms 强制再补一次样式并重设 backing / 重绘。
- 回归：真机探针页 0.6 ↔ 1.0 连续切换，0.5s 截图均为正确视觉尺寸；初始 `rs=0.6` 也正常。

## Android 真机 P1/P2 排查（2026-12-31）

- **页面链路**：list→scene（island，修复后底栏完整）→点底栏「收藏」→ CTA 进 detail（无底栏）→ 系统返回键回 scene（底栏恢复、选中保持收藏）→ 返回 list；`tabbar` 演示页 5 个槽位逐一点击全部切换；总览页真实滑动两次滚动，懒挂载卡片正常渲染。均无 `[mx-nav-err]` / Error / Exception。
- **返回键 / 手势**：系统返回键、右侧边缘返回手势均正常回到上一页；底栏胶囊底部（y≈2570，紧邻手势条上方）点击仍命中槽位，未误触系统手势。
- **Props**：`theme` 自定义（选中橙 / 未选灰 / 指示绿）生效；`preset=dark`、`preset=brand` 生效；`items` 3 项 / 6 项 / 超长文案（我的收藏夹）渲染不裁切，3 项点击中间槽命中；`motion=false` 录屏检测仅 1 帧变化（无动画帧）；探针页运行时切 variant（island→line→flip→orbit）正常；外部改 v-model 触发切换正常；`paused=true` 冻结在旧帧、恢复后续播到目标；`renderScale` 初始 0.6 与运行时切换见 PERF-AND-RENDERSCALE-RT-01。
- **键盘 / 安全区**：探针页聚焦输入框软键盘弹出，页面内容区收缩、底栏被键盘覆盖（宿主布局决定），收起键盘后底栏恢复；`scene` / `tabbar` 底栏均位于手势条上方无遮挡。
- **前后台**：动画进行中按 Home 退后台再唤起，App Hide / Show 正常，恢复后选中态与画面正确。
- **系统设置**：字体缩放 1.3 时页面文字放大、canvas 底栏尺寸不变；切系统深色模式应用保持浅色外观（未做自动深色，由宿主 theme/preset 控制）且渲染正常；两项均已恢复原值。
- **gfxinfo（10 款 `auto=1200`，10s，reset 后采集，真机当前活动模式 90Hz）**：

| 款 | 帧数 | Janky | Janky(legacy) | p95 | p99 |
|---|---|---|---|---|---|
| expand | 318 | 0 (0.00%) | 0 (0.00%) | 5ms | 6ms |
| island | 234 | 0 (0.00%) | 4 (1.71%) | 9ms | 12ms |
| line | 482 | 0 (0.00%) | 0 (0.00%) | 5ms | 7ms |
| lens | 354 | 0 (0.00%) | 0 (0.00%) | 5ms | 6ms |
| flip | 310 | 0 (0.00%) | 0 (0.00%) | 5ms | 7ms |
| orbit | 313 | 0 (0.00%) | 0 (0.00%) | 5ms | 6ms |
| drawer | 203 | 0 (0.00%) | 0 (0.00%) | 6ms | 7ms |
| spot | 269 | 0 (0.00%) | 1 (0.37%) | 7ms | 9ms |
| split | 245 | 0 (0.00%) | 0 (0.00%) | 6ms | 7ms |
| ink | 246 | 0 (0.00%) | 0 (0.00%) | 5ms | 6ms |

- **冷启动首动画**：`auto=1200` 首次动画在 onLoad 后约 1.16s 开始（与 1200ms 自动周期一致），首动画 45 帧、均 10.9ms/帧；真机未复现模拟器口径的 1–3s 预热停顿。
- **长跑压力**：island 连续 200 次真实点击（约 20s/100 次）并静置 25s：TOTAL PSS 192.9MB → 205.7MB → 213.5MB → 静置后 205.9MB，Java Heap 稳定（~22MB），日志 0 错误；表现为分配缓存波动，未见持续增长。
- **未覆盖（如实说明）**：分屏 / 小窗、横屏旋转（调试基座竖屏锁定）、真机改显示大小/密度（已有 AVD 适配矩阵覆盖）、锁屏解锁（设备有锁屏密码），未在本轮操作。

## Android 真机自定义扩展排查（2026-12-31）

- **主题 18 token**：`activeColor / inactiveColor / barColor / barColorFrom / barColorTo / labelColor / labelActiveColor / fontSize / fontWeight / fontFamily / iconSize / iconStrokeWidth / indicatorColor / radius / paddingX / paddingY / heightScale / shadowIntensity` 在 island 组合注入与 line 渐变主题下均渲染生效；`barColor` 单色派生渐变正常；`preset=dark|brand` 生效，且 `theme` 覆盖 `preset`（line + dark + activeColor 红验证）；`heightScale=0.7` 视觉缩小后按视觉位置点击 发现 / 我的 / 首页 全部命中。
- **items 单项覆盖**：按 3.2 矩阵逐款验证（expand / island / line / lens / flip / orbit / drawer / spot 截图；3 项中间槽点击命中）。发现并修复 2 处问题（见下）。
- **边界**：`items=[]` 不绘制不崩溃；1 / 2 / 8 项正常渲染不崩溃（1 项落在首槽不居中）；未知 icon id 回退为 home 兜底；`items` 自定义 key 外部 v-model 正常。
- **运行时更新**：探针页「换主题」「换items」热切换生效且无报错；`theme` 整体替换对象可用。
- 证据：本地临时采集目录（探针截图与日志，不入库）。

## PERF-CUSTOM-DRAWER-ITEM-01（drawer 单项 color/activeColor 在默认主题下不生效）

- 现象：drawer 传 `items[].color / activeColor` 但未传 `theme/preset` 时，卡片仍用默认 5 色板（选中卡不变橙、未选卡不变深）。
- 根因：`drawCard` 用 `theme.isDefault` 直接短路到默认色板，未判断单项覆盖。
- 修复：`hasItemCardColor = item.color != null || item.activeColor != null`，默认主题下也走自定义卡色派生。
- 回归：真机 drawer 选中首页卡变 `#ff3300`、发现未选卡变 `#222222`，其余卡片与标签/图标正常。

## PERF-CUSTOM-ISLAND-LABEL-01（island 选中标签忽略 labelActiveColor）

- 现象：主题同时设 `labelColor` 黄与 `labelActiveColor` 品红时，island 选中标签显示黄色。
- 根因：`nav-island.uts` 的 `labelColorOf` 取 `theme.labelColor`，未按约定取选中标签色 `labelActiveColor`。
- 修复：回退改用 `theme.labelActiveColor`（默认值与原 `COLOR_LABEL` 相同，零回归）。
- 回归：真机 island 主题组合下选中标签为品红；单项 `labelColor` 覆盖优先级不变。

## PERF-CUSTOM-PADX-HIT-01（paddingX 下点击中心未同步内缩）

- 现象：主题 `paddingX` 较大时，绘制槽位按 `paddedSlots` 内缩，但命中中心仍用原始槽位；点视觉上的最左/最右图标会选中相邻项（island paddingX=120 时点视觉「我的」命中「收藏」）。
- 根因：`getNavHitCenters` 未接收 `paddingX`，host 只在范围判断外圈减去 `padX`。
- 修复：`getNavHitCenters` 增加 `padX` 参数，对绘制使用 `paddedSlots` 的款型（02/03/04/05/07/08/10）同步内缩命中中心；去掉重复的 `halfGap - padX` 收紧。
- 回归：真机 island `paddingX=120` 点视觉「我的」→ 命中 `person`、点视觉「首页」→ 命中 `home`。

## PERF-AND-ORBIT-HIT-01（06 环轨居中点击失效）

- 现象：真机点击 06 orbit 任意槽位均无选中变化。
- 根因（两处）：
  1. `mx-bottom-nav.uvue` 点击边界判断用 `centers[0]` / `centers[last]` 当作最小 / 最大；orbit 的 `getNavHitCenters` 按 item 下标返回、随选中重排后序列非升序，区间判断恒为越界，所有点击被提前 return。
  2. `nav-registry.uts` orbit 分支 `|off|=2` 的命中中心误写为 `479.5 + off * 305.5`（得 -131.5 / 1090.5），应为 `479.5 ± 305.5`（174 / 785），导致两端槽位不可达、近邻命中也落到错误槽位。
- 修复：边界改为取 centers 最小 / 最大值计算；`|off|=2` 改为 `479.5 - 305.5` / `479.5 + 305.5`。
- 回归：真机 orbit 连续点击 收藏 / 我的 / 消息 等槽位均命中且选中态与文案正确；两文件 `cli lsp lint` 0 诊断；DEBUG 已复位 false。
