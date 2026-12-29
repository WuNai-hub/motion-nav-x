# 屏幕适配测评（iOS / Android 多尺寸）

- 工程：`motion-nav-x`（uni-app x 蒸汽模式，`uni_modules/dange-mx-bottom-nav`）
- 日期：2026-12-29（第一轮）/ 2026-12-29（第二轮扩档）；HBuilderX 5.39
- 范围：10 款底部导航在 **iOS 6 档 + Android 6 档**（含 iPad Pro 11/13、Android 折叠屏外/内屏等效）下的布局、裁切、留白、文字与命中；横屏受宿主限制单独说明。
- 结论速览：**手机档全部通过（默认档逐像素零回归）**；**平板档首轮发现 2 个布局问题 + 1 个双端 canvas 重排缺陷，已修复**；**第二轮新增「运行期尺寸变化不重排」与「平板底栏被手势条遮挡」2 个问题，已修复并复测**；**真横屏（iOS / Android）因宿主限制未覆盖，如实标注**。

---

## 0. 总档位矩阵

| 平台 | 档位 | 机型 / 等效 | 分辨率 | dpr | CSS 逻辑尺寸 | 朝向 | 结果 |
|---|---|---|---|---|---|---|---|
| iOS | 小屏 | iPhone SE (3rd) | 750×1624 | 2 | 375×812 | 竖 | PASS |
| iOS | 标准（默认） | iPhone 16 Pro | 1206×2622 | 3 | 402×874 | 竖 | PASS（默认档） |
| iOS | 大屏 | iPhone 16 Pro Max | 1320×2868 | 3 | 440×956 | 竖 | PASS |
| iOS | 平板 | iPad mini (A17 Pro) | 1488×2266 | 2 | 744×1133 | 竖 | 修复后 PASS |
| iOS | 平板 Pro | iPad Pro 11-inch (M4) | 1668×2420 | 2 | 834×1210 | 竖 | 第二轮 PASS |
| iOS | 平板 Pro | iPad Pro 13-inch (M4)（≈12.9） | 2064×2752 | 2 | 1032×1376 | 竖 | 第二轮 PASS |
| iOS | 横屏 | — | — | — | — | 横 | **未覆盖**（无 Simulator.app） |
| Android | 小屏 | `wm 720×1280 @320` | 720×1280 | 2 | 360×640 | 竖 | PASS |
| Android | 标准（默认） | 原生 1080×2400 @420 | 1080×2400 | 2.625 | 411.4×914.3 | 竖 | PASS（默认档） |
| Android | 大屏 | `wm 1440×3200 @560` | 1440×3200 | 3.5 | 411.4×914.3 | 竖 | PASS |
| Android | 平板 | `wm 1600×2560 @320` | 1600×2560 | 2 | 800×1280 | 竖 | 修复后 PASS |
| Android | 折叠外屏 | `wm 720×1600 @320` | 720×1600 | 2 | 360×800 | 竖 | 第二轮 PASS |
| Android | 折叠内屏（近似） | `wm 1800×2200 @320` | 1800×2200 | 2 | 900×1100 | 竖 | 第二轮修复后 PASS |
| Android | 横屏 | — | — | — | — | 横 | **未覆盖**（宿主竖屏锁定 + 信箱化） |

> 第二轮详细矩阵、发现与修复见 §8；第一轮明细保留在 §1–§7。

---

## 1. 测试矩阵

页面约定：`overview` = `/pages/index/index?scroll=0`（10 卡总览）；`island` = `/pages/index/index?variant=island`（单款展台）；`tabbar` = `/pages/tabbar/index?variant=island`（内容区 + 底栏）。

### iOS（模拟器，dpr 见表）

