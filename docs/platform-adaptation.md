# 跨平台适配进度（motion-nav-x）

> 最近更新：2027-01-02（v1.3.0 改动验证见 §v1.3.0）。目标平台：Android/iOS App（uni-app x）、Web（Chrome/Safari）、微信小程序、支付宝小程序、鸿蒙；多语言与经典 uni-app 单列。

## 状态总览

| 平台 | 编译 | 运行验证 | 状态 |
|---|---|---|---|
| Android App（蒸汽模式） | ✅ | 真机 10 款静止态 / 动画 / 点击 / 录屏逐帧 / gfxinfo / 自定义扩展全通过 | **已支持** |
| iOS App（蒸汽模式） | ✅ | 模拟器 10 款通过；真机本轮暂缓 | 已支持（真机待补） |
| **Web（uni-app x Web · VDOM）** | ✅ HBuilderX 5.39 编译通过 | **Chromium（Edge / agent-browser）**：10 款静止态 + 10 款真实鼠标点击（发现/我的）+ 10 款 **showcase 场景页真实使用**（底栏覆盖真实内容面板，点槽位切换「当前：发现/我的」）+ 动画、theme/preset/items 组合、`heightScale`/`paddingX`、viewport 390↔900 重排、tabbar 5 槽、showcase 列表→场景 navigateTo 全通过，0 console error；**Safari**：island 渲染与真实点击通过 | **已支持**（`package.json` web.safari/chrome 已标 `√`） |
| **微信小程序（mp-weixin）** | ✅ 编译通过 | **运行验证通过（微信开发者工具 2.02 / 基础库 3.18.1，390×844）**：10 款静止态 + 10 款单页真实坐标点击（发现/我的）全部通过；**10 款 showcase 场景页真实使用**（真实标题/内容面板 + 底部导航，点槽位内容面板切换、状态行「当前：发现 / 我的」、底栏选中态同步）全部通过；场景页 CTA→详情页（底栏隐藏）→返回恢复已验；tabbar 页渲染通过；`locale=en` 通过；console 0 error | **已支持**（`package.json` mp.weixin 已标 `√`） |
| **支付宝小程序（mp-alipay）** | ✅ 编译通过（5 页 + 组件） | **运行验证通过（Mini Program Studio 3.11.0 / 基础库 2.10.36，iPhone 13 390×753）**：总览页 10 款静止态上滑逐款通过；真实点击：expand 总览 hero（发现）、tabbar 页 island 5 槽全部、场景页 expand（发现/消息）、island（收藏）、lens（消息，玻璃放大镜）、drawer（发现）、split（发现）、ink（收藏）、orbit tabbar（收藏）；场景页 CTA→详情页（底栏隐藏）→返回恢复；locale（en/ja）、preset=brand、theme JSON、页面参数（variant/active）通过；console 0 error | **已支持**（`package.json` mp.alipay 已标 `√`） |
| **鸿蒙（app-harmony）** | ✅ 编译通过（HBuilderX 5.39 + DevEco Studio 26.0.1.470，HarmonyOS 26.0.1 SDK / API 26；生成 hap） | **运行验证通过（DevEco 2in1 模拟器 Huawei_2in1，HarmonyOS 6.0.0 / API 20，窗口 388×800vp）**：总览页 10 款静止态逐款通过；showcase 场景页 10 款进入即渲染 + 真实点击槽位切换（expand/island/line/lens/flip/orbit/drawer/spot/split/ink，orbit 环上图标点击重排）；场景页 CTA→详情页→返回通过；tabbar 页 island 5 槽逐一点击（发现/消息/收藏/我的/首页）；`preset=brand`、`theme` JSON、`locale=en` 通过 | **已支持**（`package.json` harmony 标 `√`） |
| 经典 uni-app（Vue2/3） | 不适用（`.uvue`/UTS 为 uni-app x 专属） | — | 需单独 JS 移植版，待确认范围 |
| 多语言 | — | 新增 `locale` prop + `getLocaleNavItems()`，内置 `zh-Hans / zh-Hant / en / ja / ko` 默认标签；Web（4 语言切换 + 点击 + 自定义 items 优先）与 Android 真机（en/默认）验证通过 | **已支持** |

