# 跨平台适配进度（motion-nav-x）

> 最近更新：2026-12-31。目标平台：Android/iOS App（uni-app x）、Web（Chrome/Safari）、微信小程序、支付宝小程序、鸿蒙；多语言与经典 uni-app 单列。

## 状态总览

| 平台 | 编译 | 运行验证 | 状态 |
|---|---|---|---|
| Android App（蒸汽模式） | ✅ | 真机 10 款静止态 / 动画 / 点击 / 录屏逐帧 / gfxinfo / 自定义扩展全通过 | **已支持** |
| iOS App（蒸汽模式） | ✅ | 模拟器 10 款通过；真机本轮暂缓 | 已支持（真机待补） |
| **Web（uni-app x Web · VDOM）** | ✅ HBuilderX 5.39 编译通过 | **Chromium（Edge / agent-browser）**：10 款静止态 + 10 款真实鼠标点击（发现/我的）+ 10 款 **showcase 场景页真实使用**（底栏覆盖真实内容面板，点槽位切换「当前：发现/我的」）+ 动画、theme/preset/items 组合、`heightScale`/`paddingX`、viewport 390↔900 重排、tabbar 5 槽、showcase 列表→场景 navigateTo 全通过，0 console error；**Safari**：island 渲染与真实点击通过 | **已支持**（`package.json` web.safari/chrome 已标 `√`） |
| **微信小程序（mp-weixin）** | ✅ 编译通过 | **运行验证通过（微信开发者工具 2.02 / 基础库 3.18.1，390×844）**：10 款静止态 + 10 款单页真实坐标点击（发现/我的）全部通过；**10 款 showcase 场景页真实使用**（真实标题/内容面板 + 底部导航，点槽位内容面板切换、状态行「当前：发现 / 我的」、底栏选中态同步）全部通过；场景页 CTA→详情页（底栏隐藏）→返回恢复已验；tabbar 页渲染通过；`locale=en` 通过；console 0 error | **已支持**（`package.json` mp.weixin 已标 `√`） |
| 支付宝小程序（mp-alipay） | ✅ 编译通过 | 未运行验证（本机无支付宝开发者工具）；组件适配分支同样覆盖 `MP-ALIPAY`（tap 坐标由运行时归一化），待工具验证 | 进行中 |
| 鸿蒙（app-harmony） | 未验证（本机无 DevEco/鸿蒙设备） | 未验证 | 待环境 |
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

## 下一步

1. 支付宝小程序：用支付宝开发者工具做与微信相同的 10 款点击回归（组件分支已覆盖 `MP-ALIPAY`）。
2. 鸿蒙：有 DevEco 工具链/设备后编译验证。
3. 多语言（已落地基础能力）：`locale` prop + 示例页 `?locale=` / `?lang=` 调试入口；可按需补充更多语言。
