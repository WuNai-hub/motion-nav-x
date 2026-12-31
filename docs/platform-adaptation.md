# 跨平台适配进度（motion-nav-x）

> 最近更新：2026-12-31。目标平台：Android/iOS App（uni-app x）、Web（Chrome/Safari）、微信小程序、支付宝小程序、鸿蒙；多语言与经典 uni-app 单列。

## 状态总览

| 平台 | 编译 | 运行验证 | 状态 |
|---|---|---|---|
| Android App（蒸汽模式） | ✅ | 真机 10 款静止态 / 动画 / 点击 / 录屏逐帧 / gfxinfo / 自定义扩展全通过 | **已支持** |
| iOS App（蒸汽模式） | ✅ | 模拟器 10 款通过；真机本轮暂缓 | 已支持（真机待补） |
| **Web（uni-app x Web · VDOM）** | ✅ HBuilderX 5.39 编译通过 | **Chromium（Edge / agent-browser）**：10 款静止态 + 10 款真实鼠标点击（发现/我的）+ 10 款 **showcase 场景页真实使用**（底栏覆盖真实内容面板，点槽位切换「当前：发现/我的」）+ 动画、theme/preset/items 组合、`heightScale`/`paddingX`、viewport 390↔900 重排、tabbar 5 槽、showcase 列表→场景 navigateTo 全通过，0 console error；**Safari**：island 渲染与真实点击通过 | **已支持**（`package.json` web.safari/chrome 已标 `√`） |
| **微信小程序（mp-weixin）** | ✅ 编译通过 | **运行验证通过（微信开发者工具 2.02 / 基础库 3.18.1，390×844）**：10 款静止态 + 10 款单页真实坐标点击（发现/我的）全部通过；**10 款 showcase 场景页真实使用**（真实标题/内容面板 + 底部导航，点槽位内容面板切换、状态行「当前：发现 / 我的」、底栏选中态同步）全部通过；场景页 CTA→详情页（底栏隐藏）→返回恢复已验；tabbar 页渲染通过；`locale=en` 通过；console 0 error | **已支持**（`package.json` mp.weixin 已标 `√`） |
| **支付宝小程序（mp-alipay）** | ✅ 编译通过（5 页 + 组件） | **运行验证通过（Mini Program Studio 3.11.0 / 基础库 2.10.36，iPhone 13 390×753）**：总览页 10 款静止态上滑逐款通过；真实点击：expand 总览 hero（发现）、tabbar 页 island 5 槽全部、场景页 expand（发现/消息）、island（收藏）、lens（消息，玻璃放大镜）、drawer（发现）、split（发现）、ink（收藏）、orbit tabbar（收藏）；场景页 CTA→详情页（底栏隐藏）→返回恢复；locale（en/ja）、preset=brand、theme JSON、页面参数（variant/active）通过；console 0 error | **已支持**（`package.json` mp.alipay 已标 `√`） |
| 鸿蒙（app-harmony） | **阻塞**：HBuilderX 已安装「鸿蒙真机运行」插件，`cli launch app-harmony` 提示「未检测到鸿蒙工具链，请设置 DevEco Studio 路径」；本机无 DevEco / hvigorw / ohpm / hdc | 未验证 | 待环境 |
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

### 鸿蒙（工具链阻塞）
- HBuilderX 5.39 已安装 `launcher-harmony`（鸿蒙真机运行）插件，但本机无 DevEco Studio（也无 hvigorw / ohpm / hdc），`cli launch app-harmony` 在工具链检测阶段即停止（「未检测到鸿蒙工具链，请设置 DevEco Studio 路径」），无法编译/运行。
- 待环境就绪：安装 DevEco Studio → HBuilderX「偏好设置→运行配置」设置鸿蒙开发者工具路径 → 创建/连接 HarmonyOS 模拟器或真机 → `cli launch app-harmony --project <工程> --deviceId <设备>` 验证（重点：canvas 2D `getContext`、`getBoundingClientRect/offsetWidth`、rAF、`setTransform`、`onResize`、lens 原生模糊回退、场景页/tabbar 真实场景与 10 款点击）。
- 代码层面：Harmony 走 App（非 MP）分支，与 Android/iOS 共用 UTS/Canvas API；暂未发现需平台特判的编译期问题，但未实际编译，不能视为已支持。

## 下一步

1. 鸿蒙：安装 DevEco Studio 并配置路径/设备后编译验证（当前阻塞，未标记支持）。
2. 多语言（已落地基础能力）：`locale` prop + 示例页 `?locale=` / `?lang=` 调试入口；可按需补充更多语言。
3. 支付宝真机（可选）：在支付宝真机上复测场景页 / tabbar 与长按/快速连点等交互细节。