## Web 适配记录（2026-12-31）

- 工程 `manifest.json` 保持 `vapor:true`，Web 由 HBuilderX 以 uni-app x VDOM 模式编译（`cli launch web --browser Chrome`，本机无 Chrome 时仅起 dev server，访问 `http://localhost:5173/#/pages/index/index?variant=<id>`）。
- 验证工具：`agent-browser`（Chromium CDP）做真实鼠标点击与 viewport 重排；Safari 由系统打开同 URL + CGEvent 真实点击核对。
- Web 端现有代码零改动即可运行；后续若加小程序适配层，需确保 Web 分支仍走同步 `getBoundingClientRect` + 全局 rAF（勿破坏已通过路径）。
- 备注：`hash` 路由切换仅改 hash 不会重载页面，测试时用 `?v=<nonce>#/pages/index/index?...` 强制整页重载。

## 微信小程序适配记录（2026-12-31）

- 首次运行暴露的问题与处理：
  1. 页面 `onLoad` 的 `options.getString` 在小程序端不存在 → 新增 `common/page-query.uts` 的 `pageQueryString()`（App/Web 走 `getString`，小程序走普通对象索引），4 个示例页已接入。
  2. `uni.getElementById` 在小程序端返回的 UniElement 无 `getContext()`、无 `offsetWidth`/同步 `getBoundingClientRect` → 组件增加 `#ifdef MP-WEIXIN || MP-ALIPAY` 分支：`uni.createCanvasContextAsync({ id, component })` 取 2D 上下文，`rootEl.getBoundingClientRectAsync()` 异步缓存 root 矩形（命中映射用缓存），`ctx.canvas` 设置 backing 尺寸。
  3. 小程序端无全局 `requestAnimationFrame` → 通过 `CanvasContext` 包装对象的 `requestAnimationFrame/cancelAnimationFrame` 驱动（兜底 setTimeout）。
  4. 每帧基础变换在 MP 使用 `ctx.setTransform(dpr,0,0,dpr,0,0)`（App/Web 保持 `resetTransform + scale`）。
- 真机/模拟器结果：微信开发者工具模拟器 390×844 / dpr 3，10 款静止态、真实点击槽位 1/4、场景页底栏、tabbar 页、`locale=en` 全通过，日志无 error；测试用临时项目 `project.config.json` 使用已有测试号 AppID，未写入仓库。
- 备注：本机微信开发者工具 CLI 首次使用需要授权 MCP 客户端（已允许 `claude`）；`cli open` 不接受 `touristappid`，需提供有效 AppID 或经 `get_user_appids` 选择测试号。

## 实际场景验证口径（2026-12-31）

- 不再把「单款展台放到普通 view 上」作为验收口径：新增 **showcase 场景页**（真实标题/内容面板/CTA/详情页 + 底部固定导航，`/pages/showcase/scene?variant=<id>`）逐款实测。
- Web：10 款场景页真实点击（发现 / 我的）→ 内容状态行切换正确，0 console error。
- 微信小程序：10 款场景页真实点击 → 内容面板、状态行与底栏选中态同步正确；CTA 进入 detail 后底栏不可见，返回后场景页与底栏恢复。
- 后续平台（支付宝小程序 / 鸿蒙）的验收同样以 tabbar 演示页与 showcase 场景页为准，不以单款 view 展台替代。

## 支付宝小程序适配记录（2026-12-31）