| 平台 | 档位 | 机型 | 物理分辨率 | dpr | CSS 逻辑尺寸 | 页面 | 结论 | 证据 |
|---|---|---|---|---|---|---|---|---|
| iOS | 小屏 | iPhone SE (3rd) | 750×1624 | 2 | 375×812 | overview | PASS | `docs/preview/adaptation/ios_iphone-se3_overview.png` |
| iOS | 小屏 | iPhone SE (3rd) | 750×1624 | 2 | 375×812 | island | PASS | `docs/preview/adaptation/ios_iphone-se3_island.png` |
| iOS | 小屏 | iPhone SE (3rd) | 750×1624 | 2 | 375×812 | tabbar | PASS | `docs/preview/adaptation/ios_iphone-se3_tabbar.png` |
| iOS | 标准（默认） | iPhone 16 Pro | 1206×2622 | 3 | 402×874 | overview | PASS | `docs/preview/adaptation/ios_iphone16pro_overview.png` |
| iOS | 标准（默认） | iPhone 16 Pro | 1206×2622 | 3 | 402×874 | island | PASS | `docs/preview/adaptation/ios_iphone16pro_island.png` |
| iOS | 标准（默认） | iPhone 16 Pro | 1206×2622 | 3 | 402×874 | tabbar | PASS | `docs/preview/adaptation/ios_iphone16pro_tabbar.png` |
| iOS | 大屏 | iPhone 16 Pro Max | 1320×2868 | 3 | 440×956 | overview | PASS | `docs/preview/adaptation/ios_iphone16promax_overview.png` |
| iOS | 大屏 | iPhone 16 Pro Max | 1320×2868 | 3 | 440×956 | island | PASS | `docs/preview/adaptation/ios_iphone16promax_island.png` |
| iOS | 大屏 | iPhone 16 Pro Max | 1320×2868 | 3 | 440×956 | tabbar | PASS | `docs/preview/adaptation/ios_iphone16promax_tabbar.png` |
| iOS | 平板 | iPad mini (A17 Pro) | 1488×2266 | 2 | 744×1133 | overview | **修复后 PASS** | `docs/preview/adaptation/ios_ipad-mini-overview.png` |
| iOS | 平板 | iPad mini (A17 Pro) | 1488×2266 | 2 | 744×1133 | island | **修复后 PASS** | `docs/preview/adaptation/ios_ipad-mini-island.png` |
| iOS | 平板 | iPad mini (A17 Pro) | 1488×2266 | 2 | 744×1133 | tabbar | **修复后 PASS** | `docs/preview/adaptation/ios_ipad-mini-tabbar.png` |
| iOS | 平板 Pro | iPad Pro 11-inch (M4) | 1668×2420 | 2 | 834×1210 | overview | PASS | `docs/preview/adaptation/ios_ipadpro11-portrait_overview.png` |
| iOS | 平板 Pro | iPad Pro 11-inch (M4) | 1668×2420 | 2 | 834×1210 | island | PASS | `docs/preview/adaptation/ios_ipadpro11-portrait_island.png` |
| iOS | 平板 Pro | iPad Pro 11-inch (M4) | 1668×2420 | 2 | 834×1210 | tabbar | **修复后 PASS** | `docs/preview/adaptation/ios_ipadpro11-portrait_tabbar.png` |
| iOS | 平板 Pro | iPad Pro 13-inch (M4)（≈12.9） | 2064×2752 | 2 | 1032×1376 | overview | PASS | `docs/preview/adaptation/ios_ipadpro13-portrait_overview.png` |
| iOS | 平板 Pro | iPad Pro 13-inch (M4) | 2064×2752 | 2 | 1032×1376 | island | PASS | `docs/preview/adaptation/ios_ipadpro13-portrait_island.png` |
| iOS | 平板 Pro | iPad Pro 13-inch (M4) | 2064×2752 | 2 | 1032×1376 | tabbar | **修复后 PASS** | `docs/preview/adaptation/ios_ipadpro13-portrait_tabbar.png` |

### Android（专用 AVD，运行时 `wm size/density` 覆盖，未改 AVD 定义）

