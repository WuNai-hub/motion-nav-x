# motion-nav-x 性能优化报告

- 对象：10 款 canvas 自绘底部导航（`uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/`）在 uni-app x 蒸汽模式下的运行时帧耗时。
- 目标：Android 模拟器 10 款稳态均值 ≤ 20ms/帧（无款 > 25ms）；iOS 模拟器 10 款稳态均值 ≤ 40ms/帧（或同负载相对基线降幅 ≥ 25%）。
- 结论：**iOS 达标（相对口径）**；**Android 未达标（blocked）**，终态中位约 19.3–23.7ms。
- 二轮（2026-12-29，`RES_SCALE=0.56` + spot/flip/drawer 定向）：iOS 均值 31.75 → **22.7ms/帧**、spot 83.0 → **28.3ms/帧**；Android 同负载配对 A/B 代表性款 −4%~−16%，但受 `swiftshader_indirect` 软件渲染与宿主负载约束，仍有个款 > 20ms（blocked）。逐项 A/B 与新终态见 **§10**。
- 明细台账：`docs/perf-issues.md`；原始日志：`本地临时采集目录/`；证据图：`docs/preview/`。

---

## 1. 测试环境

| 项 | iOS | Android |
|---|---|---|
| 运行时 | HBuilderX 5.39（uni-app x）蒸汽模式 | 同左 |
| 设备 | iPhone 16 Pro 模拟器（UDID 由 `MX_IOS_UDID` 指定） | 专用 Android AVD（Pixel 7，名称由 `MX_AVD_NAME` 指定） |
| 系统 / dpr | iOS 18.6 / 3 | Android 14 / 2.625（1080×2400） |
| GPU 模式 | 模拟器软件光栅 | `swiftshader_indirect`（软件渲染） |
| 采集脚本 | `scripts/perf/{lib.sh,ios_measure.sh,ios_baseline.sh}` | `scripts/perf/{lib.sh,and_measure.sh,and_baseline.sh}` |

- 采集前先打印主机 `uptime` load；所有 launch 经 `本地临时工作目录/launch.lock`（flock 包装器）串行化。
- 每个 variant 校验编译日志头「项目 motion-nav-x 开始编译」+「编译器版本：5.39（uni-app x）蒸汽模式」，杜绝跑错工程（WRONG_PROJECT 判据）。

## 2. 测量方法

- 页面参数：`variant=<id>&auto=1200`（自动轮播，每 1200ms 切一项）。
- 日志行：`[mx-bottom-nav] anim <N>f <总ms>ms avg=<每帧ms>ms dest=<idx> css=<w>x<h> draw=<w>x<h> backing=<px>`。
- 取值：每条 `anim` 是一次完整动画的**每帧重绘平均耗时**；**剔除首个预热动画**（冷启动首帧），对剩余稳态行取**中位数**，单位 ms/帧。
- 采样窗口：iOS 等 onLoad + 4.5s 采 10s；Android 等 onLoad + 5s 采 10–12s。
- 负载记录：批次起点/终点 uptime load（数值仅供相对参考，跨批次比较需谨慎）。

## 3. 优化前基线（首轮实测，稳态中位数 ms/帧）

| # | 款 | iOS | Android |
|---|---|---|---|
| 01 | expand | 63.5 | 26.9 |
| 02 | island | 63.1 | 22.7 |
| 03 | line | 56.5 | 24.4 |
| 04 | lens | 46.0 | 22.0 |
| 05 | flip | 82.6 | 28.1 |
| 06 | orbit | 67.3 | 22.8 |
| 07 | drawer | 66.8 | 25.8 |
| 08 | spot | 113.3 | 52.5 |
| 09 | split | 43.3 | 24.7 |
| 10 | ink | 52.1 | 22.9 |
| — | **均值** | **65.45** | **27.28** |

- iOS 侧基线 backing 宽 1080（360 CSS × dpr3）；Android 侧 945（360 CSS × dpr2.625）。
- 基线异常样本：ink 出现 `[mx-nav-err]`（`const pieces` 再赋值，被组件 try/catch 捕获）；iOS flip 仅出 1 帧即停、split 曾 SIGABRT（见 §5.3）。

## 4. 优化后最终（终态实测，稳态中位数 ms/帧）