- 工具：支付宝小程序开发者工具（Mini Program Studio 3.11.0，本机 `/Applications/小程序开发者工具.app`），无 CLI 自动化接口，通过模拟器真实鼠标点击 + 调试器 Console 验证；模拟器 iPhone 13（窗口 390×753 / 776，基础库 2.10.36）。
- 首次运行暴露的问题与处理：
  1. `Cannot read properties of undefined (reading 'clientX')`（运行时 `normalizeAlipayTapEventPosition`）：支付宝 `<canvas>` 的 `tap` 事件 `detail` 为 `undefined`，运行时会话归一化报错 → 组件在 `#ifdef MP-ALIPAY` 下于 canvas 上层放一个透明 `.mx-bottom-nav__tapper` view 接管 `@click`（普通 view 的 tap 事件带 `detail.clientX/Y`）。
  2. `navigateTo` 进入的页面（tabbar 页 / 场景页）底栏首帧空白、点击后才出现：支付宝在页面转场动画期间对 canvas 的绘制会被丢弃 → 初始化完成后按 250 / 700 / 1200ms 三档延时补绘兜底（`setupBacking() + render()`），转场结束后自动出图；首页等入口页无影响。
  3. 平台分支沿用微信已验证的 `uni.createCanvasContextAsync` + `getBoundingClientRectAsync` + `CanvasContext` 帧驱动（rAF 异常回退 setTimeout、时间戳兜底），无需新增差异。
- 验证记录（真实点击）：
  - 总览页：上滑逐款核对 10 款静止态（expand / island / line / lens / flip / orbit / drawer / spot / split / ink）全部正确；hero expand 点击「发现」选中态与「当前选中：发现」同步。
  - tabbar 演示页：转场进入自动出图；island 5 槽（首页 / 发现 / 消息 / 收藏 / 我的）点击后内容面板、顶栏标题、状态行「上次切换」同步；`?variant=orbit&active=message` 参数生效、orbit 动态槽位点击「收藏」选中并重排。
  - showcase 场景页（list → 场景，走 `navigateTo`）：expand / island / lens / drawer / split / ink 进入即渲染；各款真实点击切换面板与底栏选中态；场景页 CTA → 详情页（整页覆盖、底栏不可见）→ 返回场景页，底栏与选中态保持。
  - 多语言 / 主题：`?variant=island&locale=en`（Home）、`?variant=expand&locale=ja`（ホーム）通过；`?variant=island&preset=brand`（品牌蓝选中态）、`?variant=expand&theme={"activeColor":"#e0574b"}`（选中胶囊变红）通过；页面参数读取走 `pageQueryString()`（`options` 为普通对象）。
  - 调试器 Console 全程 0 error（仅业务日志）；临时编译目录在 `/tmp`，测试未写入仓库。

## 鸿蒙 HarmonyOS 适配记录（2027-01-01）

- 环境：HBuilderX 5.39 + DevEco Studio 26.0.1.470（HarmonyOS 26.0.1 SDK / API 26），`/Applications/DevEco-Studio.app` 为默认路径即可被 HBuilderX 识别；模拟器在 DevEco Device Manager 创建（Huawei_2in1，HarmonyOS 6.0.0 / API 20，系统镜像 pc_all_arm），`hdc list targets` 可见 `127.0.0.1:5555`，`cli launch app-harmony --project <工程> --deviceId 127.0.0.1:5555` 编译、安装、启动通过（未签名 hap，模拟器可运行）。
- 首次运行暴露的问题与处理：
  1. **图标全部不显示、椭圆装饰画到画布左上角**：鸿蒙画布在 `stroke()/fill()` 时才应用当前变换（路径不按构建时的 CTM 烘焙），而图标绘制是「save → translate/scale → 建路径 → restore → stroke/fill」，restore 后路径被按单位矩阵画到原点。修复：`nav-icons.uts` 改为在同一缩放下完成描边/填充（`lineWidth = strokeWidth / s` 抵消缩放，视觉宽度与原先一致），discover 圆环与人形肩部改用三次贝塞尔近似椭圆（不再依赖非等比缩放）；`nav-island.uts` 的 `fillEllipse` 的 `fill` 移入变换内。
  2. **点击命中整体下偏**：鸿蒙自由窗口（2in1/PC 窗口模式）下有系统标题栏（Decor，默认 37vp），`event.clientY` 从窗口外沿（含标题栏）起算，而元素 `getBoundingClientRect()` 以页面内容区为原点，命中坐标整体下偏一个标题栏高度。修复：`onCanvasClick` 在 `#ifdef APP-HARMONY` 下当 `statusBarHeight/windowTop/windowBottom` 均为 0（窗口模式）且 `screenHeight - windowHeight` 落在 1–112vp 时从 `clientY` 中扣除该值；全屏手机端不触发补偿。