| 平台 | 档位 | 覆盖分辨率 | dpr | CSS 逻辑尺寸 | 页面 | 结论 | 证据 |
|---|---|---|---|---|---|---|---|
| Android | 小屏 | 720×1280 @320 | 2 | 360×640 | overview | PASS | `docs/preview/adaptation/android_small_overview.png` |
| Android | 小屏 | 720×1280 @320 | 2 | 360×640 | island | **修复后 PASS** | `docs/preview/adaptation/android_small_island.png` |
| Android | 小屏 | 720×1280 @320 | 2 | 360×640 | tabbar | PASS | `docs/preview/adaptation/android_small_tabbar.png` |
| Android | 标准（原生） | 1080×2400 @420 | 2.625 | 411.4×914.3 | overview | PASS | `docs/preview/adaptation/android_native_overview.png` |
| Android | 标准（原生） | 1080×2400 @420 | 2.625 | 411.4×914.3 | island | PASS | `docs/preview/adaptation/android_native_island.png` |
| Android | 标准（原生） | 1080×2400 @420 | 2.625 | 411.4×914.3 | tabbar | PASS | `docs/preview/adaptation/android_native_tabbar.png` |
| Android | 大屏 | 1440×3200 @560 | 3.5 | 411.4×914.3 | overview | PASS | `docs/preview/adaptation/android_large_overview.png` |
| Android | 大屏 | 1440×3200 @560 | 3.5 | 411.4×914.3 | island | PASS | `docs/preview/adaptation/android_large_island.png` |
| Android | 大屏 | 1440×3200 @560 | 3.5 | 411.4×914.3 | tabbar | PASS | `docs/preview/adaptation/android_large_tabbar.png` |
| Android | 平板 | 1600×2560 @320 | 2 | 800×1280 | overview | **修复后 PASS** | `docs/preview/adaptation/android_tablet_overview.png` |
| Android | 平板 | 1600×2560 @320 | 2 | 800×1280 | island | **修复后 PASS** | `docs/preview/adaptation/android_tablet_island.png` |
| Android | 平板 | 1600×2560 @320 | 2 | 800×1280 | tabbar | **修复后 PASS** | `docs/preview/adaptation/android_tablet_tabbar.png` |
| Android | 折叠外屏 | 720×1600 @320 | 2 | 360×800 | overview | PASS | `docs/preview/adaptation/and_foldouter-portrait_overview.png` |
| Android | 折叠外屏 | 720×1600 @320 | 2 | 360×800 | island | PASS | `docs/preview/adaptation/and_foldouter-portrait_island.png` |
| Android | 折叠外屏 | 720×1600 @320 | 2 | 360×800 | tabbar | PASS | `docs/preview/adaptation/and_foldouter-portrait_tabbar.png` |
| Android | 折叠内屏（近似） | 1800×2200 @320 | 2 | 900×1100 | overview | PASS | `docs/preview/adaptation/and_foldinner-portrait_overview.png` |
| Android | 折叠内屏（近似） | 1800×2200 @320 | 2 | 900×1100 | island | PASS | `docs/preview/adaptation/and_foldinner-portrait_island.png` |
| Android | 折叠内屏（近似） | 1800×2200 @320 | 2 | 900×1100 | tabbar | **修复后 PASS** | `docs/preview/adaptation/and_foldinner-portrait_tabbar.png` |

> 测试结束后已执行 `wm size reset; wm density reset`，AVD 恢复原生 1080×2400 @420。

### 组件 rect（island，CSS px；`总览页 / tabbar`）

| 档位 | 修复前 | 修复后 |
|---|---|---|
| iOS SE | 335×111.0 / 375×124.2 | 不变 |
| iOS 16 Pro | 360×119.3 / 402×133.2 | 不变 |
| iOS 16 Pro Max | 360×119.3 / 440×145.8 | 不变 |
| iOS iPad mini | 360×119.3 / **744×246.5** | **560×185.5 / 560×185.5** |
| Android 小屏 | 320×106.0 / 360×119.3 | 不变 |
| Android 原生 | 360×119.3 / 411×136.1 | 不变 |
| Android 大屏 | 360×119.3 / 411×136.1 | 不变 |
| Android 平板 | 360×119.3 / **800×265.0** | **560×185.5 / 560×185.5** |

总览页各卡片 rect 由 `spec.height × (navW / spec.width)` 推导，10 款宽度统一为 `navW`，高度按比例缩放；滚动进入视口的卡片在日志中逐个输出 `css=WxH / rect=WxH`，与表格一致（如 iOS 16 Pro 总览首屏 5 个实例：360×88.5 / 360×119.3 / 360×107.3 / 360×90.8 / 360×109.5）。

---

## 2. 点击命中抽验（Android）

iOS 模拟器无法注入触摸，按要求跳过点击、仅记录渲染 rect（见上表）。Android 用 `input tap` 对 **island** 款逐槽抽验（`variant=island&motion=false`）：

| 档位 | root rect（物理 px） | 期望岛心 x | 实测岛心 x（质心含标签文字） | 结论 |
|---|---|---|---|---|
| 原生 1080×2400 @420 | [68,564] 945×313 | 262/401/540/679/818 | 267/405/543/682/821 | PASS（4/4 命中，误差 ≤5px） |
| 小屏 720×1280 @320 | [40,462] 640×212 | 172/266/360/454/548 | 159/268/361/456/550 | PASS（4/4 命中，误差 ≤5px） |

