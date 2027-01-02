# Contributing

感谢关注 **MX Bottom Nav**（`motion-nav-x`）。这是一个面向 **uni-app x（蒸汽模式）** 的 canvas 自绘底部导航组件库，MIT 开源。参与前请阅读以下约定。

## 1. 环境与运行

- HBuilderX ≥ 5.39（需支持 uni-app x / vapor:true）
- 目录即插件：`uni_modules/dange-mx-bottom-nav/`（easycom 自动引入 `<mx-bottom-nav>`）
- 运行示例（iOS 模拟器 / Android 模拟器）：

```bash
# iOS
"/Applications/HBuilderX.app/Contents/MacOS/cli" launch app-ios \
  --project "$(pwd)" --deviceId "<你的 iPhone 模拟器 UDID>" --iosTarget simulator \
  --pagePath /pages/index/index --pageQuery "variant=island"

# Android
"/Applications/HBuilderX.app/Contents/MacOS/cli" launch app-android \
  --project "$(pwd)" --deviceId "<Android 模拟器 serial>" \
  --pagePath /pages/tabbar/index
```

- 演示页：`/pages/index/index`（10 款展台）、`/pages/tabbar/index`（点底栏切内容界面）。
- 性能采集脚本见 `scripts/perf/`（需自行设置环境变量 `MX_IOS_UDID` / `MX_AVD_NAME`，可用 `MX_PROJ` 指定仓库根）。

## 2. 代码结构约定

```
uni_modules/dange-mx-bottom-nav/
  components/mx-bottom-nav/
    mx-bottom-nav.uvue      宿主：尺寸/dpr/缩放、rAF、点击命中、v-model、props(theme/preset/reducedMotion...)
    nav-types.uts           类型（MXNavItem / MXNavVariantSpec / MXNavFrame / MXNavTheme...）
    nav-math.uts            纯函数：缓动/颜色/圆角路径/resolveTheme（含 13 个款级特有色）
    nav-icons.uts           20 枚内置矢量图标 + iconText 字符图标绘制
    nav-badges.uts          角标 / 红点绘制（badge / dot / 单项 badgeColor）
    nav-registry.uts        10 款注册表（spec / draw 分发 / 点击命中中心）
    variants/nav-*.uts      各款确定性绘制函数（只依赖 MXNavFrame）
  package.json / readme.md / changelog.md / license.md
```

- **零回归原则**：涉及视觉的改动，默认参数必须与改动前逐像素一致（对照方式见 `docs/perf-report.md`）。
- **主题化**：颜色/字号/圆角/内边距等一律走 `frame.theme`（`resolveTheme`），不要在变体里新写硬编码色板。
- 新增 variant：在 `variants/` 新增 `nav-<name>.uts` 并在 `nav-registry.uts` 注册 spec 与默认主题表。
- 平台红线：`roundRectPath` 使用三次贝塞尔实现，**不要改回 `ctx.arcTo`**（原生渲染线程会 SIGABRT）；保持 `safeScale/isFin` 数值保护。
- 调试开关 `DEBUG_PERF` / `DEBUG_LOG` 仅用于测量，交付前必须为 `false`。

## 3. 提交规范

- 使用 Conventional Commits：`feat: / fix: / perf: / refactor: / docs: / chore:`
- 一次提交只做一件事；视觉改动请在提交说明中附前后对比数据或证据路径。
- 更新 `docs/` 与根 `CHANGELOG.md`（用户可见的行为变化必须记录）。

## 4. 验收清单（提 PR 前）

- [ ] 10 款静止态对照参考无可见劣化（iOS + Android 各一套截图）
- [ ] 切换动画抽查（重点 02/05/09/10）无白屏/残影/崩溃
- [ ] `theme/preset（含 auto）/items/reducedMotion` 覆盖生效且默认值不变
- [ ] 全部 `.uts/.uvue` lint 0 诊断；DEBUG 开关为 false
- [ ] 日志无 `[mx-nav-err]` / Error / Exception
- [ ] `docs/perf-report.md` 中相关指标已更新（如有性能影响）

## 5. 行为准则

保持友善与就事论事；不接受人身攻击与歧视性言论。议题与 PR 默认使用中文或英文。
