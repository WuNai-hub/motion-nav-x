# MX Bottom Nav（作者：蛋哥 / dange） · uni-app x 蒸汽模式自绘底部导航

> 插件 ID：`dange-mx-bottom-nav`｜仓库：`github:WuNai-hub/motion-nav-x`｜协议：MIT｜价格：免费（0.00 元）｜插件市场：https://ext.dcloud.net.cn/plugin?id=32308

## 简介

MX Bottom Nav 是一款面向 **uni-app x（蒸汽模式）** 的底部导航组件：全部用 `<canvas>` 2D 上下文自绘（圆角路径、贝塞尔、径向/线性渐变、镂空、矩阵变换），**不依赖图片 / SVG / CSS 滤镜 / 关键帧动画**，零三方依赖。

- 10 款动效 variant：expand / island / line / lens / flip / orbit / drawer / spot / split / ink
- 支持 `v-model` 双向绑定与 `change` 事件
- `motion` 开关可关闭切换动画；`paused` 可在滚动时冻结实例动画
- **主题化**：`theme`（18 个可选 token）+ `preset`（light / dark / brand）+ `items` 单项颜色/图标尺寸覆盖
- **多语言**：`locale` prop 内置 zh-Hans / zh-Hant / en / ja / ko 默认标签（未传 `items` 时生效）
- 根宽 100%，按逻辑画布等比缩放，背景透明（装饰缺口真实透出页面内容）

### 致谢