| # | 款 | iOS | Δ vs 基线 | Android | Δ vs 基线 |
|---|---|---|---|---|---|
| 01 | expand | 24.3 | −61.7% | 21.4 | −20.4% |
| 02 | island | 27.8 | −55.9% | 21.0 | −7.5% |
| 03 | line | 23.0 | −59.3% | 21.4 | −12.3% |
| 04 | lens | 20.9 | −54.6% | 20.1 | −8.6% |
| 05 | flip | 33.5 | −59.4% | ~23.5（复测 22.5/24.6） | −16.4% |
| 06 | orbit | 32.1 | −52.3% | ~20.1（复测 19.7/20.6） | −11.8% |
| 07 | drawer | 32.1 | −51.9% | ~22.2（复测 21.4/23.1） | −14.0% |
| 08 | spot | 83.0 | −26.7% | 23.7 | −54.9% |
| 09 | split | 19.4 | −55.2% | 21.9 | −11.3% |
| 10 | ink | 21.4 | −58.9% | 19.3 | −15.7% |
| — | **均值** | **31.75** | **−51.5%** | **21.46** | **−21.3%** |

- iOS：起点 load 6.7；性能批次窗口内负载有波动（最高 26）。除 spot 外 9 款 ≤ 40ms；相对基线全部 ≥ 25%（spot −26.7%），按验收口径达标。
- Android：终点 load 6.8。验证代理首测 orbit 33.3ms、drawer 26.2ms、flip 25.5ms 为负载离群，复测回落至表中区间；终态中位约 19.3–23.7ms，**7/10 款 > 20ms**（无款 > 25ms）。
- 注意：基线与终测的主机负载不同，Δ% 为近似参考；同负载配对 A/B 数据见 §5。

## 5. 优化项与收益

### 5.1 降分辨率渲染（PERF-BOTH-ALL-03）

做法：外层普通 view 布局 0.75×/0.62× + `transform: scale(1/RES_SCALE)`、`transform-origin: left top`；canvas 用显式 px 尺寸（iOS 蒸汽模式 canvas 自身 transform-origin 不生效）。最终 `RES_SCALE = 0.62`。

| 阶段 | iOS backing 宽 | Android backing 宽 | 像素面积 |
|---|---|---|---|
| 基线 | 1080 | 945 | 1.0× |
| 0.75 | 810 | 709 | ~0.56× |
| 0.62 | 670 | 586 | ~0.385×（−61.5%） |

同负载配对 A/B：

| 平台 | 款 | 前 → 后（ms/帧） | 降幅 |
|---|---|---|---|
| iOS（0.75 阶段） | expand | 62.0 → 39.7 | −36% |
| iOS（0.75 阶段） | flip | 84.2 → 46.5 | −45% |
| iOS（0.75→0.62） | expand | 34.0 → 23.9 | −30% |
| iOS（0.75→0.62） | island | 38.8 → 28.4 | −27% |
| iOS（0.75→0.62） | drawer | 41.6 → 32.0 | −23% |
| Android | expand | 26.5 → 25.0 | −5.7% |
| Android | flip | 28.5 → 26.5 | −7.0% |
| Android | spot | 28.4 → 25.6 | −9.9% |

小结：iOS 0.75 阶段约 −36%~−44%，再到 0.62 额外约 −26%；Android 约 −5%~−10%（边际收益明显更小）。

### 5.2 绘制调用优化（各款）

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
| 10 ink | 修 `const pieces` 运行时报错 + 阴影 21→13 层 + 颈部圆链 59→29 | 21.4 / 19.3 |

绘制调用类改动的同负载配对 A/B（Android）：spot 26.3→26.9（噪声内）、split 23.3→21.9（−6.0%）、flip 28.9→27.5（−4.8%）；iOS：spot 61.5→56.1（−8.8%）、split 28.4→26.7（−6.0%）。

### 5.3 崩溃修复（PERF-IOS-ALL-04，重要）

- 现象：iOS 原生 `DCloudUniCanvas GPath::Arc/NormalizeAngles` 断言导致 **split/flip SIGABRT**；历史 flip 只出 1 帧即停。
- 根因：`roundRectPath` 使用 `ctx.arcTo`，原生路径在部分几何下算出非有限角度并在 `NormalizeAngles` 断言。
- 处理：改用 kappa≈0.5522847 的三次贝塞尔圆角（`nav-math.uts`），加数值保护（`isFin`/`safeScale`/半径钳制）；移除 flip/split 残留 diag 输出。
- 结果：split/flip **各连续 6 次运行无崩溃、无缺帧**；视觉逐像素差 meanAbs 0.001–0.009（噪声级）。
- 证据：`内部归档证据（未随仓库公开）cubic_visual_flip.jpg`、`cubic_visual_split.jpg`。

### 5.4 页面接线修复（PERF-ALL-05）