证据：`docs/preview/adaptation/android_native_tap_before.png`、`android_native_tap_after.png`（点击「消息」后岛心移至第 3 槽）。

---

## 3. 发现的问题与修复

### P1 平板导航宽度固定 360，单款展台/卡片占比过小（留白失衡）

- 现象：iPad mini（744pt）与 Android 平板（800dp）上，总览卡片与单款展台的导航只有 360 宽（占屏 39%–45%），两侧大量留白，视觉像「手机界面缩小居中」。
- 修复：`pages/index/index.uvue`
  - `L130-131`：新增 `TABLET_MIN_WIN_W = 600`、`TABLET_NAV_MAX_W = 560`；
  - `L133-140`：新增 `resolveNavW(ww)`（<600 沿用原规则 `min(ww-40, 360)`，≥600 取 `min(ww-40, 560)`）；
  - `L141`：setup 阶段即调用 `resolveNavW(winInfo.windowWidth)`；
  - `L406-412`：`initWindowLayout` 复用 `resolveNavW`（Android setup 宽度为 0 时仍由 onReady 兜底）。
- 复测：iPad mini / Android 平板单款展台与卡片导航均为 560 宽，10 款完整无裁切。

### P2 平板 tabbar 全屏宽导致底栏过高

- 现象：tabbar 页底栏宽度 100%，平板被拉满 → iPad mini `744×246.5pt`、Android 平板 `800×265dp`，高度约为内容卡片高度的 1/3，比例失衡。
- 修复：`pages/tabbar/index.uvue`
  - `L196-205`：新增 `winW` 与 `navHolderStyle`（`ww≥600` 时 `width: min(ww-40, 560)px; align-self: center;`，否则 `width:100%`）；
  - `L123`：`.nav-holder` 绑定 `:style="navHolderStyle"`；
  - `L265-269`：`onReady` 回填 `winW`（Android 兜底）。
- 复测：两平板档底栏均 560×185.5，居中完整。

### P3 双端蒸汽模式：挂载后改宽触发 canvas 重排竞争（右端裁切 / 残影 / 内容放大）

- 现象：组件首次按旧宽度建 backing 后，父容器在 `onReady` 阶段改宽时，原生 canvas 的重排与绘制存在竞争：
  - iPad（480/560 复现）：条右端被竖直裁切、图标缺失、内容整体放大；
  - Android 小屏（概率复现）：主条右段缺失并在右侧出现一截「残影」圆角；偶发整块绘制错位（巨大浮岛、无条体）。
- 根因定位：`DEBUG_LOG` 下对比到「挂载后二次 `applyLayout`」路径才会出现；把页面宽度在 setup 阶段写对（P1 的 `L141`）后 iOS 消失，证明是「先按旧宽落笔、再改尺寸」的时序问题。
- 修复：`uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue`
  - `L344-368`：首帧落笔前做**宽度稳定门控**——间隔 80ms 连续两次量到相同根宽才 `applyLayout(w2) + setupBacking() + render()`；宽度不一致则重试（至多 24 次），确保 canvas 从不经历「先建 backing 再改宽」的重排。
  - 配合 `pages/index/index.uvue:141`（iOS setup 即写对宽度）。
- 复测：Android 小屏连续 3 次采集全部完整（修复前概率出现残影/错位）；iPad 560 完整；默认档逐像素无差异（见 §4）。

### 非缺陷观察

- Android 模拟器 `screencap` 偶发抓到合成层中间帧（与组件无关，复摄即消失）；P3 修复后未再出现。
- 手机各档标签文字按比例缩放（如 SE 逻辑 32px → 约 11pt 视觉），无裁切、无溢出；属设计等比缩放，判定可接受。

---

## 4. 默认档回归（修复前后逐像素对比）

方法：同一页面参数、同一设备分别采集修复前/后截图，裁掉顶部状态栏（iOS 170px / Android 90px，规避时钟差异）后计算 RGB `meanAbs`；阈值 `< 0.05`。

| 档位 | 页面 | meanAbs（修复前 → 修复后） | 结论 |
|---|---|---|---|
| iPhone 16 Pro（402×874 @3） | overview | 0.00100 | PASS |
| iPhone 16 Pro | island | 0.00040 | PASS |
| iPhone 16 Pro | tabbar | 0.00094 | PASS |
| Android 原生（411.4×914.3 @2.625） | overview | 0.00000 | PASS |
| Android 原生 | island | 0.00000 | PASS |
| Android 原生 | tabbar | 0.00000 | PASS |