- 验证记录（真实点击，`hdc shell uitest uiInput click/swipe` + `snapshot_display` 全分辨率截图）：
  - 总览页：上滑逐款核对 10 款静止态（expand / island / line / lens / flip / orbit / drawer / spot / split / ink）渲染正确。
  - showcase 场景页（列表 → 场景，`navigateTo`）：10 款进入即渲染；逐款点击槽位「消息」正确切换（expand/island/line/lens/flip/drawer/spot/split/ink），orbit 点击环上「我的」选中并重排；场景页 CTA → 详情页（覆盖、无底栏）→ 返回场景页恢复。
  - tabbar 演示页：island 5 槽依次点击（发现 #2 → 消息 #3 → 收藏 #4 → 我的 #5 → 首页 #1），顶栏标题与内容面板同步。
  - 主题/多语言：tabbar 页 `preset=brand`（品牌色选中态）、`theme={"activeColor":"#e0574b"}`（选中胶囊变红）通过；临时把 tabbar 页改为 `locale="en"` 验证英文默认标签（Home）渲染通过（仅临时副本，未提交）。
  - 备注：`cli launch app-harmony --pageQuery` 在入口页为 `pages/index/index` 时不会带参数（编译器 `entryPageQuery` 仅在目标页非默认入口时生成），调试带参页面可用 `pages.json` 的 `condition` 或非入口页路径；验证后临时 `condition` 未写入仓库。
  - 未覆盖：HarmonyOS 真机 / 手机形态模拟器（本次只有 2in1 窗口形态模拟器），lens 真模糊在鸿蒙上不启用（同 Android 走半透明玻璃底）。

## v1.2.0 改动验证（2027-01-01）

本轮新增/改动集中在共享层（`nav-types` / `nav-math` / `nav-icons` / `nav-registry` / 10 款 variants / 宿主 uvue / 示例页），按平台实测如下：

| 平台 | 本轮验证 | 备注 |
|---|---|---|
| Android 真机（REP-AN00 / Android 15） | ✅ 运行验证 | 新图标 + `iconText="★"`、13 个款级特有色（flip / drawer / spot / orbit / ink / lens / line / island）、expand 长标签（ja「チャット」加宽完整显示 / 7 字省略号）与按新胶囊宽换算的点击命中、`preset="auto"` 随系统深浅色实时切换（`cmd uimode night yes/no`，已复原）；默认 `line` 与基线图对照目检一致 |
| iOS 模拟器（iPhone 16 Pro / iOS 18.6） | ✅ 运行验证 | 默认 island 正常；expand 组合（search/cart/category/notice + `iconText="★"` + 长标签「チャット」）渲染与胶囊加宽正常 |
| Web（Chromium / agent-browser 390×844） | ✅ 运行验证 | 自定义图标 + `iconText` + glow/halo 无报错；expand ja 长标签与点击命中通过；`preset="auto"` 初始 `prefers-color-scheme: dark` 与运行中 `set media dark/light` 均正确切换 |
| 微信小程序 / 支付宝小程序 | ✅ 编译通过（`cli launch ... --compile true`） | 本轮未做运行态二次全量复测 |
| 鸿蒙 | ✅ 编译通过（App 分支与 Android 共用，Android 实测） | 本轮未做运行态二次复测 |

本轮平台差异发现与处理：