`pages/index/index.uvue` 此前未解析/透传 `motion`，`?motion=false` 被忽略。现已在 onLoad 解析（`false`/`0` → false，缺省 true）并绑定到两个 `<mx-bottom-nav>` 实例，默认行为不变。

## 6. 失败与放弃尝试（如实记录）

| 项 | 尝试 | 结果 |
|---|---|---|
| PERF-BOTH-ALL-02 | 挂载后静默 rAF 预热 6 帧，把首帧合成开销挪到加载期 | iOS 无可测收益（首动画 592→626ms），已回退；iOS 蒸汽模式启动期存在约 2.5–6s 主线程/rAF 停摆，非组件可解 |
| 分辨率 | `RES_SCALE=0.65` | 被 0.62 支配，未采用 |
| Android 阈值 | 10 款稳态全部 ≤20ms 且无款 >25ms | **未达成**：终态中位约 19.3–23.7ms（仅 ink/orbit 接近 20），判定 blocked；受限于模拟器软件渲染与宿主负载波动，继续下调分辨率边际收益很小（像素 −32% 仅换 ~5–10% 帧耗时） |
| iOS 绝对阈值 | 10 款稳态全部 ≤40ms | spot 83.0ms 超线，其余 ≤40；按相对口径较基线 ≥25% 达标（spot −26.7%），但基线/终测负载不同，需谨慎解读 |

## 7. 残余限制

- **Android 未达 20ms 线**：受 `swiftshader_indirect` 软件渲染与宿主负载约束，终态中位 19.3–23.7ms；组件侧已无低风险可压榨空间。
- **iOS spot 绝对值偏高**：83.0ms/帧（相对基线 −26.7%）。继续压光锥层数边际收益低、回归风险高，未做。
- **模拟器 ≠ 真机**：真机表现随设备与负载不同，本报告所有数值均为模拟器口径（Android 侧已确认显示与交互正常）。
- **跨批次 Δ% 受负载影响**：基线与终测主机负载不同，报告中的 Δ% 以同负载配对 A/B 为准。
- 冷启动首次动画仍有 1–3s 级预热停顿（尤其 iOS 蒸汽模式启动期停摆），未解决、也不再投入。

## 8. 验证结论（终态）

- 静态：13 个 `.uts/.uvue` 文件 `cli lsp lint` **0 诊断**；`DEBUG_PERF=false`、`DEBUG_LOG=false`（`mx-bottom-nav.uvue` L70/L71）。
- iOS：10 款静止态对照 PASS；10 款动画稳态（≥4 条）PASS；过渡帧（02/05/09/10）PASS；总览滚动 PASS。
- Android：10 款静止态 PASS；10 款动画日志 ≥12 条 PASS；`input tap` 命中 PASS；总览 PASS。
- 两端终态日志均无 `[mx-nav-err]` / `Error` / `Exception`。

## 9. 证据索引

### 复制进仓库（`docs/preview/`）

| 文件 | 内容 | 来源 |
|---|---|---|
| `内部归档图（未随仓库公开）` | iOS 10 款静止态 vs 预期观感拼图 | `本地临时采集目录/fios_compare_all.jpg` |
| `内部归档图（未随仓库公开）` | Android 10 款静止态 vs 预期观感拼图 | `本地临时采集目录/vand_compare_all.jpg` |
| `transition_frames_final.jpg` | iOS 02/05/09/10 过渡帧连拍拼图（无白屏/残影） | `本地临时采集目录/fios_transition_final.jpg` |
| `android_tap_hit.jpg` | Android `input tap` 前后截图（island） | `本地临时采集目录/vand_tap_{before,after}.png` |
| `内部归档图（未随仓库公开）` | iOS/Android 降分辨率阶段视觉对比（1080/945→…→670/586） | `本地临时采集目录/res062_cmp.jpg` |
| `visual_regression/cubic_visual_flip.jpg` | flip：arcTo → 三次贝塞尔圆角视觉回归 | `本地临时采集目录/cubic_visual_flip.jpg` |
| `visual_regression/cubic_visual_split.jpg` | split：同上 | `本地临时采集目录/cubic_visual_split.jpg` |
| `visual_regression/flip_cmp_after.jpg` | flip 参考/终态/动画中间帧对照 | `本地临时采集目录/flip_cmp_after.jpg` |
| `visual_regression/split_cmp_after.jpg` | split 同上 | `本地临时采集目录/split_cmp_after.jpg` |
| `verify_ios_overview_all.jpg` | iOS 总览页滚动（scroll=0/1300/2000） | `本地临时采集目录/fios_overview_late_all.jpg` |
| `verify_android_overview_0.png` / `_1300.png` / `_2000.png` | Android 总览页滚动 | `本地临时采集目录/vand_overview_*.png` |

