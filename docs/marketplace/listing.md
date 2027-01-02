# MX Bottom Nav · 插件市场详情页文案

> 用途：DCloud 插件市场（ext.dcloud.net.cn）详情页发布文案，可直接复制到发布后台。
> 插件 ID：`dange-mx-bottom-nav`｜版本：**1.3.0**｜作者：蛋哥（dange）｜协议：MIT｜价格：免费
> 事实口径：仓库 `README.md`、`docs/plugin-publish-checklist.md`、`docs/scenarios-and-extensibility.md`、`docs/perf-report.md`、`uni_modules/dange-mx-bottom-nav/package.json`。

---

## 一、插件名

**MX Bottom Nav**

## 二、副标题 / 一句话卖点（≤40 字）

uni-app x 蒸汽模式专用 · 10 款 canvas 自绘底部导航

> 备用（更偏卖点）：零图片零依赖的 10 款动效底部导航，仅 uni-app x 蒸汽模式可用

## 三、详细介绍（约 450 字）

MX Bottom Nav 是面向 **uni-app x（蒸汽模式）** 的底部导航组件：10 款导航全部用 `<canvas>` 2D 接口手工绘制，包括圆角路径、贝塞尔曲线、线性与径向渐变、镂空挖洞、矩阵变换与中文文字绘制，**不依赖图片、矢量图、CSS 滤镜或关键帧动画，零三方依赖**。

10 款 variant 覆盖常见导航形态：`expand` 伸缩标签、`island` 浮岛让位、`line` 弹线落点、`lens` 磨砂透镜、`flip` 翻面选中、`orbit` 环轨居中、`drawer` 抽屉书签、`spot` 聚光追踪、`split` 双岛开合、`ink` 墨滴相连；每款都是独立绘制函数，只依赖统一帧数据，切换过程确定、可重放。

组件针对蒸汽模式做了适配，并提供完整的主题与自定义能力：20 个全局主题参数 + 13 个款级特有色参数、light / dark / brand / auto（跟随系统深浅色）四套预设，以及列表项级别的颜色与图标尺寸覆盖；图标内置 20 枚手绘矢量（含搜索、购物车、分类、通知、设置、播放、收藏星、爱心、视频、音乐、店铺、指南针、日历、钱包、相机等），也支持 `iconText` 传字符/emoji 图标；每项支持数字/文本角标、小红点与单项角标底色；**不传主题时逐像素保持各款现状配色，零回归风险**。交互上支持 `v-model` 双向绑定与 `change` / `reselect` 事件（再次点击当前项抛 `reselect`），点击命中按款型分别计算，另有动效开关、减弱动效（`reducedMotion`）、动效时长倍率（`durationScale`）、底部安全区适配（`safeArea`）与滚动暂停，方便长列表与页面转场编排；01 伸缩标签支持长文案自适应（胶囊自动加宽，超限缩字号 / 省略号）。多语言通过 `locale` prop 内置 13 种语言默认标签（zh-Hans / zh-Hant / en / ja / ko / es / fr / de / pt / ru / th / vi / id），也支持 `locale="auto"` 跟随系统语言；除 App 双端外，还适配了 uni-app x Web（Chrome / Safari）、微信小程序、支付宝小程序与鸿蒙。

适合需要强风格底部导航、又不希望引入图片资源的应用。

## 四、适用平台与前提

> ⚠️ **本插件仅支持 uni-app x + 蒸汽模式**（`manifest.json` → `uni-app-x.vapor = true`）。**旧版 uni-app（vue / nvue）不适用**，请勿在这些工程中使用。