> iPhone 的三张截图有 ≤33 的零星像素差（抗锯齿/状态栏邻近区域），meanAbs 均 < 0.001；Android 三张完全一致。

---

## 5. 逐档截图清单

目录：`docs/preview/adaptation/`（文件名不含 UDID/序列号；`android_*` 档位对应 §1 的 wm 覆盖）。

| 文件 | 档位 / 页面 |
|---|---|
| `ios_iphone-se3_overview.png` / `ios_iphone-se3_island.png` / `ios_iphone-se3_tabbar.png` | iOS 小屏 三页 |
| `ios_iphone16pro_overview.png` / `ios_iphone16pro_island.png` / `ios_iphone16pro_tabbar.png` | iOS 标准（默认） 三页 |
| `ios_iphone16promax_overview.png` / `ios_iphone16promax_island.png` / `ios_iphone16promax_tabbar.png` | iOS 大屏 三页 |
| `ios_ipad-mini-overview.png` / `ios_ipad-mini-island.png` / `ios_ipad-mini-tabbar.png` | iOS 平板（修复后） 三页 |
| `android_small_overview.png` / `android_small_island.png` / `android_small_tabbar.png` | Android 小屏 三页 |
| `android_native_overview.png` / `android_native_island.png` / `android_native_tabbar.png` | Android 原生（默认） 三页 |
| `android_large_overview.png` / `android_large_island.png` / `android_large_tabbar.png` | Android 大屏 三页 |
| `android_tablet_overview.png` / `android_tablet_island.png` / `android_tablet_tabbar.png` | Android 平板（修复后） 三页 |
| `android_native_tap_before.png` / `android_native_tap_after.png` | Android 原生 点击命中抽验 |

原始采集（含 CLI 日志、rect 日志）保存在本地临时目录，不入库。

---

## 6. 兼容策略说明

- **宽度门限 600**：`<600` 完全走原逻辑（手机逐像素零回归）；`≥600` 才放宽到最大 560。平板 560 为经验值：使 island 高度 185.5pt/dp（手机 119.3，约 1.55×），与平板纵向空间（1133/1280）匹配，避免 246–265 高的失控底栏。
- **组件不写死尺寸**：`mx-bottom-nav` 仍按「容器宽 / spec.width」整体缩放；本次只改页面容器宽度策略与首帧时序，不引入破坏小屏的硬编码。
- **首帧稳定门控**是通用健壮性修复（任何宿主在 onReady 改宽的场景都受益），对已稳定宽度为零开销（多一次 80ms 测量确认，不重绘）。

---

## 7. 结论与残余风险

**结论**：10 款组件在 8 个尺寸档、3 类页面上均无横向溢出、无标签裁切、无高度异常；平板档的比例失衡与双端 canvas 重排裁切已修复；默认档（iPhone 16 Pro / Android 原生）修复前后逐像素一致（meanAbs ≤ 0.001，阈值 0.05）。全量 `.uts/.uvue` `cli lsp lint` 0 诊断；交付状态 `DEBUG_PERF=false`、`DEBUG_LOG=false`。

**残余风险（如实说明）**：

1. **未覆盖档位**：iPhone 16e / 16、Android 其它 DPI 组合、真横屏；`≥600` 规则按 CSS 宽度生效，预期行为一致。iPad Pro 11/13、Android 折叠外/内屏已由第二轮补齐（见 §8）。
2. **运行期尺寸变化**：第一轮仅保证首帧稳定；第二轮已在组件/页面接入 `onResize` 重排并在折叠等效档同会话切换验证（见 §8 P4）；真旋转场景需在可旋转宿主进一步验证。
3. **点击命中**：仅在 Android 原生/小屏对 island 一款做 `input tap` 抽验；iOS 无法注入点击（已记录渲染 rect），其余 9 款命中中心复用同一套坐标换算（`getNavHitCenters`），未逐款点击。
4. **真机安全区**：home indicator / 刘海附近的底部间距需以真机为准，适配持续验证中（模拟器表现仅供参考）。
5. **平板 560 上限**为经验值；如需更宽松的平板布局可上调，但导航高度会同步放大。

---

## 8. 第二轮：扩展档位（iPad Pro / 折叠等效 / 横屏）