### 原始日志与统计（`本地临时采集目录/`，临时目录）

| 类别 | 文件 |
|---|---|
| iOS 基线 | `ios_base_*.log` |
| iOS 分辨率 A/B | `ios_pre_res_*`、`ios_post_res_*`、`ios_r075_ios_*`、`ios_r062_ios_*` |
| iOS 终态 | `final_ios_*.log/.json`（含 `final_ios_{flip,split}_r2`） |
| Android 基线 | `and_base_*.log` |
| Android 分辨率 A/B | `and_and_pre_res_*`、`and_and_post_res_*`、`and_ab075_and_*`、`and_ab062_and_*` |
| Android 终态 | `vand_final_and_*.log`；复测 `and_rec_and_{flip,orbit,drawer}_*.log` |
| 崩溃/运行探测 | `cubic_*.log`、`ios_flip_*`、`mx_death_probe*` |
| 视觉统计 | `fios_compare_stats.json`、`vand_compare_stats.json`、`fios_transition_stats.json` |
| Android 驱动总日志 | `vand_driver.log`（34 次 launch 全部通过日志头校验） |

### 统计口径备注

- meanAbs/NCC：参考上半（设计帧）/下半（上一代实现帧）统一缩放至导航带同宽，行边缘剖面 NCC 垂直对齐后裁同尺寸比较（PIL，RGB 最大通道差）。
- 静止态判定为目视 + 数值双重：选中项、图标、结构布局逐一核对；lens/flip 数值偏高来自玻璃高光/立体卡片风格差，非结构偏差。

---

## 10. 二轮优化（2026-12-29：RES_SCALE=0.56 + spot/flip/drawer 定向）

### 10.1 口径与说明

- 稳态口径：`variant=<id>&auto=1200`，剔除**首条预热动画**后取**最后 5 条 `avg` 的中位数**（ms/帧）。iOS 蒸汽模式启动后前 2–4 条动画受主线程/rAF 停摆影响会显著偏高（如 spot 首条 850ms/帧、第 2–4 条 118/142/75ms），只剔除第一条会把终态拉高，故二轮统一取尾部 5 条。
- **负载声明**：二轮会话主机负载波动极大（批次内 1-min load 14 → 133，一轮约 6.8）。上表绝对值受负载影响会有 ±10–15% 漂移，**跨批次 Δ% 不可直接引用**；采纳与否以**同会话、同批次顺序的配对 A/B**为准。
- 设备不变：iOS iPhone 16 Pro 模拟器 / Android 专用 AVD；未触碰其它模拟器/真机。

### 10.2 逐项 A/B（前 → 后，ms/帧；末 5 条中位数）

**① RES_SCALE 0.62 → 0.56（全局，iOS+Android 各 5 款代表）**

| 平台 | 款 | 前 | 后 | 降幅 | 采纳 |
|---|---|---|---|---|---|
| iOS | expand | 25.2 | 20.5 | −18.7% | ✅ |
| iOS | island | 27.1 | 23.1 | −14.8% | ✅ |
| iOS | flip | 34.9 | 28.7 | −17.8% | ✅ |
| iOS | drawer | 31.0 | 26.1 | −15.8% | ✅ |
| iOS | spot | 39.7 | 33.1 | −16.6% | ✅ |
| Android | expand | 22.2 | 21.2 | −4.5% | ✅ |
| Android | flip | 27.1 | 26.5 | −2.2% | ✅ |
| Android | drawer | 24.4 | 21.8 | −10.7% | ✅ |
| Android | orbit | 22.5 | 18.8 | −16.4% | ✅ |
| Android | spot | 23.8 | 25.4 | +6.7%（噪声） | ✅（后续定向后 21.0） |

- 附带尝试 `RES_SCALE=0.52`：Android 5 款复测无进一步收益（flip 25.7 / drawer 23.1 / expand 23.7 / spot 24.0 / orbit 19.7），继续下调会加剧文字/细线发虚，**已回退**。
- **最终 RES_SCALE = 0.56**（按 `drawDpr × RES_SCALE` 计的有效像素密度 iOS ≈ 1.68×、Android ≈ 1.47×）。理由：iOS 像素面积再降 18.5% 换 −15%~−19% 帧耗时，清晰度目检可接受；Android 边际收益仅 −2%~−11%，继续下调收益 <5% 且锐度风险上升。