- Android 原生 canvas `ctx.measureText` 首帧恒返回 0、后续返回不稳定宽度 → expand 长标签改为按字符类别的等宽估算（跨端结果一致、可复现），不依赖 `measureText`。
- 自定义主题 `rgba(...)` / `rgb()` 颜色被 `parseHexColor` 当 hex 解析导致通道错误（Android 上表现为 spot 条体变绿、lens 下半黑块、island 条体描边变亮绿）→ `parseHexColor` 统一支持 `#hex / rgb() / rgba()`；`lens` 的 `withAlpha2` 复用统一解析；`spot` 的 `rgbTripletOf` 接受 `rgb()` 串。该类问题为 v1.1 纯自定义主题路径遗留（默认主题无影响）。
- Web 实测 `uni.getSystemInfoSync().hostTheme` 为 undefined（`onHostThemeChange` 监听可用）→ `preset="auto"` 在 Web 初始值改读 `window.matchMedia('(prefers-color-scheme: dark)')`。
- Android 原生 canvas 实测部分 emoji（⭐ U+2B50）`fillText` 不渲染，单色字符（★ U+2605）正常 → `iconText` 文档建议单色字符或内置图标。
- `iconImage` 图片图标评估结论：uni-app x 原生 canvas `drawImage` 签名为 `Image` 元素（`UniImageElement`）而非路径/URI，小程序 2D canvas 又需各自 `createImage()`，跨端无法用同一 API 统一实现 → v1.2.0 不支持，文档明示。

## v1.3.0 改动验证（2027-01-02）

| 平台 | 本轮验证 | 备注 |
|---|---|---|
| Android 真机（REP-AN00 / Android 15） | ✅ 运行验证 | island 角标 3/12/单项绿 NEW/120→99+/heart+dot；drawer 卡片角标（5/NEW/dot）与 compass/video；orbit 环上角标（含淡出）；spot 上 music/shop/calendar/wallet/camera；expand `@reselect` 提示回显 + `durationScale=6` 慢放中途帧/终态；`expand&locale=ru`「Чаты」 |
| iOS 模拟器（iPhone 16 Pro / iOS 18.6） | ✅ 运行验证 | tabbar 页 `safeArea=1` 导航位于手势条上方（根高含 34pt 安全区）；expand `locale=auto` 在 zh-CN 系统回落中文 |
| Web（Chromium / agent-browser 390×844） | ✅ 运行验证 | island 角标/红点/单项角标色/新图标无报错；locale=auto 按浏览器语言（zh-CN）映射；expand 重复点击显示 `@reselect` 提示 |
| 微信小程序 / 支付宝小程序 | ✅ 编译通过（`cli launch ... --compile true`） | 本轮未做运行态二次复测 |
| 鸿蒙 | ✅ 编译通过（App 分支与 Android 共用，Android 实测） | 本轮未做运行态二次复测 |

本轮要点：角标文本宽度按字符估算（不依赖 `measureText`）；无 badge/dot 时 `drawNavBadge` 直接返回，不增加默认绘制；`durationScale` 仅在宿主缩放动画时长与进度映射，各款 draw 不改；`safeArea` 根高 = 画布高 + `safeAreaInsets.bottom`（`applyLayout` 时读取）；`locale="auto"` 通过 `getSystemInfoSync().language`（回退 `getAppBaseInfo().language`）映射。

## 下一步

1. 鸿蒙真机/手机模拟器（可选）：在 HarmonyOS 手机设备上复测 10 款与场景页/tabbar 点击（当前以 2in1 模拟器验证）。
2. 多语言（已落地基础能力）：`locale` prop + 示例页 `?locale=` / `?lang=` 调试入口；可按需补充更多语言。
3. 支付宝真机（可选）：在支付宝真机上复测场景页 / tabbar 与长按/快速连点等交互细节。
4. 下个版本候选：非 5 项（3–5 项）布局适配、`labels` 标签显示模式、无障碍 `ariaLabel`、第 11 款新 variant、iOS 真机补测。
