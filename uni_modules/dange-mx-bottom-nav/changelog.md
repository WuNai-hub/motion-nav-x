# 更新记录

## 1.3.0（2027-01-02）

- 新增角标/红点：`items[].badge`（数字 >99 显示 99+，<=0 不显示；或短文本）、`items[].badgeColor`、`items[].dot`；主题新增 `badgeColor / badgeTextColor`（10 款各自定位，未设置时零开销）
- 新增 `reselect` 事件：再次点击当前已选中项时抛出 `reselect(key, index)`
- 新增 `durationScale` prop：动效时长倍率（0.5 快一倍 / 2.0 慢一倍）
- 新增 `safeArea` prop：自动按底部安全区留白
- 新增 `locale="auto"`：按系统语言自动映射内置标签语言
- 内置矢量图标由 12 枚扩到 20 枚：新增 heart / video / music / shop / compass / calendar / wallet / camera
- 内置语言新增 es / fr / de / pt / ru / th / vi / id（共 13 种）
- 示例页支持 durationScale / safeArea 调试与 reselect 提示；tabbar 演示页支持 safeArea=1

## 1.2.0（2027-01-01）

- 新增 `items[].iconText` 字符/emoji 图标（取代 `icon`，按状态色 fillText 绘制；emoji 彩色字形不受状态色控制）
- 内置矢量图标由 5 枚扩到 12 枚：新增 search / cart / category / notice / setting / play / star
- 新增 13 个款级特有色主题 token：glowColor / haloColor（island）、lineFarColor（line）、lensColor / glassTint（lens）、faceColor / trayColor（flip）、tileColor（orbit）、cardColors / linerColor（drawer）、coneColor / stripColor（spot）、inkColor（ink）
- 新增 `reducedMotion` prop（减弱动效，等价 motion=false）
- 新增 `preset="auto"`：跟随系统深浅色（App 监听 osTheme，Web / 小程序监听 hostTheme，Web 初始值读 prefers-color-scheme）
- 单项覆盖统一：island / orbit 支持单项 iconSize，expand 选中标签支持单项 labelColor
- 01 expand 长标签自适应：胶囊按文案宽度加宽（不超出条体右缘），超限先缩字号（下限 0.72×）再省略号；右侧槽位位移与点击命中同步
- 修复自定义主题下 08 spot 条体变绿、04 lens 下半黑块、02 island 条体描边变亮绿（rgba()/rgb() 颜色被按 hex 解析）
- 图片图标 iconImage 暂不支持（请用内置图标或 iconText）

## 1.1.0（2027-01-01）

- 新增 `locale` prop 与内置多语言默认项（zh-Hans / zh-Hant / en / ja / ko）；传自定义 `items` 时仍以 `items` 为准
- 适配 uni-app x Web（Chromium / Safari）并通过验证
- 适配微信小程序（mp-weixin）并通过运行验证（canvas 2D 上下文、异步 rect 缓存、CanvasContext 帧驱动）
- 小程序帧驱动加固：rAF 异常自动回退 setTimeout，缺失时间戳时使用 Date.now()
- 适配支付宝小程序（mp-alipay）并通过运行验证：`navigateTo` 转场后延时补绘兜底、canvas tap 改由透明 view 接管
- 适配鸿蒙（app-harmony）并通过运行验证：图标/椭圆改为在变换内上色（兼容鸿蒙画布），补偿 2in1 窗口标题栏导致的点击偏移

## 1.0.1（2026-12-31）

- 修复 06 环轨居中（orbit）点击失效：命中边界判断与两端槽位命中中心计算错误
- 修复 `navigateTo` 页面栈进入整页宽底栏页面时首帧导航被放大并右侧裁切
- 修复运行期切换 `renderScale` 后缩放错乱
- 修复自定义扩展：drawer 单项 `color/activeColor` 在默认主题下不生效、island 选中标签未取 `labelActiveColor`、`paddingX` 下点击命中中心未同步内缩
- 补充 Android 真机 10 款全量验证记录（静止态 / 动画 / 点击命中 / 录屏逐帧 / gfxinfo / 冷启动 / 长跑）与自定义扩展排查记录

## 1.0.0（2026-12-29）

- 首版：10 款 canvas 自绘底部导航 variant（expand / island / line / lens / flip / orbit / drawer / spot / split / ink），零图片、零三方依赖
- 主题化：新增 `theme`（18 token 对象）与 `preset`（light / dark / brand）props，合并优先级为「款内置默认 < preset < theme < items 单项覆盖」；不传参时逐像素等于各款现状配色
- `items` 单项覆盖：支持 `color` / `activeColor` / `labelColor` / `iconSize`（按款生效范围见插件 readme）
- 支持 `v-model` 双向绑定、`change` 事件、`motion` 动画开关与 `paused` 滚动暂停
- 适配 uni-app x 蒸汽模式（vapor），示例页提供 `?theme=<JSON>&preset=dark|brand&items=<JSON>` 调试入口
- 性能二轮优化：`RES_SCALE` 0.62 → 0.56，spot 光锥/投影减层 + clip 合并、flip 金面渐变缓存、drawer 投影减层；iOS 模拟器稳态均值 31.75 → 22.7ms/帧

> 发布日期与版本号以实际上架为准；真机表现随设备与负载不同，适配持续验证中。