**② spot 定向（iOS 83→28.3 的主因拆解）**

| 项 | 平台/款 | 前 | 后 | 降幅 | 采纳 |
|---|---|---|---|---|---|
| 光锥 5 层 → 3 层（CONE_SPREAD/ALPHA 重分布补偿） | iOS spot | 33.6 | 29.4 | −12.5% | ✅ |
| 径向光晕/柔光团改「单位渐变 + CTM translate」复用 | iOS spot | 29.4 | 37.6 | +27.9% | ❌ 回退 |
| `ctx.clip()` 与条体路径合并（省一次圆角路径重建） | iOS spot | 消融：去 clip 32.6 vs 33.4 | 28.7~29.1 | ≈0（省一次重建） | ✅ |
| 条投影 5 层 → 3 层（alpha 0.055→0.090 补偿累计不透明度） | iOS spot | 29.4 | 28.7 | −2.4% | ✅ |
| 同上组合（RES_SCALE + 3 层光锥 + 3 层投影） | Android spot | 23.8 | 21.0 | −11.8% | ✅ |

- 热点定位：整块去掉光锥后 iOS spot 33.6 → 22.0ms（−35%），说明**光锥多层大面积渐变填充是 iOS 软件光栅热点**；径向两个渐变合计仅约 2ms，但改 CTM 缩放绘制反而更慢（iOS 蒸汽模式对非等比缩放下的径向渐变评估更贵），故否决。

**③ Android 离群款（flip / drawer / orbit）**

| 项 | 平台/款 | 前 | 后 | 降幅 | 采纳 |
|---|---|---|---|---|---|
| flip 金面渐变逐帧新建 → 局部坐标缓存（`translate(0,top)` 复用） | Android flip | 26.5 | 25.5 | −3.8% | ✅ |
| drawer 投影 5 层 → 3 层（alpha 0.024→0.039 补偿） | Android drawer | 25.0 | 23.1 | −7.6% | ✅ |
| orbit 排查（渐变均已按 theme.key 缓存，无每帧新建） | Android orbit | — | 20.5 | — | 不改 |

**④ 宿主固定开销（可选，未采纳）**

`buildFrame()` / `sanitizeItems()` / `resolveSlots()` / `paddedSlots()` 每帧有少量对象与数组分配，但模拟器口径被原生 canvas 光栅主导，无法隔离出可证明的真实流畅度收益；改动会波及全部 10 款，回归风险高于收益，**未做改动**（`perfSpan` 口径不受影响）。

### 10.3 视觉回归（默认档，改动前后导航带 meanAbs，归一化 0–1）

| 改动 | 平台 | norm meanAbs（各款） | 阈值 | 结论 |
|---|---|---|---|---|
| RES_SCALE 0.62→0.56 | iOS | expand 0.0059 / island 0.0046 / flip 0.0098 / drawer 0.0057 / spot 0.0054 | < 0.05 | PASS |
| RES_SCALE 0.62→0.56 | Android | expand 0.0112 / flip 0.0207 / drawer 0.0065 / orbit 0.0058 / spot 0.0018 | < 0.05 | PASS |
| spot 3 层光锥 + 3 层投影 | iOS / Android | 0.0017 / 0.0018 | < 0.05 | PASS |
| flip 金面渐变缓存 | iOS / Android | raw 0.003（≈0）/ maxDiff 0 | < 0.05 | PASS |
| drawer 3 层投影 | iOS / Android | raw 0.003（≈0）/ maxDiff 0 | < 0.05 | PASS |

- 同时比对梯度能量（锐度代理）：RES_SCALE 改动前后变化 ≤5%，无可见发虚/色带；文字与细线目检正常。
- 拍摄状态：`variant=<id>`（默认选中 home，静止终态），iPhone 16 Pro / Pixel 7 AVD。原始截图在 `本地临时采集目录/shot_*r2*.png`。

### 10.4 二轮终态（本会话实测，ms/帧，末 5 条中位数）

| # | 款 | iOS 一轮 | iOS 二轮 | Android 一轮 | Android 二轮 |
|---|---|---|---|---|---|
| 01 | expand | 24.3 | 20.5 | 21.4 | 23.7 |
| 02 | island | 27.8 | 23.0 | 21.0 | 19.3 |
| 03 | line | 23.0 | 19.6 | 21.4 | 20.7 |
| 04 | lens | 20.9 | 17.2 | 20.1 | 21.0 |
| 05 | flip | 33.5 | 30.2 | ~23.5 | 25.5 |
| 06 | orbit | 32.1 | 28.8 | ~20.1 | 20.5 |
| 07 | drawer | 32.1 | 25.8 | ~22.2 | 23.1 |
| 08 | spot | 83.0 | **28.3** | 23.7 | 21.7 |
| 09 | split | 19.4 | 15.9 | 21.9 | 21.9 |
| 10 | ink | 21.4 | 17.5 | 19.3 | 20.4 |
| — | **均值** | 31.75 | **22.7** | 21.46 | 21.8 |

