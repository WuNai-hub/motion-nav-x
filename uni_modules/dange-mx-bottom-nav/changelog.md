# 更新记录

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