视觉风格与交互灵感来自 [@xiaxia-motion（夏夏的AI灵感）](https://github.com/xiaxia-motion/xiaxia-motion-library) 的《10种底部导航UI》（第 37 期，MIT License）。本插件为 uni-app x（蒸汽模式）平台的独立实现，感谢作者的开放分享。

## 平台兼容性

| 平台 | 支持情况 | 说明 |
|---|---|---|
| uni-app x · App iOS | ✅ 已验证（模拟器口径；真机适配持续验证中） | HBuilderX 5.39 / iOS 18.6 模拟器（iPhone 16 Pro） |
| uni-app x · App Android | ✅ 已验证（模拟器 + 真机） | Android 14 AVD；真机 HONOR REP-AN00 / Android 15（10 款静止态 / 动画 / 点击 / gfxinfo） |
| uni-app x · Web（Chrome / Safari） | ✅ 已验证 | uni-app x Web（VDOM）；10 款静止态 + 真实点击 + 场景页 / tabbar + 主题 / 多语言 |
| uni-app x · 微信小程序 | ✅ 已验证 | 微信开发者工具 2.02 / 基础库 3.18.1；10 款静止态 + 场景页真实点击 + tabbar + `locale` |
| uni-app x · 支付宝小程序 | ✅ 已验证 | Mini Program Studio 3.11.0 / 基础库 2.10.36；10 款静止态 + 场景页 / tabbar 真实点击 + 多语言 / 主题 |
| uni-app x · 鸿蒙 HarmonyOS | ✅ 已验证 | DevEco Studio 26.0.1 / HarmonyOS 6.0.0（API 20）2in1 模拟器；10 款静止态 + 场景页 / tabbar 真实点击 + 主题 / 多语言 |
| 旧版 uni-app（vue/nvue） | 不支持 | 本插件仅面向 uni-app x |

> 详情页应显著位置写明「仅 uni-app x / 蒸汽模式可用」，避免老 uni-app 用户误用。
> 完整验证记录见仓库 `docs/platform-adaptation.md`；真机表现随设备与负载不同，适配持续验证中。

## 效果预览

> 插件包内不含素材二进制；发布用高清素材（封面 / 10 款截图 / 切换动图）见仓库 `docs/marketplace/assets/`，
> 规格与清单见 `docs/marketplace/assets-manifest.md` 与 `docs/marketplace/assets-checklist.md`。

- 封面图：`docs/marketplace/assets/cover_hd.jpg`
- 10 款静态截图：`docs/marketplace/assets/shot_01_expand.png` … `shot_10_ink.png`
- 切换动画 GIF / MP4：`docs/marketplace/assets/anim_{island,split,ink}_hd.{gif,mp4}`

## 安装

### 方式一：HBuilderX 导入（推荐）

1. 在插件市场搜索 `MX Bottom Nav` 并安装到工程 `uni_modules/`；或
2. 下载插件包解压后，把 `uni_modules/dange-mx-bottom-nav/` 整体拷贝到工程的 `uni_modules/` 下。

### 方式二：手动拷贝

将插件目录复制到工程的 `uni_modules/dange-mx-bottom-nav/` 下即可。

> 插件目录内**不应包含** `manifest.json / pages.json / App.vue(App.uvue) / main.js(main.ts) / uni.scss` 等工程壳文件。

## 快速上手

```vue
<template>
  <mx-bottom-nav variant="island" v-model="active" @change="onChange" />
</template>

<script setup lang="uts">
  // easycom 自动识别 mx-bottom-nav；也可显式导入：
  import MxBottomNav from '@/uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue'

  const active = ref('home')
  const onChange = (key: string, index: number) => {
    console.log(key, index)
  }
</script>
```

建议使用宽度容器包裹（组件自适应容器宽度）；可用 `motion=false` 关闭动画。

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `variant` | string | `'expand'` | 款型 id，见下方速览表 |
| `items` | `MXNavItem[]` | 首页/发现/消息/收藏/我的 | 每项 `{ key, label, icon }`，`icon` 取 `home / discover / message / bookmark / person`；固定 5 项布局。可选覆盖字段见下 |
| `locale` | string | `''` | 未传 `items` 时生效：内置默认标签语言 `zh-Hans` / `zh-Hant` / `en` / `ja` / `ko`；传自定义 `items` 时以 `items` 为准 |
| `modelValue` | string | `''` | 当前选中项的 `key`，配合 `v-model` |
| `motion` | boolean | `true` | 关闭后切换直接落到终态（无动画） |
| `paused` | boolean | `false` | 暂停本实例动画（滚动/离屏冻结，恢复后续播） |
| `renderScale` | number \| null | `null` | 渲染分辨率系数（默认 1.0=原生 dpr，高清优先）；低档设备传 0.8 / 0.6 降负载 |
| `theme` | `MXNavTheme \| null` | `null` | 主题覆盖对象，18 个可选 token；`null` = 各款内置默认（零回归） |
| `preset` | string | `'light'` | 内置预设：`light`（= 现状默认）/ `dark` / `brand`；不跟随系统暗色 |

`items` 单项可选覆盖字段（均为可选，向后兼容）：

| 字段 | 类型 | 说明 |
|---|---|---|
| `color` | string \| null | 该项未选中主色（语义随款：多数款为图标色，drawer 为卡片底色） |
| `activeColor` | string \| null | 该项选中主色（胶囊/岛/圆/磁贴/卡片等） |
| `labelColor` | string \| null | 该项标签色 |
| `iconSize` | number \| null | 该项图标基础边长（逻辑 px） |

> 单项覆盖按款生效范围不同（以代码实现为准）：expand/line/lens 支持 `color`+`activeColor`；island/orbit 另支持 `labelColor`；flip/drawer 支持全部四项；spot 支持 `labelColor`；split/ink 暂未接入单项覆盖。

## Events

| 事件 | 参数 | 说明 |
|---|---|---|
| `update:modelValue` | `(key: string)` | 选中项变化（配合 `v-model`） |
| `change` | `(key: string, index: number)` | 选中项变化（仅用户点击触发；程序化改 `v-model` 只播动画不再抛事件） |

## 10 款 variant 速览

| # | 名称 | variant | 逻辑画布 | 时长(ms) | 效果要点 |
|---|---|---|---|---|---|
| 01 | 伸缩标签 | `expand` | 960×236 | 440 | 选中项展开为深色胶囊，滑动拉伸过冲 |
| 02 | 浮岛让位 | `island` | 960×318 | 480 | 浮岛 + 真镂空 U 形缺口，落位回弹扩散光环 |
| 03 | 弹线落点 | `line` | 960×286 | 660 | 红线隆起钟形、红点齐飞压扁回弹 |
| 04 | 磨砂透镜 | `lens` | 960×242 | 470 | iOS/Web 原生 backdrop-filter 真模糊（Android 回退半透明玻璃底） |
| 05 | 翻面选中 | `flip` | 960×292 | 420 | 键帽磁贴绕水平轴 180° 翻面 |
| 06 | 环轨居中 | `orbit` | 960×276 | 430 | 中央方块固定，图标传送带式经过 |
| 07 | 抽屉书签 | `drawer` | 960×380 | 280 | 马卡龙书签升起/回落交错 |
| 08 | 聚光追踪 | `spot` | 960×266 | 470 | 灯条 + 梯形光锥随选中滑动 |
| 09 | 双岛开合 | `split` | 960×262 | 340 | 蓝圆抛物线跳跃 + 白色胶囊开合重排 |
| 10 | 墨滴相连 | `ink` | 960×244 | 360 | 墨滴两瓣收腰、拖尾吸收 |

使用场景与选型细节见仓库文档 `docs/scenarios-and-extensibility.md`。

## 主题与自定义

合并优先级：**款内置默认 < `preset` < `theme` < `items` 单项覆盖**。不传 `theme`/`preset` 时逐像素等于各款现状配色（零回归）。

`theme` token（18 个，全部可选）：

| token | 类型 | 说明 |
|---|---|---|
| `activeColor` / `inactiveColor` | string | 选中 / 未选中主色 |
| `barColor` | string | 条体主色（单色处理） |
| `barColorFrom` / `barColorTo` | string | 条体渐变起止（成对提供时优先于 `barColor`） |
| `labelColor` / `labelActiveColor` | string | 未选中 / 选中标签色 |
| `fontSize` / `fontWeight` / `fontFamily` | number / number\|string / string | 标签字号、字重、字体族 |
| `iconSize` / `iconStrokeWidth` | number | 图标基础边长 / 描边宽（逻辑 px） |
| `indicatorColor` | string | 指示器色（线/点/灯条/光环等） |
| `radius` | number | 主容器圆角 |
| `paddingX` / `paddingY` | number | 横向 / 纵向内边距（默认 0） |
| `heightScale` | number | 整体绘制高度等比缩放（默认 1.0，不单独拉伸圆形） |
| `shadowIntensity` | number | 投影强度系数（0 = 关闭，1 = 现状） |

`preset`：`light`（空覆盖 = 现状）/ `dark`（深色系示例）/ `brand`（品牌蓝示例）。`theme` 字段优先于 preset。

```vue
<!-- 示例：dark 预设 -->
<mx-bottom-nav variant="orbit" preset="dark" v-model="active" />

<!-- 示例：自定义颜色 + 字号字重 + 图标尺寸 -->
<mx-bottom-nav variant="expand" v-model="active"
  :theme="{ activeColor: '#8b5cf6', inactiveColor: '#6b7280', labelColor: '#1f2937',
            fontSize: 30, fontWeight: '600', iconSize: 44 }" />

<!-- 示例：渐变异色条 + 高度缩放 -->
<mx-bottom-nav variant="island" v-model="active"
  :theme="{ barColorFrom: '#1c1c22', barColorTo: '#2d2d38', heightScale: 1.05 }" />

<!-- 示例：单项覆盖（选中色） -->
<mx-bottom-nav variant="expand" v-model="active"
  :items="[{ key: 'home', label: '首页', icon: 'home', activeColor: '#e11d48' }, ...]" />
```

> 主题解析发生在 props 变更时（每帧只读已解析主题），默认路径保持原有缓存快路径。UTS 对 props 深度 watch 支持有限，更新 `theme` 时建议**整体替换对象**。
> 示例工程单款展台支持 `?theme=<JSON>&preset=dark|brand&items=<JSON>` 在线调试。

## 已知限制

- **固定 5 项布局**：`items` 非 5 项时槽位均分，但 02/05/06/07/09/10 的装饰几何按 5 项设计，建议只传 5 项。
- 图标为手绘矢量，细节比例按各款做了适配（~1–3px 级差异）。
- 04 的真模糊仅 iOS/Web（`backdrop-filter`）；Android 与小程序为 canvas 半透明玻璃底，且毛玻璃层不随 `paddingX/Y` 变化。
- 小程序端（微信 / 支付宝）依赖 `uni.createCanvasContextAsync` + `getBoundingClientRectAsync` 异步测量；支付宝 `navigateTo` 转场后首次绘制有延时补绘兜底。
- 03 残波、08 光锥晕、10 墨滴颈部为近似模型；自定义派生渐变（由单色 `barColor` 推导）为近似实现。
- 性能数据来自**模拟器**口径（二轮终态 iOS 均值约 22.7ms/帧、Android 约 21.8ms/帧，Android 未达「全部 ≤20ms」目标）；真机表现随设备与负载不同，适配持续验证中。冷启动首次动画有 1–3s 预热停顿。
- Canvas 自绘内容无读屏语义。

## 许可证

本插件采用 **MIT 许可证**，版权归 **蛋哥（dange）** 所有，详见仓库根目录 `LICENSE` 与本目录 `license.md`。
（`plugin-skeleton/LICENSE-Apache-2.0.txt` 为未采用的备用候选，仅留档。）

## 交流与支持

- 问题反馈：`https://github.com/WuNai-hub/motion-nav-x/issues`
- 作者：蛋哥（`dange`）

## 更新记录

见 [changelog.md](./changelog.md)。