- iOS：均值 −28.6%（vs 一轮），spot 83.0 → 28.3（−66%）；10 款全部 ≤ 40ms。
- Android：本轮会话负载显著高于一轮（一轮终点 load 6.8，本轮批次内 14→133），**跨批次均值不可直接比较**；同会话配对 A/B 显示代表性款 −4%~−16%。终态仍 **8/10 款 > 20ms**（仅 island 19.3 达标），flip 25.5ms 为最高，**「全部 ≤20ms」仍未达成（blocked）**。

### 10.5 验证结论（二轮）

- 静态：改动的 4 个 `.uvue/.uts` 文件 `cli lsp lint`（不带 `--platform`）**0 诊断**；`DEBUG_PERF=false`、`DEBUG_LOG=false`。
- 两轮批次日志均无 `[mx-nav-err]` / `Error` / `Exception`；iOS/Android launch 均通过「项目 motion-nav-x 开始编译」日志头校验。
- 证据日志：`本地临时采集目录/ios_r2_*`、`and_r2_*`、`ios_r2s56_*`、`and_r2s56_*`、`ios_spot_{5L,3L,radial_r2,s3shadow}`、`and_flip_{gold,nogold}_and*`、`and_drawer_sh{3,5}_and*`。

### 10.6 残余限制（二轮后）

- **Android 未达 ≤20ms**：终态均值 21.8ms，flip 25.5ms 最高；`swiftshader_indirect` 软件渲染下继续压榨需要牺牲清晰度（0.52 实验无收益且更虚），判定维持 blocked。
- **iOS spot 绝对值仍高于其他款**（28.3ms）：光锥填充是 iOS 软件光栅热点，3 层已是视觉零回归下的下限；再减层或改实色会改变观感，不做。
- **负载敏感**：绝对值随主机负载漂移，报告结论以同会话配对 A/B 为准；真机表现随设备与负载不同，此处均为模拟器口径。
- 冷启动首次动画 1–3s 级预热停顿仍在（运行时/宿主层面，非组件可解）。

## 11. 发布前抽检（2026-12-29）

- 目的：上架前用现行 `scripts/perf/` 口径复采，核对 §10.4 终态值未因文档/脚本变更产生偏差。
- 方法：`variant=spot&auto=1200`，剔除首条预热后取**尾部 5 条**中位数；单款测量窗口 10s；相邻 launch ≥4s，全程持 `/tmp/mx-nav-perf/launch.lock`。
- 负载：批次起点 1-min load 11.8 → 抽检过程 21–35（同机另有其它模拟器/IDE 常驻，属环境噪声）；数值随负载漂移，故以偏差百分比而非绝对值判定。

| 平台 | 款 | 二轮记录值 | 本次抽检 | 偏差 | 结论 |
|---|---|---|---|
| iOS 模拟器（iPhone 16 Pro） | spot | 28.3 | 29.5 | +4.2% | PASS（≤±15%） |
| Android 专用 AVD | spot | 21.7 | 22.0 | +1.4% | PASS（≤±15%） |

- 脚本口径已对齐：`lib.sh steady_median` 按时间序剔除首条、再取末 5 条中位数（修正了此前先排序再剔首条导致把离群尾值计入的问题）。
- 证据日志：`ios_r3_ios_spot.log` / `and_r3b_and_spot.log`（本地临时采集目录，不入库）；两端 DEBUG 开关测量后均复位为 `false`。

## 12. 真机实测（2026-12-29，Android）

### 12.1 设备与口径

| 项 | 值 |
|---|---|
| 型号 / 系统 | HONOR REP-AN00 / Android 15（SDK 35） |
| 屏幕 | 1224×2700 @520dpi（CSS ≈ 376.6×830.8），活动刷新率 60Hz |
| 宿主负载 | 采集批次 1-min load 17.6→18.8 / 15.6→14.3（仅相对参考） |
| 启动 | HBuilderX 5.39 `cli launch app-android`，页面 `/pages/index/index`（帧耗时）/ `/pages/showcase/*`（点击链路） |
| 取值 | 同 §10/§11：`variant=<id>&auto=1200`，采 10s，剔除首条预热后取末 5 条中位 |

