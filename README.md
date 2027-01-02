# motion-nav-x · 10 种底部导航 UI（uni-app x）

10 款底部导航组件，全部用 uni-app x 的 `<canvas>` 2D 上下文自绘（圆角路径、贝塞尔、径向/线性渐变、evenodd 镂空、`destination-out`、中文 `fillText`、矩阵变换），不依赖图片 / SVG / CSS 滤镜 / 关键帧。

- 工程类型：uni-app x，Vue 3，**蒸汽模式**（`manifest.json` → `uni-app-x.vapor = true`）
- 验证环境：HBuilderX 5.39，iPhone 16 Pro 模拟器（iOS 18.6）、Android 真机（REP-AN00）、uni-app x Web（Chrome / Safari）、微信开发者工具、支付宝小程序开发者工具、DevEco Studio 鸿蒙模拟器（2in1，HarmonyOS 6.0.0）；10 款逐款静态对照 + 真实点击 + 场景页 / tabbar 实际使用（见 `docs/preview/`、`docs/platform-adaptation.md`）
- 独立工程：不依赖、不改动其它在研项目

**发布形态**：`uni_modules/dange-mx-bottom-nav`（插件 ID：`dange-mx-bottom-nav`，MIT / 免费），2026-12-28 已把组件源码落位到真实 `uni_modules/`，工程级 `components/` 已删除。**已于 2026-12-30 21:54:11 在 DCloud uni-app 插件市场正式发布，2026-12-31 更新 v1.0.1，2027-01-01 更新 v1.1.0 / v1.2.0，2027-01-02 更新 v1.3.0（状态：已上线）**，详情页：https://ext.dcloud.net.cn/plugin?id=32308 。详情页文案与素材见 `docs/marketplace/`（含 `listing.md` / `keywords.txt` / `assets/`），发布清单见 `docs/plugin-publish-checklist.md`。

## 致谢