| 平台 | 支持情况 | 说明 |
|---|---|---|
| uni-app x · App iOS | ✅ 已验证（模拟器口径）；真机适配持续验证中 | HBuilderX 5.39 / iOS 18.6 模拟器（iPhone 16 Pro） |
| uni-app x · App Android | ✅ 已验证（模拟器 + **真机**）；软件渲染下原 ≤20ms 目标 blocked | Android 14 AVD（软件渲染）；真机 HONOR REP-AN00 / Android 15（1224×2700@520dpi，60Hz） |
| uni-app x · Web（Chrome / Safari） | ✅ 已验证 | uni-app x Web（VDOM）；10 款静止态 + 真实点击 + 场景页 / tabbar + 主题 / 多语言 |
| uni-app x · 微信小程序 | ✅ 已验证 | 微信开发者工具 2.02 / 基础库 3.18.1；10 款静止态 + 场景页真实点击 + tabbar + `locale` |
| uni-app x · 支付宝小程序 | ✅ 已验证 | Mini Program Studio 3.11.0 / 基础库 2.10.36；10 款静止态 + 场景页 / tabbar 真实点击 + 多语言 / 主题 |
| uni-app x · 鸿蒙 HarmonyOS | ✅ 已验证（模拟器口径） | DevEco Studio 26.0.1 / HarmonyOS 6.0.0（API 20）2in1 模拟器；10 款静止态 + 场景页 / tabbar 真实点击 + 主题 / 多语言 |
| 旧版 uni-app（vue / nvue） | ❌ 不支持 | 本插件只面向 uni-app x |

前提条件：

- HBuilderX 5.39+，工程为 uni-app x（Vue 3）并开启**蒸汽模式**；
- 依赖 `<canvas>` 2D、`requestAnimationFrame`（小程序端为 `CanvasContext.requestAnimationFrame`，不可用时回退 `setTimeout`）、UTS 与 `getCurrentInstance()`；
- 组件根宽 100%、高度按逻辑画布等比缩放，需由父容器控制宽度；背景透明（02 缺口、09 缝隙会真实透出下层页面内容）。

## 五、安装与使用

### 安装（uni_modules 自动引入）

1. **插件市场安装（推荐）**：在 HBuilderX 插件市场搜索 `MX Bottom Nav`，安装到工程的 `uni_modules/` 下。
2. **手动拷贝**：下载插件包解压后，把 `uni_modules/dange-mx-bottom-nav/` 整体拷贝到工程的 `uni_modules/` 下。
3. **组件引入**：组件通过 **easycom 自动识别 `mx-bottom-nav`**，页面里直接使用标签即可，无需手动注册；也可以显式 `import`。后续发布/更新版本时，在 HBuilderX 中右键 `uni_modules/dange-mx-bottom-nav` 选择「发布到插件市场」。

> 插件目录内不含 `manifest.json / pages.json / App.uvue / main.ts / uni.scss` 等工程壳文件。

### 最小示例（含 theme / preset 用法）

```vue
<template>
  <view class="page">
    <view class="content">{{ tabs[activeIndex].label }}</view>
    <!-- 不传 items 即用默认 5 项：首页 / 发现 / 消息 / 收藏 / 我的 -->
    <mx-bottom-nav
      variant="island"
      preset="dark"
      v-model="active"
      :theme="{ activeColor: '#5bcda7', inactiveColor: '#9aa0ae' }"
      @change="onTabChange" />
  </view>
</template>

<script setup lang="uts">
  // easycom 自动识别时可省略下面这行；显式导入写法：
  import MxBottomNav from '@/uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue'

  const active = ref('home')
  const activeIndex = ref(0)
  const tabs = [
    { key: 'home', label: '首页' },
    { key: 'discover', label: '发现' },
    { key: 'message', label: '消息' },
    { key: 'bookmark', label: '收藏' },
    { key: 'person', label: '我的' }
  ]
  const onTabChange = (key: string, index: number): void => {
    activeIndex.value = index        // 在这里切换页面 / 内容
  }
</script>
```

更多主题写法（渐变异色条体 + 高度缩放、items 单项选中色覆盖）：