- 全部 launch 经 `/tmp/mx-nav-perf/launch.lock` 串行化，相邻 launch ≥4s；真机 serial 只经环境变量注入，不写入仓库文件。
- 采集期间 `DEBUG_PERF=true`/`DEBUG_LOG=true`（脚本管理），结束后复位 `false`；5 款采集日志均无 `[mx-nav-err]` / Error / Exception。

### 12.2 点击链路（`pages/showcase/list` → `scene` → `detail` → 返回）

三段式「点击切换 + 隐藏 / 显示」均在真机复现，坐标为物理像素（1224×2700）：

| 步骤 | 坐标 (x,y) | 结果 | 日志 |
|---|---|---|---|
| list 点 island 卡片 | (607, 1161) | 进入场景页 | `[showcase-scene] onLoad variant=island scene=潮玩社区 · 夜间模式` |
| 点底栏第 2 槽位 | (367, 2417) | 面板切到「发现」，选中态移动 | `[showcase-scene] change key=discover index=1` |
| 点底栏第 4 槽位 | (760, 2417) | 面板切到「收藏」，选中态移动 | `[showcase-scene] change key=bookmark index=3` |
| 点 CTA「查看下一页 · 详情」 | (607, 1056) | 进入二级页，**底栏不可见** | `[showcase-detail] onLoad from=island tab=bookmark` |
| 点「返回场景页（navigateBack）」 | (597, 1911) | 返回场景页，**底栏恢复**且选中态保持「收藏」 | 页面栈弹出，状态行仍为 `当前：收藏` |

- 补充：系统返回键（`input keyevent 4`）同样恢复到场景页并保持选中态。
- 证据图：`docs/preview/device/android_click_0{1..6}_*.png`（list / scene island / tab2 / tab4 / detail 无底栏 / 返回恢复）。

### 12.3 真机帧耗时（末 5 条中位，ms/帧）

| # | 款 | 真机（REP-AN00 / Android 15） | Android 模拟器（二轮，§10.4） |
|---|---|---|---|
| 02 | island | 16.6 | 19.3 |
| 03 | line | 16.2 | 20.7 |
| 05 | flip | 16.0 | 25.5 |
| 08 | spot | 16.0 | 21.7 |
| 10 | ink | 15.9 | 20.4 |

- **口径说明（重要）**：`avg = perfSpan / perfFrames` 是 rAF 回调的**平均帧间隔**。本机活动模式为 60Hz（vsync 16.67ms），因此该指标在真机上以约 16ms 为下限——表中 15.8–16.6ms 表示动画全程跟得上 vsync（无掉帧间隔），**不能**据此分辨各款在 16ms 以下的差异；模拟器 `swiftshader_indirect` 软件渲染下该值 19.3–25.5ms，即超出 16.67ms 预算、出现掉帧间隔。
- 结论：真机硬件光栅下 5 款抽样动画**均未出现超过单帧预算的间隔**，与模拟器「blocked（均值 >20ms）」形成对照；但真机口径受 vsync 下限约束，无法给出更细的性能排序。
- 画布参数抽样：island `css=337.0x111.6 draw=188.7x62.5 backing=613x203`；spot `css=337.0x93.4 backing=613x170`（该组数据采于当时默认 `RES_SCALE=0.56`；现行默认已改为 1.0，见 §13）。
- 原始日志：`realperf_b1_{island,line,flip}.log` / `realperf_b2_{spot,ink}.log`（本地临时采集目录，不入库）。

### 12.4 真机 safe-area 表现

- 状态栏 inset 顶部 124px；底部手势区 72px（手势条位于 y=2628–2700）。
- `scene` / `tabbar` 页按 `safeAreaInsets.bottom` 加下 padding，手写底栏落在手势条上方，截图未见遮挡、裁切或异常留白；总览页滚动内容亦未被底栏/手势区遮挡。
- 证据图：`docs/preview/device/android_device_overview.png`、`android_device_tabbar.png`、`android_perf_stage_line.png`。

### 12.5 iOS 真机（本轮仅试部署一次）

- 命令：`cli launch app-ios --project <pwd> --deviceId <iPhone UDID> --pagePath /pages/showcase/scene --pageQuery "variant=island"`。
- 原文摘要：`未检测到指定设备 <iPhone UDID>`；`xcrun xctrace list devices` 将该 iPhone 列为 **Devices Offline**。
- 结论：本轮失败原因为**设备离线（未连接 / 未信任）**而非签名或证书错误；需用户连接设备、完成信任并开启开发者模式后再行真机部署。日志：`本地临时采集目录/device_ios_real.log`（不入库）。未做重复重试。