视觉风格与交互灵感来自 [@xiaxia-motion（夏夏的AI灵感）](https://github.com/xiaxia-motion/xiaxia-motion-library) 开源分享的《10种底部导航UI》（第 37 期，MIT License）。本插件在同一套设计概念之上，使用 uni-app x（蒸汽模式，uts + Canvas 2D）重新实现，并补充了主题定制、多尺寸适配与性能优化。感谢作者的开放分享。

## 效果预览

![封面](docs/marketplace/assets/cover_hd.jpg)

![10 款底部导航一览](docs/marketplace/assets/variants_grid_hd.png)

切换动效（高清 GIF，同内容 MP4 见 [assets](docs/marketplace/assets/)）：

![island 浮岛让位](docs/marketplace/assets/anim_island_hd.gif)
![split 双岛开合](docs/marketplace/assets/anim_split_hd.gif)
![ink 墨滴相连](docs/marketplace/assets/anim_ink_hd.gif)

主题定制（默认 vs 预设）：

![主题对比](docs/marketplace/assets/theme_compare.png)

10 款使用场景完整演示（真机录制，89s；快捷预览见下方 GIF）：

![Showcase 演示](docs/marketplace/assets/showcase.gif)

完整视频：[showcase_hd.mp4](docs/marketplace/assets/showcase_hd.mp4)（1080×2382，25fps）。

Tabbar 演示（点击底部导航切换上方内容界面）：

![tabbar 演示](docs/preview/tabbar-demo/tabbar_and_tap3.png)

## 快速运行

用 HBuilderX 5.39 打开本目录，运行到 iOS 模拟器；或命令行（HBuilderX 已打开且本工程为活动项目时）：

```bash
cli launch app-ios --project <你的项目路径> \
  --deviceId <模拟器UDID> --iosTarget simulator --pagePath /pages/index/index
```

`pages/index/index` 页面参数（`--pageQuery`）：

| 参数 | 说明 |
|---|---|
| `variant=<id>` | 只显示该款全屏展台（`expand / island / line / lens / flip / orbit / drawer / spot / split / ink`） |
| `active=<key>` | 初始选中项：`home / discover / message / bookmark / person` |
| `auto=1`（或 `auto=<ms>`） | 自动轮播切换，用于观察过渡动画 |
| `motion=false`（或 `motion=0`） | 关闭切换动画，透传给组件（缺省 true） |
| `reducedMotion=1`（或 `true`） | 单款展台：开启减弱动效（等价 `motion=false`） |
| `durationScale=<n>` | 单款展台：动效时长倍率（如 0.5 快一倍 / 2 慢一倍） |
| `safeArea=1`（或 `true`） | 单款展台：开启组件底部安全区留白（tabbar 演示页同样支持 `safeArea=1`） |
| `theme=<JSON>` | 单款展台：把 JSON 绑定到组件 `:theme`（仅示例工程调试入口） |
| `preset=dark\|brand\|auto` | 单款展台：内置预设（缺省 light = 现状默认；`auto` 跟随系统深浅色） |
| `items=<JSON>` | 单款展台：覆盖默认 5 项，数组元素可含 `iconText/badge/badgeColor/dot/color/activeColor/labelColor/iconSize`；`icon` 可用 20 个内置 id |
| `scroll=<px>` | 总览页初始滚动位置（调试用） |

总览页共 10 个展台，背景、文案与预期一致；为减轻模拟器压力，总览页只挂载视口附近的展台（每个 canvas 首次初始化在模拟器上约需 1.5–2s，真机应更快）。

## 组件用法

```vue
<template>
  <mx-bottom-nav variant="island" v-model="active" @change="onChange" />
</template>

<script setup lang="uts">
  import MxBottomNav from '@/uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue'
  const active = ref('home')
  const onChange = (key: string, index: number) => { /* ... */ }
</script>
```

也可把 `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/` 放进目标工程（easycom 会自动识别 `mx-bottom-nav`，或像上面一样显式 import）。

**属性**

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `variant` | string | `'expand'` | 款型 id，见下表 |
| `items` | `MXNavItem[]` | 首页/发现/消息/收藏/我的 | 每项 `{ key, label, icon }`，`icon` 取 20 个内置 id（`home / discover / message / bookmark / person / search / cart / category / notice / setting / play / star / heart / video / music / shop / compass / calendar / wallet / camera`），或提供 `iconText` 字符/emoji 图标；可带 `badge`/`dot` 角标；不传时按 `locale` 取内置语言；固定 5 项布局 |
| `locale` | string | `''` | 未传 `items` 时的内置多语言标签：`zh-Hans`（默认）/ `zh-Hant` / `en` / `ja` / `ko` / `es` / `fr` / `de` / `pt` / `ru` / `th` / `vi` / `id`，或 `auto`（按系统语言自动映射，识别不了回落 zh-Hans）；传了自定义 `items` 则以 `items` 的 label 为准 |
| `modelValue` | string | `''` | 当前选中项的 `key`，配合 `v-model` |
| `motion` | boolean | `true` | 关闭后切换直接落到终态（无动画） |
| `reducedMotion` | boolean | `false` | 减弱动效：true 时切换直接落终态，等价 `motion=false` |
| `durationScale` | number | `1.0` | 动效时长倍率：0.5 快一倍、2.0 慢一倍（非法/<=0 回退 1.0）；只缩放时长与进度映射，各款动效形状不变 |
| `safeArea` | boolean | `false` | 开启后组件根节点自动追加底部安全区留白（`safeAreaInsets.bottom`），贴底放置时导航位于手势条上方 |
| `paused` | boolean | `false` | 暂停本实例动画（滚动/离屏冻结，恢复后续播） |
| `renderScale` | number \| null | `null` | 渲染分辨率系数（高清优先默认 1.0 = 原生 dpr）；低档设备可传 0.8 / 0.6 降负载 |
| `theme` | `MXNavTheme \| null` | `null` | 主题覆盖对象（20 个全局 token + 13 个款级特有色 token）；`null` = 各款内置默认（零回归） |
| `preset` | string | `'light'` | 内置预设：`light`（= 现状默认）/ `dark` / `brand` / `auto`（跟随系统深浅色：App 监听 `osTheme`，Web / 小程序监听 `hostTheme`，Web 初始值读 `prefers-color-scheme`） |

`items` 每项除 `{ key, label, icon }` 外，可选字段：`iconText`（字符/emoji 图标，非空时优先于 `icon`）、`badge`（数字 >99 显示 `99+` / 短文本）、`badgeColor`（单项角标底色覆盖）、`dot`（小红点，无有效 badge 时生效）、`color`（未选中主色）、`activeColor`（选中主色）、`labelColor`（标签色，有标签的 7 款生效）、`iconSize`（图标基础边长，逻辑 px）。合并优先级：**款内置默认 < preset < theme < items 单项覆盖**。`color` / `activeColor` / `iconSize` 在 10 款均生效；`iconImage` 图片图标暂不支持（uni-app x 原生 canvas `drawImage` 需 `Image` 元素而非路径/URI，跨端无法统一实现）。

**事件**

| 事件 | 参数 | 说明 |
|---|---|---|
| `update:modelValue` | `(key: string)` | 选中项变化 |
| `change` | `(key: string, index: number)` | 选中项变化（仅用户点击触发） |
| `reselect` | `(key: string, index: number)` | 再次点击当前已选中项时触发（不触发切换；可用于“回顶部 / 刷新”） |

组件根宽 100%，高度 = 该款逻辑画布高 × (实测根宽 / 960)，自动缩放；背景保持透明，只画导航本体（02 的缺口、09 的岛间缝隙都会真实透出下层页面内容）。

## 10 款速览

| # | 名称 | variant | 逻辑画布 | 时长(ms) | 效果要点 |
|---|---|---|---|---|---|
| 01 | 伸缩标签 | `expand` | 960×236 | 440 | 选中项展开为深色胶囊（图标+白字），切换时胶囊滑动并拉伸过冲，右侧槽位随之推移 |
| 02 | 浮岛让位 | `island` | 960×318 | 480 | 薄荷绿浮岛浮在胶囊上方，条上有真镂空 U 形缺口；飞行时上浮滑行、落位回弹并扩散光环，缺口内图标被压暗 |
| 03 | 弹线落点 | `line` | 960×286 | 660 | 选中图标红色上移+红标签；红线在选中处隆起窄高斯钟形，红点齐飞、冲过目标、压扁融入线再回弹，线尾残波衰减 |
| 04 | 磨砂透镜 | `lens` | 960×242 | 470 | 玻璃胶囊在 iOS（及 Web）用原生 `backdrop-filter` 真模糊，Android 回退为 canvas 半透明玻璃底；白色光泽透镜滑动并横向压扁 → 过冲拉伸，透镜扫过的图标变深放大 1.4× |
| 05 | 翻面选中 | `flip` | 960×292 | 420 | 5 块键帽磁贴，选中块金渐变+标签；切换时新旧两块绕水平轴 180° 翻面（scaleY 压扁到横条再展开换面） |
| 06 | 环轨居中 | `orbit` | 960×276 | 430 | 中央薰衣草方块固定不动，图标按环形偏移排布并像传送带一样经过方块（方块内并排双图标、标签交叉淡出），下方圆点胶囊随动 |
| 07 | 抽屉书签 | `drawer` | 960×380 | 280 | 5 张马卡龙色书签插在抽屉里，选中卡升起显示标签，旧卡同步等速回落，交错而过 |
| 08 | 聚光追踪 | `spot` | 960×266 | 470 | 顶部发光灯条 + 梯形光锥随选中滑动并拉长/收窄，扫过的图标变白放大上移，标签切换 |
| 09 | 双岛开合 | `split` | 960×262 | 340 | 蓝圆沿抛物线跳到新槽（水平拉伸、垂直压扁，途中携带图标翻转），白色胶囊在两侧开合重排 |
| 10 | 墨滴相连 | `ink` | 960×244 | 360 | 黑色墨圆切换时拉成两瓣+收腰颈部的墨滴，头瓣先行、尾瓣滞后，拖尾被主圆吸收；被墨覆盖的图标依次变白 |

## 主题与自定义

不传 `theme` / `preset` 时逐像素等于各款现状配色（零回归）；合并优先级：**款内置默认 < `preset` < `theme` < `items` 单项覆盖**。

### 主题 token（`theme` 对象，20 个全局字段全部可选）

| token | 类型 | 说明 |
|---|---|---|
| `activeColor` / `inactiveColor` | string | 选中 / 未选中主色 |
| `barColor` | string | 条体主色（只给本字段时按单色处理） |
| `barColorFrom` / `barColorTo` | string | 条体渐变起止色（成对提供时优先于 `barColor`） |
| `labelColor` / `labelActiveColor` | string | 未选中 / 选中标签色 |
| `fontSize` / `fontWeight` / `fontFamily` | number / number\|string / string | 标签字号 / 字重 / 字体族 |
| `iconSize` / `iconStrokeWidth` | number | 图标基础边长 / 描边宽（逻辑 px） |
| `indicatorColor` | string | 指示器色（线 / 点 / 灯条 / 光环等） |
| `radius` | number | 主容器圆角 |
| `paddingX` / `paddingY` | number | 横向 / 纵向内边距（默认 0） |
| `heightScale` | number | 整体绘制高度等比缩放（默认 1.0，不单独拉伸圆形） |
| `shadowIntensity` | number | 投影强度系数（0 = 关闭，1 = 现状） |
| `badgeColor` / `badgeTextColor` | string | 角标 / 红点底色与文字色（默认 `#ff3b30` / `#ffffff`） |

### 款级特有色 token（13 个，全部可选；仅对应款生效，不传 = 现状默认 / 沿用原有派生规则）

| token | 适用款 | 默认 | 说明 |
|---|---|---|---|
| `glowColor` | 02 island | `#55e0b9` | 浮岛周围柔光色 |
| `haloColor` | 02 island | `#a8ead8` | 落位扩散光环色 |
| `lineFarColor` | 03 line | `#e8cbc5` | 红线远端色（近端为 `indicatorColor`） |
| `lensColor` | 04 lens | `#bcd5fc` | 透镜主体主色 |
| `glassTint` | 04 lens | 空（自动） | 玻璃底 / 原生毛玻璃层底色（hex 或 rgba；空 = 由 `barColor` 派生 / 默认蓝玻璃） |
| `faceColor` | 05 flip | `#f3f0e9` | 未选中磁贴正面色 |
| `trayColor` | 05 flip | `#2c2925` | 托盘色 |
| `tileColor` | 06 orbit | 空（自动） | 中央方块主色（空 = 由 `activeColor` 派生 / 默认薰衣草） |
| `cardColors` | 07 drawer | 空（默认 5 色板） | 卡片色板（hex 数组，按项下标循环） |
| `linerColor` | 07 drawer | `#666962` | 内衬色 |
| `coneColor` | 08 spot | `#b0b8ff` | 光锥色（发光 / 柔光团跟随） |
| `stripColor` | 08 spot | `#e9f2ff` | 灯条核心色 |
| `inkColor` | 10 ink | 空（自动） | 墨滴基色（空 = 由 `activeColor` 派生 / 默认墨黑渐变） |

> flip 外壳 / drawer 抽屉面 / split 白岛用 `barColor*`，expand 胶囊 / split 蓝圆 / flip 金面 / ink 墨色 / orbit 方块图标色用 `activeColor`。

### 内置预设（`preset`）

| preset | 定位 | 关键色 |
|---|---|---|
| `light`（缺省） | = 各款现状默认，空覆盖 | — |
| `dark` | 深色系款（02/04/06/08 等） | 条 `#1c1c22`、选中 `#f4f7ff`、未选中 `#9aa0ae`、指示器 `#a5b4ff` |
| `brand` | 品牌色驱动示例（蓝） | 条 `#ffffff`、选中 `#2f6bff`、未选中 `#6b7280`、指示器 `#2f6bff` |
| `auto` | 跟随系统深浅色 | 暗色系统用 `dark` 预设、亮色用 `light`；App 监听 `uni.onOsThemeChange`（初始读 `getSystemInfoSync().osTheme`），Web / 小程序监听 `uni.onHostThemeChange`（Web 初始读 `prefers-color-scheme`） |

> `theme` 字段优先于 `preset`。

### 用法示例

```vue
<!-- 1) 自定义颜色 / 字号字重 / 图标尺寸 -->
<mx-bottom-nav variant="expand" v-model="active"
  :theme="{ activeColor: '#8b5cf6', inactiveColor: '#6b7280', labelColor: '#1f2937',
            fontSize: 30, fontWeight: '600', iconSize: 44 }" />
```

```vue
<!-- 2) 渐变异色条体 + 高度缩放 -->
<mx-bottom-nav variant="island" v-model="active"
  :theme="{ barColorFrom: '#1c1c22', barColorTo: '#2d2d38', heightScale: 1.05 }" />
```

```vue
<!-- 3) 预设 dark/brand + items 单项选中色覆盖（drawer/flip/orbit/island/lens/line/expand 生效） -->
<mx-bottom-nav variant="orbit" preset="dark" v-model="active"
  :items="[{ key: 'home', label: '首页', icon: 'home', activeColor: '#a5b4ff' },
           { key: 'discover', label: '发现', icon: 'discover' },
           { key: 'message', label: '消息', icon: 'message' },
           { key: 'bookmark', label: '收藏', icon: 'bookmark' },
           { key: 'person', label: '我的', icon: 'person' }]" />

<!-- preset="brand" 同理；theme 字段优先于 preset -->
```

> UTS 对 props 深度 watch 支持有限，更新 `theme` 时建议整体替换对象。示例页单款展台可用 `?theme=<JSON>&preset=dark|brand|auto&items=<JSON>&reducedMotion=1` 在线调试。
> 主题解析在 props 变更时完成（每帧只读已解析主题），默认路径保持原有缓存快路径，非默认主题按签名键缓存。

### 10 款使用场景速览

> 每款的动效细节、推荐/慎用场景与接入要点见 [`docs/scenarios-and-extensibility.md`](docs/scenarios-and-extensibility.md) §1.1–§1.10。

| # | variant | 推荐场景 | 慎用 | 详见 |
|---|---|---|---|---|
| 01 | `expand` | 阅读/资讯/效率工具的 5 个主频道，浅色克制调性 | 深色页面、长标签语种、需标签常驻 | §1.1 |
| 02 | `island` | 深色年轻化内容社区、音乐/视频/潮流 App | 浅色或花哨背景、需要选中色强跟随品牌 | §1.2 |
| 03 | `line` | 红白活力配色的电商/短视频/年轻社交；「进度/路径」叙事 | 高频连点切换、极简黑白风格 | §1.3 |
| 04 | `lens` | 追求高级感的效率/天气/音乐/系统工具，玻璃拟态 | Android-only 产品（真模糊仅 iOS/Web）、需文字标签 | §1.4 |
| 05 | `flip` | 拟物/高端调性：奢侈品、汽车、高端会员、精品电商 | 扁平活泼风、需真实 3D 透视、深色页面 | §1.5 |
| 06 | `orbit` | 潮玩/二次元/年轻化社区、创作工具，夜间创作气质 | 3–4 项（硬编码 5 项）、需常驻文字标签 | §1.6 |
| 07 | `drawer` | 文艺/手账/阅读/女性向/生活方式类 App | 商务深色主题、需图标+标签同显 | §1.7 |
| 08 | `spot` | 影音/直播/夜间模式/科技感产品 | 浅色主题、对帧率极敏感的长列表页 | §1.8 |
| 09 | `split` | 效率/工具/金融/商务类 App，白+商务蓝 | 深色背景、需文字标签 | §1.9 |
| 10 | `ink` | 极简/东方美学/文创/茶文化/出版阅读类 App | 深色背景、需标签、对液体真实性要求极高 | §1.10 |

## 集成到你的 uni-app x 项目

1. 将本仓库 `uni_modules/dange-mx-bottom-nav/` 整个目录拷入目标工程的 `uni_modules/` 下（上架后亦可直接从插件市场安装；easycom 自动识别 `mx-bottom-nav`）。
2. 在页面里 `import MxBottomNav from '@/uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue'`（或直接使用 `<mx-bottom-nav>` 标签）。
3. 目标工程建议为 **蒸汽模式**（`manifest.json` → `uni-app-x` 下 `"vapor": true`）：
   - 04 磨砂透镜的毛玻璃层用 `backdrop-filter: blur()`，只在 iOS（与 Web）启用（实测 iOS 蒸汽模拟器真模糊）；**Android 蒸汽模式实测原生毛玻璃 view 会盖在 canvas 上方**，因此 Android 自动关闭原生层、改在 canvas 里画半透明玻璃底（无真模糊，其余观感一致）；VDOM 模式下同样退化为半透明色块。其余 9 款不受影响。
   - 其余款只用 canvas 2D，HBuilderX 4.25+ 的 App 端（iOS / Android）均支持（本工程在 iOS / Android 蒸汽模式均实测）。
4. 页面里放一块容器控制宽度即可（组件自适应容器宽度）。可用 `motion=false` 关闭动画。

## 验证记录（2026-12-27）

- **iOS 模拟器**：HBuilderX 5.39，iPhone 16 Pro（iOS 18.6，dpr=3）；10 款静止态视觉核对（证据图内部归档，未随仓库公开），10 款动画稳态逐款采集，过渡帧连拍核对（`docs/preview/transition_frames_final.jpg`），点击命中、`v-model`、`motion=false` 均实测。
- **Android 模拟器**：Android 14 专用 AVD（1080×2400，dpr=2.625，`swiftshader_indirect`）；10 款静止态视觉核对（证据图内部归档，未随仓库公开）、10 款动画日志（≥12 条/款）、`adb shell input tap` 命中（`docs/preview/android_tap_hit.jpg`）、总览页滚动均 PASS。
- **Android 真机**：HONOR REP-AN00 / Android 15（1224×2700 @520dpi）；`/pages/showcase` 点击链路（列表 → 场景页 → 底栏第 2/4 槽位切换 → 二级页底栏不可见 → `navigateBack` 恢复且选中态保持）逐段截图实测；island/line/flip/spot/ink 各采 10s，末 5 条中位 ≤16.6ms/帧（跟住 60Hz vsync）。证据图见 `docs/preview/device/`，明细见 [`docs/perf-report.md`](docs/perf-report.md) §12。
- **崩溃回归**：iOS split/flip 的 arcTo SIGABRT 已改为三次贝塞尔圆角（nav-math.uts）修复，各连续 6 次无崩溃（`docs/preview/visual_regression/`）。
- **主题化（10/10）**：`theme` / `preset` / `items` 单项覆盖已在 10 款全部接线；默认主题（不传参）逐像素对照 **meanAbs ≤ 0.005**，性能波动 ≤5%，10 款 lint 0 诊断。自定义/preset/单项覆盖的双端证据截图见 `docs/preview/extensibility/`（原始采集于本地临时工作目录，不入库）。
- 所有 `.uts` / `.uvue` 文件通过 `cli lsp lint` 0 诊断；两端终态日志无 `[mx-nav-err]` / Error / Exception；交付状态 `DEBUG_PERF=false`、`DEBUG_LOG=false`。

### 屏幕适配（2026-12-29）

- **矩阵**：iOS 4 档（iPhone SE 3rd / 16 Pro / 16 Pro Max / iPad mini A17 Pro）+ Android 4 档（专用 AVD，运行时 `wm size/density` 覆盖：720×1280@320、原生 1080×2400@420、1440×3200@560、1600×2560@320），每档覆盖总览页 / 单款展台 island / tabbar 演示页，共 8×3 组截图。
- **结论**：手机各档无横向溢出、无标签裁切、无高度异常；平板档发现并修复 3 个问题——导航宽度固定 360 导致占比过小（`pages/index/index.uvue`）、tabbar 满宽导致底栏过高（`pages/tabbar/index.uvue`）、以及挂载后改宽触发蒸汽模式 canvas 重排裁切/残影（`mx-bottom-nav.uvue` 首帧宽度稳定门控）。修复后平板档 560×185.5（原 360×119 展台 / 744×246 底栏）。
- **扩档（第二轮）**：新增 iPad Pro 11-inch (M4) / iPad Pro 13-inch (M4)（≈12.9）竖屏三页，Android 折叠外屏 720×1600@320、折叠内屏 1800×2200@320 三页，全部 PASS；并同会话切换内外屏验证运行期重排。新发现并修复 2 个问题——**运行期窗口尺寸变化不重排**（组件 + 两页面接入 `onResize`，防抖 + 连续两次同宽才重排 + 补绘一帧）、**平板 tabbar 底栏标签被手势条遮挡**（平板档按 `safeAreaInsets.bottom` 加下 padding，手机默认档不变）。
- **横屏**：本机 iOS 未安装 Simulator.app（无法 GUI 旋转）、Android 调试基座竖屏锁定（旋转后被信箱化，`wm size` 翻转亦受限）→ **真横屏未覆盖**，已在文档如实标注；组件已具备 resize 重排能力，待可旋转宿主复验。
- **回归**：默认档（iPhone 16 Pro / Android 原生）与首轮基线逐像素对比 meanAbs ≤ 0.0013（阈值 0.05）；Android 点击命中抽验 island 4/4 命中（误差 ≤5px）。全量 lint 0 诊断。
- **证据**：总档位矩阵、rect 记录与修复明细见 [`docs/screen-adaptation.md`](docs/screen-adaptation.md)，逐档截图见 `docs/preview/adaptation/`。

### v1.2.0 验证记录（2027-01-01）

- **Android 真机**（HONOR REP-AN00 / Android 15，1224×2700）：
  - 默认主题零回归：`line` 单款展台（active=bookmark）与基线图 `docs/preview/device/android_perf_stage_line.png` 对照目检一致（图区 meanAbs ≈ 1.04，差异来自状态栏/抗锯齿）；`island` 默认渲染核对一致；
  - 新功能：`island` 12 个内置新图标（search/cart/category/notice/setting/play/star 等）与 `iconText="★"` 正常；`flip` 的 `faceColor/trayColor/activeColor`、`drawer` 的 `cardColors/linerColor`、`spot` 的 `coneColor/stripColor`、`orbit` 的 `tileColor` + 单项 `iconSize`、`ink` 的 `inkColor` + `iconText`、`lens` 的 `lensColor/glassTint`、`line` 的 `lineFarColor` 均按预期生效；
  - `expand` 长标签：`locale=ja`「チャット」胶囊自动加宽完整显示（不再裁切）；7 字自定义长标签「我的收藏夹列表」显示为「我的收藏…」，右侧槽位不重叠；按新胶囊宽换算点击命中，点中右邻槽位正确切换；缩回短标签后复原；
  - `preset="auto"`：亮色系统下 = 默认；`adb shell cmd uimode night yes/no` 切换系统深浅色时组件运行中实时切换为 `dark` 预设 / 复原（已恢复系统原状 night=no）；
  - 验证中发现并修复：自定义主题下 `spot` 条体渐变变绿（`rgba(...)` 被 `parseHexColor` 当 hex 解析）、`lens` 自定义主题下半黑块（`rgb()` 串传入只认 hex 的 `withAlpha2`）——已让 `parseHexColor` 统一支持 `#hex / rgb() / rgba()`，`lens` 本地 helper 复用同一解析；
  - 另确认 Android 原生 canvas `ctx.measureText` 首帧恒返回 0、后续不稳定 → expand 自适应改用跨端一致的字符宽度估算。
- **iOS 模拟器**（iPhone 16 Pro / iOS 18.6）：默认 island 正常；`expand` 组合验证（`locale=ja` + 自定义 items 含 search/cart/category/notice + `iconText="★"` + 长标签「チャット」）渲染与胶囊加宽正常。
- **Web**（uni-app x Web VDOM，Chromium / agent-browser 390×844）：自定义图标 + `iconText` + glow/halo 渲染无报错；`expand&locale=ja` 长标签与点击命中（按加宽后槽位点到「保存」）通过；`preset="auto"` 初始 `prefers-color-scheme: dark` 即显示 dark 预设，运行中切换媒体主题实时生效（Web 端 `getSystemInfoSync().hostTheme` 实测为 undefined，初始值改用 `matchMedia` 兜底）。
- **编译检查**：微信小程序 / 支付宝小程序 `cli launch --compile true` 编译成功；所有改动 `.uts` / `.uvue` 通过 `cli lsp lint` 0 诊断。
- **未覆盖（本轮未回归）**：iOS 真机（用户暂缓）、鸿蒙 / 微信 / 支付宝运行态二次复测（本轮改动集中在共享层与条件编译，Android/iOS/Web 已实测，三端仅编译通过）。

### v1.3.0 验证记录（2027-01-02）

- **Android 真机**（HONOR REP-AN00 / Android 15，1224×2700）：
  - 角标/红点：`island` 选中项角标 3、`badge:12`、单项 `badgeColor` 绿色 `NEW`、`badge:120`→`99+`、`heart` + `dot` 红点均渲染正确；`drawer` 卡片角标（5 / NEW / dot）与新增 `compass`/`video` 图标正常；`orbit` 环上角标（中心 2、`dot`、9、NEW 随环位置淡出）正常；无 badge/dot 时（其余回归场景）无额外绘制、默认视觉零回归；
  - 新增 5 图标 `music / shop / calendar / wallet / camera` 在 `spot` 上渲染正常；
  - `@reselect`：点击当前已选中项触发事件并回显「已再次点击：首页（@reselect）」（console 同时输出 `reselect key=home index=0`）；
  - `durationScale=6`：`expand` 切换在 0.9s 时截到胶囊中途帧，约 2.6s 后落终态（时长按倍率缩放、动效形状不变）；
  - 新语言：`expand&locale=ru` 标签「Чаты」正常且胶囊加宽适配。
- **iOS 模拟器**（iPhone 16 Pro / iOS 18.6）：`tabbar` 页 `safeArea=1` 时导航位于手势条上方（组件根高含 34pt 安全区）；`expand&locale=auto` 在系统语言 zh-CN 下回落中文正常。
- **Web**（uni-app x Web VDOM，Chromium / agent-browser 390×844）：`island` 角标/红点/单项角标色/新图标（wallet/camera/heart/music）渲染无报错；`locale=auto` 按浏览器语言（zh-CN）映射；`expand` 重复点击选中项显示「已再次点击：首页（@reselect）」。
- **编译检查**：微信小程序 / 支付宝小程序 `cli launch --compile true` 编译成功；全部改动 `.uts` / `.uvue` 通过 `cli lsp lint` 0 诊断。
- **未覆盖**：iOS 真机（暂缓）、鸿蒙 / 微信 / 支付宝运行态二次复测（共享层已在 Android/iOS/Web 实测，三端仅编译通过）；Android 真机底部安全区 inset 不为 0 场景未单独构造（safeArea 在 iOS 模拟器实测）。

### 性能实测（二轮终态，稳态中位数 ms/帧；`variant=<id>&auto=1200`，剔除首条预热后取末 5 条中位数）

| 款 | iOS 模拟器 | Android 模拟器 |
|---|---|---|
| 01 expand | 20.5 | 23.7 |
| 02 island | 23.0 | 19.3 |
| 03 line | 19.6 | 20.7 |
| 04 lens | 17.2 | 21.0 |
| 05 flip | 30.2 | 25.5 |
| 06 orbit | 28.8 | 20.5 |
| 07 drawer | 25.8 | 23.1 |
| 08 spot | **28.3** | 21.7 |
| 09 split | 15.9 | 21.9 |
| 10 ink | 17.5 | 20.4 |
| **均值** | **22.7** | **21.8** |

- **达标情况**：iOS 10/10 款 ≤ 40ms，均值 31.75 → **22.7**（−28.6%）；spot 83.0 → **28.3**（−66%）。Android 仍**未达「全部 ≤20ms」**（blocked）：终态均值 21.8ms，8/10 款 > 20ms（flip 25.5 最高），受限于 `swiftshader_indirect` 软件渲染与宿主负载波动。
- **真机高清化（现行默认）**：`RES_SCALE` 全局默认回调为 **1.0**（原生全分辨率，真机 GPU 有余量）；新增 `renderScale` prop 供按需降档（0.8/0.6）。Android 真机（REP-AN00 / Android 15 / 60Hz）实测 `dumpsys gfxinfo`：janky **2.13%**、p95 **12ms**、p99 19ms，动画帧间隔稳定跟住 60Hz vsync；锐度较 0.56 档提升约 4%（导航带边缘梯度能量 4.22→4.34），5 档对比证据：`docs/preview/device/sharp_compare_line.png`。
- **二轮优化**：`RES_SCALE` 0.62 → **0.56**（全局；有效像素密度 = drawDpr × RES_SCALE ≈ iOS 1.68× / Android 1.47×；同负载配对 A/B：iOS 代表性款 −15%~−19%，Android −2%~−11%；视觉 norm meanAbs ≤0.021）；spot 光锥 5→3 层 + 投影 5→3 层 + clip 合并；flip 金面渐变缓存、drawer 投影 5→3 层。尝试 `RES_SCALE=0.52` 无进一步收益且更虚，已回退。
- **负载声明**：模拟器数值随主机负载漂移（二轮会话批次内 load 14→133，一轮约 7），跨批次 Δ% 不可直接比较；采纳结论均以同会话配对 A/B 为准。
- 冷启动首次动画仍有 1–3s 级预热停顿（iOS 蒸汽模式启动期主线程/rAF 停摆，非组件可解）。
- JS 侧绘制指令开销约 0.17ms/帧，瓶颈在原生 canvas 光栅化；一轮基础优化含 `RES_SCALE` 降分辨率（像素面积 −61.5%）、渐变缓存 / 颜色 LUT、阴影层数压缩、路径重建合并、修复 arcTo 崩溃。
- 以下均为模拟器口径（真机表现随设备与负载而不同，持续验证中）；数据受宿主负载影响，仅供参考。逐项 A/B 与视觉回归见 `docs/perf-report.md` §10，问题台账见 `docs/perf-issues.md`。

**调试开关**：`uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue` L70/L71 `DEBUG_PERF` / `DEBUG_LOG`，交付状态均为 `false`；测量脚本会临时置 true 并在退出时（trap EXIT）自动复位。

**复现命令**（脚本说明见 `scripts/perf/README.md`）：

```bash
# 0) 设备/工程环境变量（不写入仓库文件）
export MX_PROJ=/path/to/motion-nav-x
export MX_IOS_UDID=<iPhone 16 Pro 模拟器 UDID>
export MX_AVD_NAME=<专用 Android AVD 名>

# 1) 安装采集脚本到工作目录（lib.sh 内部以 /tmp/mx-nav-perf 为工作根）
mkdir -p /tmp/mx-nav-perf && cp scripts/perf/*.sh scripts/perf/flock /tmp/mx-nav-perf/

# 2) 单款测量（iOS 等 onLoad+4.5s 采 10s；Android 等 onLoad+5s 采 10s）
#    单款脚本不切换 DEBUG，需自行保证测量时 DEBUG_PERF=true 并在结束后复位
source /tmp/mx-nav-perf/lib.sh; set_debug true; trap 'set_debug false' EXIT
/tmp/mx-nav-perf/ios_measure.sh expand 10 mytag
/tmp/mx-nav-perf/and_measure.sh expand 10 mytag

# 3) 全量基线（持 launch.lock 串行 10 款，脚本自带 DEBUG 开关与 trap 复位）
/tmp/mx-nav-perf/ios_baseline.sh
/tmp/mx-nav-perf/and_baseline.sh
```

设备约定：iOS 通过环境变量 `MX_IOS_UDID` 指定 iPhone 16 Pro 模拟器；Android 通过 `MX_AVD_NAME` 指定专用 AVD（serial 由脚本按 AVD 名自动识别）。

## Tabbar 切换演示页

`pages/tabbar/index` 是「点击底部导航切换上方内容界面」的完整示例（首页列表 / 发现宫格 / 消息会话 / 收藏空态 / 我的资料卡，5 屏结构不同），入口在总览页顶部「Tabbar 切换演示」卡片。支持页面参数 `variant` / `theme=<JSON>` / `preset=dark|brand|auto` / `active=<key>` / `auto=<ms>`（调试用自动轮播）/ `safeArea=1`（由组件安全区 prop 接管底部留白）。

- 运行：`cli launch app-android --project <工程路径> --pagePath pages/tabbar/index`（iOS 同理 `--iosTarget simulator --deviceId <UDID>`）
- 实测与证据截图：[docs/tabbar-demo.md](docs/tabbar-demo.md)、`docs/preview/tabbar-demo/`

## 已知偏差与限制（如实说明）

- **图标为手绘矢量**：20 枚内置图标按统一规范归一化后手绘（home / discover / message / bookmark / person / search / cart / category / notice / setting / play / star / heart / video / music / shop / compass / calendar / wallet / camera）；个别图标轮廓存在 ~1–3px 级适配差异（如 home 略矮、message 尾巴略长、person 头略大）；05/07 的 bookmark 带顶部短横线，01/04/09/10 不带（按各款分别适配）。
- **05 翻面** 用 canvas `scaleY` 压缩模拟 rotateX 180°，没有真实三维透视；实现了「压扁成横条再展开换面」的动效。
- **04 的模糊** 在 iOS 由原生 `backdrop-filter` 层实现（Android 无真模糊，用 canvas 半透明玻璃底），展台背景的斜向光带用两个旋转半透明 view 模拟（视频原背景是更复杂的渐变光带）；透镜高光/厚度用径向+线性渐变叠层模拟。
- **03 线尾残波、08 光锥弥散晕、10 墨滴颈部** 为近似模型：10 的颈部由沿连线重叠的圆链拼出（平滑收腰，但非 SDF/metaball 融合）；达到预期观感。
- **性能**：见上方「性能实测」表——模拟器口径二轮终态 iOS 15.9–30.2ms/帧（均值 22.7）、Android 19.3–25.5ms/帧（均值 21.8，≤20ms 目标 blocked，软件渲染所致）；**Android 真机**（REP-AN00）动画帧间隔 15.8–16.6ms 全部跟住 60Hz vsync、janky 2.13%（高清默认 RES_SCALE=1.0）。冷启动首次动画有 1–3s 预热停顿。**Web**（Chromium/Safari）、**微信小程序**、**支付宝小程序**、**鸿蒙**（2in1 模拟器）已适配验证（10 款静止态 + 真实点击 + 场景页 / tabbar + 主题 / 多语言/重排）；iOS 与鸿蒙真机/手机形态未验证（详见 `docs/platform-adaptation.md`）。
- **图标**：内置 20 枚手绘矢量图标（含 `search / cart / category / notice / setting / play / star / heart / video / music / shop / compass / calendar / wallet / camera`）；`iconText` 字符/emoji 图标按状态色 fillText 绘制（emoji 彩色字形不受状态色控制；Android 原生 canvas 实测部分 emoji 如 ⭐ 不渲染，推荐单色字符如 ★ ♥ ♪）；`iconImage` 图片图标暂不支持。
- **角标**：`items[].badge` 文本宽度按字符估算（不依赖 `measureText`），数字 >99 显示 `99+`、<=0 不显示；红点与角标位于图标右上角（随图标尺寸缩放，可用 `badgeColor` 主题 token 或单项 `badgeColor` 改色）；orbit 环上靠近边缘的图标角标会随图标一起淡出；未设置 badge/dot 时零绘制开销、默认视觉零回归。
- **`locale="auto"`**：系统语言在组件初始化 / `locale` 变化时读取；运行期切换系统语言不会自动刷新（可配合页面 `onShow` 更新 `locale` 触发）。
- **01 expand 长标签**：胶囊宽度按字符类别估算文案宽度（不依赖各端表现不一致的 `measureText`）自动加宽（不超出条体右缘），超限时先缩字号（下限 0.72×）再截断加 `…`；右侧槽位位移与命中中心同步按实际胶囊宽换算。
- **Canvas 自绘**：文字与图标无读屏语义（可用 `reducedMotion` 提供减弱动效）；默认主题 = 各款现状配色（零回归），可通过 `theme` / `preset` / `items` 覆盖换色（见「主题与自定义」）；标签字体默认 `sans-serif` 中文回退，可用 `fontFamily` 变更但需双端复测居中。
- 固定 5 项布局（槽位表按 5 项实测）；`items` 少于/多于 5 项会按首尾槽位均分槽位，但 02/05/06/07/09/10 的装饰几何按 5 项设计，建议只传 5 项。
- 01 的「胶囊右侧槽位右移」与 06 的「环形槽位」各自覆盖了点击命中中心（`nav-registry.uts` → `getNavHitCenters`），其余款直接用槽位中心。

## 目录结构

```
uni_modules/dange-mx-bottom-nav/    # ★发布主体（插件 ID = 目录名）
  package.json             插件元信息（dcloudext / uni_modules.platforms，合法 JSON）
  readme.md / changelog.md / license.md
  components/mx-bottom-nav/
  mx-bottom-nav.uvue        组件宿主：尺寸/dpr/缩放、rAF 动画、点击命中、v-model、04 的毛玻璃底
  nav-types.uts             MXNavItem / MXNavVariantSpec / MXNavFrame 类型与默认 5 项
  nav-math.uts              缓动/弹簧/颜色/圆角路径等纯函数
  nav-icons.uts             20 枚内置矢量图标 + iconText 字符图标绘制（+ 02/07 用的 bookmark 带横线版本）
  nav-badges.uts            角标 / 红点绘制（badge / dot / 单项 badgeColor）
  nav-registry.uts          10 款注册表（spec / draw 分发 / 点击命中中心）
  variants/nav-*.uts        01–10 各款确定性绘制函数（只依赖 MXNavFrame）
pages/index/index.uvue      10 款展台页（单款聚焦 / 自动轮播 / 懒挂载总览）
docs/preview/               视觉核对图、动画截帧拼图、总览截图
```