```vue
<!-- 渐变异色条 + 高度缩放 -->
<mx-bottom-nav variant="island" v-model="active"
  :theme="{ barColorFrom: '#1c1c22', barColorTo: '#2d2d38', heightScale: 1.05 }" />

<!-- preset="brand" + items 单项选中色覆盖（color / activeColor / iconSize 10 款均生效） -->
<mx-bottom-nav variant="expand" v-model="active"
  :items="[{ key: 'home', label: '首页', icon: 'home', activeColor: '#e11d48' }]" />

<!-- 跟随系统深浅色 + locale="auto" + 角标/红点 + 动效倍率 + 安全区 + 重复点击 -->
<mx-bottom-nav variant="island" preset="auto" locale="auto" v-model="active"
  :durationScale="1.5" :safeArea="true" @reselect="onReselect"
  :items="[{ key: 'home', label: '搜索', icon: 'search' },
           { key: 'discover', label: '购物车', icon: 'cart', badge: 12, badgeColor: '#34c759' },
           { key: 'message', label: '分类', icon: 'category', dot: true },
           { key: 'bookmark', label: '通知', icon: 'notice', badge: 'NEW' },
           { key: 'person', label: '我的', icon: 'heart', badge: 120 }]" />
```

合并优先级：**款内置默认 < `preset` < `theme` < `items` 单项覆盖**。`change` 只在用户点击时触发；程序化修改 `v-model` 只播动画、不再抛事件。建议用宽度容器包裹组件，并可 `motion=false` 关闭动画。

## 六、10 款 variant 速览

> 每款的动效细节、推荐/慎用场景与接入要点见仓库文档 `docs/scenarios-and-extensibility.md` §1.1–§1.10。

| # | 名称 | variant | 风格 | 建议场景 |
|---|---|---|---|---|
| 01 | 伸缩标签 | `expand` | 浅色克制、经典胶囊 | 阅读 / 资讯 / 效率工具的 5 个主频道 |
| 02 | 浮岛让位 | `island` | 深色年轻、薄荷绿浮岛 + 真镂空 | 深色内容社区、音乐 / 视频 / 潮流 App |
| 03 | 弹线落点 | `line` | 红白活力、进度线隐喻 | 电商 / 短视频 / 年轻社交；「路径 / 进度」叙事 |
| 04 | 磨砂透镜 | `lens` | 玻璃拟态、高级感（iOS/Web 真模糊） | 效率 / 天气 / 音乐 / 系统工具 |
| 05 | 翻面选中 | `flip` | 拟物高端、米色 + 金 | 奢侈品 / 汽车 / 高端会员 / 精品电商 |
| 06 | 环轨居中 | `orbit` | 深色紫调、传送带趣味 | 潮玩 / 二次元 / 年轻化社区、创作工具 |
| 07 | 抽屉书签 | `drawer` | 浅彩手账、马卡龙书签 | 文艺 / 手账 / 阅读 / 女性向 / 生活方式 |
| 08 | 聚光追踪 | `spot` | 深色舞台灯光 | 影音 / 直播 / 夜间模式 / 科技感产品 |
| 09 | 双岛开合 | `split` | 白 + 商务蓝、干净专业 | 效率 / 工具 / 金融 / 商务类 App |
| 10 | 墨滴相连 | `ink` | 极简东方、黑白墨色 | 极简 / 文创 / 茶文化 / 出版阅读 |

各款时长 280–660ms 不等（`line` 最慢 660ms、`drawer` 最快 280ms）；是否需要常驻文字标签可按上表与 §1.11 的横向对比选择。

## 七、常见问题与限制

