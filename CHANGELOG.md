# Changelog

本文件记录用户可见的行为变化（[Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 风格）。
插件包内的版本记录另见 `uni_modules/dange-mx-bottom-nav/changelog.md`。

## [1.1.0] - 2027-01-01

### 新增
- `locale` prop 与内置多语言默认项（`zh-Hans` / `zh-Hant` / `en` / `ja` / `ko`）：未传 `items` 时按 `locale` 切换默认标签，自定义 `items` 仍优先；`items` 未传改为内部解析默认值（不再要求父级传数组）。
- uni-app x Web（Chromium / Safari）适配验证通过，`package.json` 平台兼容标记 `web.safari/chrome = √`。
- 适配微信小程序（mp-weixin）并运行验证通过：`package.json` 平台兼容标记 `mp.weixin = √`；新增小程序端 canvas 获取/异步 rect 缓存/帧驱动适配与跨平台页面参数读取工具。
- 小程序 rAF 加固：canvas rAF 不可用时自动回退 setTimeout，并保护缺失时间戳。
- 适配支付宝小程序（mp-alipay）并运行验证通过：`package.json` 平台兼容标记 `mp.alipay = √`；`navigateTo` 进入新页面时转场期间的首帧绘制会被丢弃，增加转场后延时补绘兜底；支付宝 canvas `tap` 事件缺少 `detail` 导致运行时归一化报错，改为 `MP-ALIPAY` 下底层透明 view 接管点击。
- 适配鸿蒙（app-harmony）并运行验证通过：`package.json` 平台兼容标记 `harmony = √`；修复鸿蒙画布在 `restore` 后才应用变换导致图标不显示的问题（图标/椭圆改为在变换内上色）；修复 2in1 自由窗口下指针 `clientY` 含系统标题栏导致的点击整体下偏。

## [1.0.1] - 2026-12-31

### 修复
- 06 环轨居中（orbit）真机点击失效：命中边界判断在槽位序列非升序时恒为越界，且 `|偏移|=2` 的命中中心计算错误；已修正并通过 Android 真机回归。
- `navigateTo` 进入整页宽底栏页面（如 showcase/scene）时首帧导航按估算宽度放大并右侧裁切：初始化布局稳定后补设 backing 并重绘一帧。
- 运行期切换 `renderScale` 后缩放错乱（旧 transform 未更新）：延迟补一次样式并重建 backing / 重绘。
- 自定义扩展：drawer 单项 `color/activeColor` 在默认主题下被默认色板短路、island 选中标签未取 `labelActiveColor`、`paddingX` 下点击命中中心未同步内缩，均已修复。

## [1.0.0] - 2026-12-28

### 新增
- **10 款 canvas 自绘底部导航**：`expand / island / line / lens / flip / orbit / drawer / spot / split / ink`，零图片资源、零运行时依赖；`v-model` + `@change` 事件；按款特判的点击命中。
- **主题系统**：`theme`（18 个可选 token：选中/未选色、条体渐变、标签色、字号/字重/字体、图标尺寸/描边、指示器色、圆角、内边距、`heightScale`、阴影强度）+ `preset`（`light` / `dark` / `brand`）+ `items` 单项覆盖（`color` / `activeColor` / `labelColor` / `iconSize`）；合并优先级为「款内置默认 < preset < theme < 单项」，不传参时与初始实现逐像素一致。
- **播放控制**：`motion`（自动轮播开关）、`paused`（冻结 rAF，用于滚动列表场景）。
- **Tabbar 演示页**：`/pages/tabbar/index`，点击底栏切换上方内容界面（5 屏），支持 `variant/theme/preset/active/auto` 参数。
- **性能工具链**：`scripts/perf/`（iOS/Android 启动串行锁、截图、录屏、帧耗时采集与基线脚本）。
- **开源与发布准备**：MIT LICENSE、CONTRIBUTING、插件化落位 `uni_modules/dange-mx-bottom-nav/`、发布清单与市场素材（`docs/marketplace/`）。

### 优化
- 渲染分辨率降至 `RES_SCALE=0.56`（外层 view 缩放 + canvas 小尺寸；有效像素密度 = drawDpr × RES_SCALE ≈ iOS 1.68× / Android 1.47×），iOS 模拟器稳态中位由均值 65.5ms/帧降至 22.7ms/帧（约 −65%）。
- 绘制调用优化：line 颜色 LUT + 分桶合并描边；ink 阴影降层与颈部圆链降采样；spot 常量渐变缓存、光锥 5→3 层 + 投影 5→3 层 + clip 合并（iOS 83.0→28.3ms）；flip 金面渐变局部坐标缓存；drawer 投影 5→3 层；split/island/lens/orbit/expand 静态渐变与阴影层优化。
- 总览页滑动：修复 `:scroll-top`/`@scroll` 反馈互搏、滚动期全列表重建与多 canvas 并发轮播（Android 渲染帧数 +72%，p90 −11%）。

### 修复
- `nav-ink.uts` 对 `const pieces` 再赋值导致的运行时报错（iOS/Android）。
- iOS 原生 `DCloudUniCanvas GPath::Arc/NormalizeAngles` 断言崩溃：`roundRectPath` 的 `ctx.arcTo` 改为三次贝塞尔近似，并加入数值保护（split/flip 长跑不再 SIGABRT）。

### 已知限制
- 仅适配 **uni-app x（蒸汽模式）**；旧 uni-app（vue/nvue）、小程序、Web 不适用，HarmonyOS 未适配。
- 建议固定 5 项布局（槽位表按 5 项实测）。
- 04 lens 的模糊仅在 iOS 使用原生 `backdrop-filter`；Android 为半透明玻璃底回退。
- 性能为模拟器口径（Android 未达「全部 ≤20ms」目标，blocked）；冷启动首次动画仍有预热停顿。详见 `docs/perf-report.md`。
- canvas 自绘的文字与图标无读屏语义。

[1.1.0]: https://github.com/WuNai-hub/motion-nav-x/releases/tag/v1.1.0
[1.0.1]: https://github.com/WuNai-hub/motion-nav-x/releases/tag/v1.0.1
[1.0.0]: https://github.com/WuNai-hub/motion-nav-x/releases/tag/v1.0.0