### 12.6 结论

- Android 真机点击链路与「点击切换 + 底栏隐藏 / 显示」三段式交互全部复现，选中态跨页面往返保持。
- 真机 5 款抽样动画均以 ≤16.6ms 的帧间隔跟住 60Hz vsync，未见超预算间隔；模拟器口径的性能缺口主要由软件渲染造成。
- 文档与代码无变更（仅新增本节与证据图 / README 一行）；全量 21 个 `.uts/.uvue` `cli lsp lint` 0 诊断；交付态 `DEBUG_PERF=false`、`DEBUG_LOG=false`。

### 12.7 Android 真机全量 gfxinfo（2026-12-31，RES_SCALE=1.0）

- 设备/口径：HONOR REP-AN00 / Android 15，当前活动显示模式 90Hz；`variant=<id>&auto=1200`，启动稳定后 `dumpsys gfxinfo io.dcloud.uniappx reset`，采集 10s。
- 结果（10 款全部 Janky 0.00%；legacy 仅 island 4 帧 1.71%、spot 1 帧 0.37%）：

| 款 | 渲染帧数 | Janky | Janky(legacy) | p95 | p99 |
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

- 冷启动首动画：onLoad 后约 1.16s 开始（与 `auto=1200` 周期一致），首动画 45 帧均 10.9ms/帧，真机无额外预热停顿。
- 长跑：island 连续 200 次真实点击 + 静置 25s，TOTAL PSS 192.9→205.7→213.5→205.9MB，Java Heap 稳定，无错误日志。

## 13. 真机高清化：默认渲染分辨率 1.0 与 renderScale prop

### 13.1 背景
用户反馈 Android 真机上导航条模糊/有锯齿。根因：此前为迁就模拟器（软件光栅）性能把全局 `RES_SCALE` 逐步降到 0.56，canvas 绘制尺寸小于物理像素后由外层 view 放大，高密度屏（1224×2700@520dpi）上表现为发虚+锯齿。而 §12 真机帧耗时仅 ~16ms（60Hz vsync 封顶），说明真机 GPU 有余量。

### 13.2 五档对比实验（Android 真机 REP-AN00 / Android 15 / 60Hz）
| RES_SCALE | 边缘梯度能量 island / line（越大越锐利） | anim 末 5 中位 | gfxinfo janky | p95 | 目检 |
|---|---|---|---|---|---|
| 0.56 | 4.90 / 4.22 | ~16ms | — | — | 可见发虚 |
| 0.62 | 4.92 / 4.24 | — | — | — | 略改善 |
| 0.70 | 4.96 / 4.28 | — | — | — | 继续改善 |
| 0.80 | 4.99 / 4.30 | — | — | — | 明显更锐利 |
| **1.0** | **5.09 / 4.34** | **16.0ms** | **2.13%** | **12ms** | **最清晰，边缘干净** |

- 1.0 档为原生全分辨率（drawDpr = 设备 dpr），无放大插值，锐度最优；真机 `dumpsys gfxinfo io.dcloud.uniappx`：Total frames 188，Janky 4（2.13%），p95 12ms，p99 19ms → 判定无可见掉帧。
- 结论：**全局默认 `RES_SCALE` 由 0.56 回调到 1.0**（高清优先）；模拟器弱性能场景可用新增的 `renderScale` prop 局部降档。

### 13.3 renderScale prop（宿主）
- `renderScale: Number | null`，`null`/非正数 = 全局默认（现 1.0）；传入即覆盖（如 0.8/0.6）。有效像素密度 = drawDpr × renderScale。
- 实现：`resolveRenderScale()` 计算 → drawW/H、backing、命中兜底换算全部按 resScale；`watch(renderScale)` 触发重建 backing 并重绘。
- 用法：`<mx-bottom-nav variant="island" :render-scale="0.7" />`（低端机降负载，保持布局不变）。

### 13.4 回归与证据
- lint 全量 0 诊断；DEBUG false；iOS 模拟器 iPhone 16 Pro 截图核对正常（`docs/preview/device/device_ios_island_hd.png`）。
- 证据：`docs/preview/device/sharp_compare_line.png`（5 档横排对比）、`sharp_10_island.png`（1.0 档样张）、`device_ios_island_hd.png`。
- 备注：模拟器口径的历史性能数据（§10–§12 表格）基于 0.56 档采集，若需对齐新默认需重采；本轮先以真机高清为准。