1. **固定 5 项布局**：槽位表按 5 项实测，`items` 少于/多于 5 项会按首尾槽位均分槽位，但 02 / 05 / 06 / 07 / 09 / 10 的装饰几何按 5 项设计，**建议只传 5 项**。
2. **毛玻璃差异**：04 磨砂透镜的真模糊仅在 **iOS（及 Web）** 由原生 `backdrop-filter` 提供；**Android 与小程序回退为 canvas 半透明玻璃底**（无真模糊，其余观感一致），VDOM 模式下同样退化。Android-only 产品请谨慎选择该款。
3. **性能口径**：**Android 真机**（HONOR REP-AN00 / Android 15 / 60Hz，默认全分辨率 `RES_SCALE=1.0`）动画帧间隔 **15.8–16.6ms/帧全部跟住 60Hz vsync**，`dumpsys gfxinfo` janky **2.13%**、p95 **12ms**；点击链路与底栏隐藏/恢复三段式交互实测通过。**模拟器口径**（历史数据，供横向参考）：iOS 15.9–30.2ms/帧（均值 22.7，`spot` 83.0→28.3）、Android 19.3–25.5ms/帧（均值 21.8，未达「全部 ≤20ms」，受软件渲染限制，故在真机上以跟住 vsync 为准）。低端机可用 `renderScale` prop 降档（如 `:render-scale="0.7"`）。冷启动首次动画有 1–3s 级预热停顿。数据详见 `docs/perf-report.md`。
4. **读屏语义**：Canvas 自绘的文字与图标**没有读屏语义**，无障碍场景需在组件外层自行补充语义。
5. **平台适配**：已适配并验证 App（Android / iOS / 鸿蒙）、uni-app x Web（Chrome / Safari）、微信小程序、支付宝小程序；旧版 uni-app（vue/nvue）不支持。小程序端通过 `uni.createCanvasContextAsync` + 异步 rect 缓存适配，支付宝 `navigateTo` 转场后首次绘制有延时补绘兜底；鸿蒙端补偿 2in1 自由窗口标题栏导致的点击偏移（全屏设备不触发）。
6. 其他已知近似：20 枚内置图标为手绘矢量，细节比例按各款做了适配（~1–3px 级差异）；05 翻面用 scaleY 模拟 180°、无真实 3D；03 残波、08 光锥晕、10 墨滴颈部为近似模型；标签字体默认 `sans-serif` 中文回退，改 `fontFamily` 需双端复测居中。
7. **图标自定义边界**：图片图标 `iconImage` 暂不支持（uni-app x 原生 canvas `drawImage` 需 `Image` 元素而非路径/URI，跨端无法统一实现）；`iconText` 字符图标按状态色绘制，emoji 彩色字形不受状态色控制，且 Android 原生 canvas 实测部分 emoji（如 ⭐）不渲染，推荐单色字符（★ ♥ ♪）或内置图标。
8. **长标签**：01 expand 胶囊按文案自动加宽（不超出条体右缘），超限时先缩字号（下限 0.72×）再截断加 `…`；宽度为字符类别估算，极端字体下可能略有出入。
9. **角标 / 红点**：`items[].badge`（数字 >99 显示 `99+`，<=0 不显示；或短文本）与 `items[].dot`，可用主题 `badgeColor/badgeTextColor` 或单项 `badgeColor` 改色；文本宽度按字符估算；orbit 环上靠边缘图标角标随图标淡出；未设置时无额外绘制开销。
10. **动效与语言**：`durationScale` 只缩放时长与进度映射（默认 1.0）；`safeArea` 按 `safeAreaInsets.bottom` 留白；`locale="auto"` 在初始化 / locale 变化时读取系统语言（运行期切换系统语言需宿主触发更新）。

## 八、致谢

视觉风格与交互灵感来自 @xiaxia-motion（夏夏的AI灵感）开源分享的《10种底部导航UI》第 37 期（[仓库](https://github.com/xiaxia-motion/xiaxia-motion-library)，MIT License）。本插件在同一套设计概念之上，用 uni-app x（蒸汽模式，uts + Canvas 2D）重新实现，并扩展了主题定制、多尺寸适配与性能优化，感谢作者的开放分享。

## 九、开源协议 / 作者 / 更新日志

- **开源协议**：MIT（版权归 蛋哥 / dange），详见仓库根目录 `LICENSE` 与 `uni_modules/dange-mx-bottom-nav/license.md`。
- **作者**：蛋哥（英文 ID：`dange`）。
- **价格**：免费（普通授权版 / 源码版均 0.00 元）。
- **更新记录**：见插件目录 `uni_modules/dange-mx-bottom-nav/changelog.md`（当前 1.3.0：新增角标/红点与单项角标色、`reselect` 重复点击事件、`durationScale` 动效倍率、`safeArea` 安全区适配、`locale="auto"` 跟随系统语言；内置图标扩到 20 枚、语言扩到 13 种）。
- **源码仓库**：`github:WuNai-hub/motion-nav-x`（<https://github.com/WuNai-hub/motion-nav-x>）。
