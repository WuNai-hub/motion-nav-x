# Tabbar 切换演示页（pages/tabbar/index）

## 它是什么
一个真实可用的「底部导航 + 内容切换」页面：点击底栏任意一项，上方内容区切到对应界面，底部选中态同步移动。用来回答「组件作为 tabbar 时怎么接页面/内容切换」这个问题——组件本身只负责导航条与选中态（`v-model` + `@change`），内容切换由宿主页面编排。

## 结构
- 顶栏：标题随 tab 变化，副标题显示当前 `variant / preset / theme` 与「上次切换：x #n」。
- 内容区（flex:1）：按 `activeKey` 切换 5 个面板，180ms 淡入 + 位移过渡（v-if 重挂载重播）。
  - 首页 home：Hero 卡 + 列表
  - 发现 discover：2×3 彩色宫格
  - 消息 message：会话列表 + 未读角标
  - 收藏 bookmark：居中空白态
  - 我的 person：资料卡 + 数据统计 + 菜单
- 底部：`<mx-bottom-nav v-model="activeKey" :motion="false" @change="onNavChange" />`（用户主动切换才动画）。

## 页面参数
| 参数 | 说明 |
|---|---|
| `variant` | 10 款之一，默认 `island`（非法值回退 island） |
| `theme` | JSON，主题 token 覆盖（见 README「主题与自定义」） |
| `preset` | `light`（默认）/ `dark` / `brand` / `auto`（跟随系统深浅色） |
| `safeArea` | `?safeArea=1`：由组件 `safeArea` prop 接管底部安全区留白（默认走页面旧逻辑） |
| `active` | 初始选中 key |
| `auto` | 调试用自动轮播间隔 ms（仅演示；正式使用建议关掉，用受控切换） |

## 运行方式
```bash
# Android（专用 AVD，序列号以 adb devices 为准）
/Applications/HBuilderX.app/Contents/MacOS/cli launch app-android \
  --project <你的项目路径> \
  --deviceId <Android 模拟器 serial> --pagePath pages/tabbar/index \
  --pageQuery "variant=island&preset=light"

# iOS 模拟器
/Applications/HBuilderX.app/Contents/MacOS/cli launch app-ios \
  --project <你的项目路径> \
  --deviceId <你的 iPhone 模拟器 UDID> --iosTarget simulator \
  --pagePath pages/tabbar/index --pageQuery "variant=island"
```
从总览页进入：打开应用 → 顶部「Tabbar 切换演示」卡片（`uni.navigateTo`）。

## 实测结论（模拟器）
- **Android**（专用 AVD，1080×2400）：初始 home → `input tap 539 2270` 点「消息」，日志 `[tabbar-demo] change key=message index=2`，标题/内容/选中槽同步；再 `tap 222 2270` 回到 home（`change key=home index=0`）。证据：`docs/preview/tabbar-demo/tabbar_and_before.png`、`tabbar_and_tap3.png`、`tabbar_and_after_back.png`。
- **自定义主题**：`variant=ink&theme={"activeColor":"#ff5a3c","inactiveColor":"#6b7280","labelColor":"#1f2937","fontSize":30,"fontWeight":"600","iconSize":44}` → 橙色墨滴选中态，布局不破（`tabbar_and_theme_ink.png`）。
- **iOS**（iPhone 16 Pro 模拟器）：无触摸注入工具，用 `?auto=1200` 驱动 v-model 验证面板与选中态同步轮转；`preset=dark` 生效（`ios_tabbar_before.png`、`ios_tabbar_auto_later.png`、`ios_tabbar_dark.png`）。
- **回归**：总览页滚动/懒挂载、单款展台 `variant=expand&auto=1200`、入口跳转均正常；lint 0 诊断，DEBUG 开关 false。

## 限制与注意
- iOS 自动轮播时可能出现约 1 帧的「内容已切、canvas 未重绘」不同步（两次原生渲染时序），点击路径未复现，不影响正确性。
- 内容区为静态数据；极端小屏/大字号适配未完整验证。
- APK/IPA：本工程未提供安装包；uni-app x 目前只能走 HBuilderX 云打包（会写 manifest 的 appid 等），如需正式包请自行发起云打包或使用自定义基座。