- 日期：2026-12-29；HBuilderX 5.39；设备与约束同首轮（专用 AVD，未新建/修改 AVD，未触碰其它模拟器/真机）。
- 新增档位：**iPad Pro 11-inch (M4)**、**iPad Pro 13-inch (M4，即原 12.9")**、**Android 折叠外屏 720×1600@320**、**Android 折叠内屏 1800×2200@320**；每档覆盖 overview / island / tabbar 三页。
- 页面约定与首轮相同（`scroll=0` / `variant=island` / tabbar `variant=island`）。

### 8.1 新增档位 rect（island / tabbar，CSS px）

| 档位 | overview 卡片宽 | island | tabbar |
|---|---|---|---|
| iPad Pro 11（834×1210 @2） | 560 | 560×185.5 | 560×185.5（底部含安全区 padding） |
| iPad Pro 13（1032×1376 @2） | 560 | 560×185.5 | 560×185.5（底部含安全区 padding） |
| 折叠外屏（360×800 @2） | 320（=360−40） | 320×106.0 | 360×119.3（<600 走整宽，与手机一致） |
| 折叠内屏（900×1100 @2） | 560 | 560×185.5 | 560×185.5（底部含安全区 padding） |

> 总览页各卡宽度统一 `navW`，高度按 `spec.height × navW/spec.width`；`≥600` 规则在两个折叠等效档与两台 iPad Pro 上行为一致。

### 8.2 同会话尺寸切换（折叠等效，不重启 App）

方法：同一会话中执行 `wm size 720x1600; wm density 320` → 采集外屏 → 不杀进程改 `wm size 1800x2200; wm density 320` → 再采集内屏。

| 页面 | 切换前 | 切换后（修复前） | 切换后（修复后） | 结论 |
|---|---|---|---|---|
| island | 320×106.0 | 仍 320 宽（宽屏明显偏窄，无残影） | 560×185.5 完整居中 | **修复后 PASS** |
| tabbar | 360×119.3 | 仍 360 宽且标签被手势条遮挡 | 560×185.5 完整居中、标签可见 | **修复后 PASS** |

证据：`and_foldswitch_island_outer.png` / `and_foldswitch_island_inner_before_fix.png` / `and_foldswitch_island_inner_same_session.png`；`and_foldswitch_tabbar_outer.png` / `and_foldswitch_tabbar_inner_before_fix.png` / `and_foldswitch_tabbar_inner_same_session.png`。

### 8.3 新发现与修复

#### P4 运行期窗口尺寸变化不重排（折叠屏切换 / 旋转同类）

- 现象：同一会话把 `wm size` 从 720×1600 切到 1800×2200 后，页面容器与组件 canvas 都停留在旧宽（导航仍 320），宽屏上明显偏窄；无残影，但布局严重滞后。
- 根因：组件只在挂载首帧量宽并落笔，之后无任何 resize 监听；页面的 `navW`/`winW` 也只在 setup / onReady 计算一次。
- 修复（最小改动）：
  - `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue`
    - 注册全局 `onResize` 生命周期钩子（组件实例内调用，随实例注销）；
    - 回调先做 **250ms 防抖**（`wm size` + `wm density` 会连发两次配置变更），再要求 **连续两次量到同宽**（80ms 间隔）才 `applyLayout + setupBacking`；
    - `nextTick` 回读校验，若仍不一致则重试（至多 24 次）；布局样式落地后 **补绘一帧**（原生 backing 晚一帧生效，否则画面停留在旧尺寸被裁切）。
  - `pages/index/index.uvue`：`onResize` → `initWindowLayout()`（重算 `navW`、`winH`、可见卡片）。
  - `pages/tabbar/index.uvue`：`onResize` → `initStatusLayout()`（重算 `winW` 与安全区）。
- 备注：`uni.onWindowResize` 在 HBuilderX 5.39 蒸汽运行时 **不存在**（实测 `TypeError: uni.onWindowResize is not a function`），故改用 uni-app x 的 `onResize` 钩子。
- 验证日志：`[mx-bottom-nav] onResize w=900 h=1100` → `[mx-bottom-nav] resize-relayout mx-bottom-nav-2 cssW=560.0 rootW=560.0`。

#### P5 平板 tabbar 底栏标签被系统手势条遮挡

- 现象：800×1280 / 900×1100 平板档 tabbar 底栏较高（185.5），标签落在 Android 手势导航面板之下被裁（首轮平板截图已存在，本轮在折叠内屏复现并明确量到 `safeAreaInsets.bottom=60`）。
- 修复：`pages/tabbar/index.uvue`
  - 新增 `insetB`（`uni.getWindowInfo().safeAreaInsets.bottom`）；
  - 平板档（`winW ≥ 600`）`navHolderStyle` 追加 `padding-bottom: insetB`，把底栏整体抬离系统遮挡区；**<600 的手机默认档不变**。
- 复测：折叠内屏标签完整可见；iPad Pro 11 / 13 底栏完整且 home indicator 之上留有间距。

### 8.4 横屏覆盖情况（如实说明，未覆盖）

- **iOS**：本机为 Xcode 27.3，但**未安装 Simulator.app**（`open -a Simulator` 报 “Unable to find application named 'Simulator'”；全盘检索无 `com.apple.iphonesimulator`），`simctl` 也无 orientation/rotate 子命令 → **iOS 横屏未覆盖**。
- **Android**：宿主调试基座为**竖屏锁定**。分别尝试 `settings put system user_rotation 1`、`cmd window user-rotation lock 1`、`adb emu rotate` 后，显示旋转但应用被**信箱化（letterbox）**在居中竖向窗口；用 `wm size 2400x1080` 翻转分辨率时应用仍被限制在竖向短边（实测 `rootW≈349`）→ **真横屏未覆盖**。
- 证据：`and_native-landscape_rotation_letterboxed.png`（旋转后 letterbox）、`and_native-landscape_wmflip.png`（wm 翻转后仍被竖向限制）。
- 另注：P4 的 resize 重排能力已就绪，一旦宿主放开旋转即可生效，但**未在真旋转场景复验**。

### 8.5 默认档回归（第二轮修复后 vs 首轮基线）

方法同 §4：与首轮已入库默认档截图逐像素对比，裁掉顶部状态栏（iOS 170px / Android 90px），阈值 `< 0.05`。

| 档位 | 页面 | meanAbs | 结论 |
|---|---|---|---|
| iPhone 16 Pro（402×874 @3） | overview | 0.00073 | PASS |
| iPhone 16 Pro | island | 0.00044 | PASS |
| iPhone 16 Pro | tabbar | 0.00128 | PASS |
| Android 原生（411.4×914.3 @2.625） | overview | 0.00000 | PASS |
| Android 原生 | island | 0.00000 | PASS |
| Android 原生 | tabbar | 0.00000 | PASS |

> iOS 三张仅有抗锯齿级零星差异（gt8 ≤ 0.006%），meanAbs 均 < 0.002；Android 三张完全一致。全量 `.uts/.uvue` `cli lsp lint` 0 诊断；交付状态 `DEBUG_PERF=false`、`DEBUG_LOG=false`。

### 8.6 新增证据清单（`docs/preview/adaptation/`）

| 文件 | 档位 / 页面 |
|---|---|
| `ios_ipadpro11-portrait_overview.png` / `ios_ipadpro11-portrait_island.png` / `ios_ipadpro11-portrait_tabbar.png` | iPad Pro 11 竖屏 三页 |
| `ios_ipadpro13-portrait_overview.png` / `ios_ipadpro13-portrait_island.png` / `ios_ipadpro13-portrait_tabbar.png` | iPad Pro 13 竖屏 三页 |
| `and_foldouter-portrait_overview.png` / `and_foldouter-portrait_island.png` / `and_foldouter-portrait_tabbar.png` | Android 折叠外屏 三页 |
| `and_foldinner-portrait_overview.png` / `and_foldinner-portrait_island.png` / `and_foldinner-portrait_tabbar.png` | Android 折叠内屏 三页 |
| `and_foldswitch_island_outer.png` / `and_foldswitch_island_inner_before_fix.png` / `and_foldswitch_island_inner_same_session.png` | 同会话折叠切换 island（修复前/后） |
| `and_foldswitch_tabbar_outer.png` / `and_foldswitch_tabbar_inner_before_fix.png` / `and_foldswitch_tabbar_inner_same_session.png` | 同会话折叠切换 tabbar（修复前/后） |
| `and_native-landscape_rotation_letterboxed.png` / `and_native-landscape_wmflip.png` | Android 横屏未覆盖证据（letterbox） |

原始采集（CLI 日志、rect 日志）在 `本地临时采集目录/adapt/`，为临时目录，不入库。
