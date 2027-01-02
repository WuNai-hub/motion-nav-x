# motion-nav-x · 使用场景与可扩展性设计

> 对象：`motion-nav-x`（uni-app x 蒸汽模式，`<canvas>` 2D 自绘底部导航，10 款 variant）
> 范围：第一、二部分为**只读分析 + 设计**；**第三部分为 v1 实施状态回填（2026-12-28）**。本文档不改动任何源码/页面/README/LICENSE/package.json，不提交 git。
> 方法：结论均来自实际代码，引用格式 `文件:行`。行号为撰写时快照，组件后续迭代（尺寸门控、resize 重排等）会使其漂移；**一律以代码现状为准**，行号仅用于快速定位。
> 关联文档：`README.md`（集成与验证）、`docs/perf-report.md` / `docs/perf-issues.md`（性能）、`docs/plugin-publish-checklist.md`（开源上架）。

---

## 第一部分 · 10 款底部导航的使用场景

### 1.0 通用：作为 tabbar 接入页面切换的标准用法

组件是「内容无关的自绘导航」，本身不管页面路由。10 款共用同一套接法（宿主事件见 `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue` L54 `defineEmits(['update:modelValue','change'])`，点击时同时回写并抛事件 L469-472）：

- `v-model` 绑定激活项的 `key`（`modelValue` 为空/不匹配时回落到第 0 项，L143-148）；
- `@change(key, index)` 里做页面/内容切换；**注意 `change` 只在用户点击时触发**，程序化改 `v-model` 走的是 `watch(modelValue)`（L493-498）只播动画、不再抛事件；
- `motion` 交给容器编排：纯点选切页时通常保持 `true`；当容器自己也要做转场/滚动跟随时，切页瞬间置 `false`（组件直接落终态，L384-390），转场结束后再置回，避免「导航动画 + 页面动画」两套并行动画互相打架；
- 滚动列表里有多实例时，用 `:paused="scrolling"` 冻结动画（L48-51、L404-418；展台页已在 `pages/index/index.uvue` L32 使用）；
- `pages.json` 的原生 `tabBar` 无法承载 `<canvas>` 自定义组件，实践上是「自定义 tabbar」：底部固定本组件，上方内容区按 `key` 切换（路由或 `v-if` 均可）。

**最小示例（10 款通用，仅换 `variant`）：**

```vue
<template>
  <view class="page">
    <view class="content">{{ tabs[activeIndex].label }}</view>
    <!-- items 不传则用默认 5 项（首页/发现/消息/收藏/我的，nav-types.uts L64-70） -->
    <mx-bottom-nav variant="island" v-model="active" :items="tabs" @change="onTabChange" />
  </view>
</template>

<script setup lang="uts">
  import MxBottomNav from '@/uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue'
  import { MXNavItem } from '@/uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/nav-types.uts'

  const tabs: MXNavItem[] = [
    { key: 'home', label: '首页', icon: 'home' },
    { key: 'discover', label: '发现', icon: 'discover' }
  ]
  const active = ref('home')
  const activeIndex = ref(0)
  const onTabChange = (key: string, index: number): void => {
    activeIndex.value = index        // 页面/内容切换
  }
</script>
```

**容器编排 motion 的示例（切页转场期间停掉组件动画）：**

```vue
<template>
  <mx-bottom-nav v-model="active" :motion="!switching" :paused="scrolling" @change="onTabChange" />
</template>

<script setup lang="uts">
  const switching = ref(false)      // 页面转场中：导航先落终态，转场完再交还动画
  const onTabChange = (key: string, index: number): void => {
    switching.value = true
    switchContent(key).then(() => { switching.value = false })
  }
</script>
```

其余通用约束（影响全部 10 款的选型）：

- **固定 5 项**是设计前提：槽位表按 5 项实测，非 5 项由 `resolveSlots` 按首尾槽位均分（`nav-math.uts` L111-136），但 02/05/06/07/09/10 的装饰几何按 5 项绘制，官方明确「建议只传 5 项」（`README.md` L143）。
- 组件背景透明，只画本体；02 的 U 形缺口、09 的岛间缝隙会**真实透出下层页面内容**（`README.md` L62），页面底色/背景必须与该款风格协调。
- 根宽 100%，高度 = `spec.height × (实测根宽 / 960)`（L203-217），宽度由父容器决定；命中区域只在条的纵向范围内（L447）。
- `hitTop/hitBottom` 与槽位中心是点击命中的唯一依据；01（胶囊右移）和 06（环形排布）在 `nav-registry.uts` L205-233 有特判，改几何时必须同步。

---

### 1.1 01 expand · 伸缩标签

- **视觉/动效**：白渐变圆角条上，选中项展开成深灰胶囊（白图标+白标签），切换时胶囊滑动、宽度过冲回弹，右侧槽位整体右移（`nav-expand.uts` L50 `EXPAND_SHIFT=124`、L179-203）。
- **推荐场景**：阅读/资讯/效率工具的 5 个主频道；浅色、克制、偏「iOS 原生」的品牌调性。
- **切换行为与注意点**：胶囊滑行动画 440ms；旧标签 0–60ms 淡出变灰、新标签 180–260ms 淡入（L190-191）；图标是否变白由「是否进入胶囊 24px 范围」决定（L214），不是按选中态突变。标签被 clip 在胶囊内（L250-252），**长标签会裁切**；胶囊宽固定 226（L39），不适合文字很长的语种。
- **不推荐/慎用**：深色页面（白条白胶囊为浅色系设计）；超过 5 项；需要标签常驻（只有选中项有标签）；对切换跟手性要求极高、不能容忍 440ms 行程的高频操作场景。
- **真实 App 用例**：阅读类 App 的「书架/发现/消息/收藏/我的」章节切换——白底深色胶囊与阅读类产品的克制感一致，选中项标签外露帮助定位。
- **接入要点**：`motion=false` 时胶囊直接落终态（L384-390）；非 5 项时右侧槽位右移逻辑仍成立但视觉未验证。

### 1.2 02 island · 浮岛让位

- **视觉/动效**：深墨绿玻璃条上有真镂空 U 形缺口，薄荷绿浮岛浮在选中槽位上方；飞行时岛上浮约 36px 滑行、落位回弹并扩散光环，缺口内的其他图标被压暗成「幽灵」（`nav-island.uts` L364-373、L482-494、L416-424）。
- **推荐场景**：深色/年轻化内容社区、音乐/视频/潮流类 App；薄荷绿 + 深墨绿的清新品牌调性（配色高度风格化，是最典型的「想要品牌换色」款式，见第二部分）。
- **切换行为与注意点**：总时长 480ms（含回弹），行程时长随跨越格数 300–345ms（L352）；前半程岛内携带来源图标、过半程瞬间换成目标图标（L386）；标签固定在槽位中心不跟岛走（L457-480）。缺口是真镂空，**页面背景会直接透进导航条**（L416-424 的 destination-out 也作用在条面上），背景杂乱会破坏观感。
- **不推荐/慎用**：浅色/花哨背景；超过 5 项（槽位等距 141 按 5 项实测，L120）；需要标签常驻；对「选中色跟随品牌」强需求的场景（薄荷绿是风格核心，硬编码于 L49-52、L307-311）。
- **真实 App 用例**：音乐/播客类 App 的「首页/发现/消息/收藏/我的」——深色界面 + 薄荷绿岛屿的组合与流媒体夜间模式天然契合，选中标签（如「首页」）帮助确认位置。
- **接入要点**：浮岛缺口透出下层内容，建议导航下方垫纯色/渐变背景；选中槽在首/尾时缺口碗口收窄（L162-166），点击命中区较大（hitTop 14，L123）。

### 1.3 03 line · 弹线落点

- **视觉/动效**：白色大圆角卡片上，红色细线横贯，选中图标变红上移、下方显示红标签；红点沿进度飞行、冲过目标再拉回、压扁融入红线并回弹，线尾残波衰减（`nav-line.uts` L326-353、L132-154、L146-151）。
- **推荐场景**：红白活力配色的电商/短视频/年轻社交/App 启动页式导航；「线」元素适合强调「路径/进度/连续浏览」的产品叙事。
- **切换行为与注意点**：**时长 660ms，是 10 款中最慢的**（L61），频繁连续切换时每次都以旧目标为起点重排（宿主 L366-376），节奏偏「仪式感」；线鼓包/残波是近似模型（`README.md` L140）；标签仅选中项显示（L392-410）。
- **不推荐/慎用**：需要快速连点切换的高频工具；超过 5 项；极简黑白风格（红色是视觉核心）；对动效时长敏感的场景（建议配合 `motion=false` 或裁剪时长 token）。
- **真实 App 用例**：阅读类 App 的章节切换——红线像「进度轴」，红点落点像书签，与阅读进度隐喻一致；红标签在白色卡片上足够醒目。
- **接入要点**：卡片为浅色（`#ffffff→#f8f8f9`，L103-105），放在深色/彩色背景上会有明显边界；命中区高 286（含卡片上下留白）。

### 1.4 04 lens · 磨砂透镜

- **视觉/动效**：蓝色玻璃胶囊条（iOS/Web 由原生 `backdrop-filter` 真模糊，Android 退化为 canvas 半透明底），白色光泽透镜在槽位间滑行、横向压扁再拉伸过冲，扫过的图标变深藏青并放大 1.4×（`nav-lens.uts` L289-303、L311-337、L93-98）。
- **推荐场景**：追求高级感的效率/天气/音乐/系统工具；深色或渐变背景上的「玻璃拟态」风格品牌。
- **切换行为与注意点**：透镜行程 330ms + 过冲回稳（L289-303）；扫过即变色放大（按距离 k，L312-316）；**Android 无真模糊**（`README.md` L84；原生毛玻璃 view 在 Android 蒸汽模式会盖住 canvas，故关闭原生层改画半透明底，L93-98），跨端一致性需真机核对；无标签。
- **不推荐/慎用**：Android-only 产品（核心卖点打折）；纯色/低对比背景（玻璃与透出的背景都依赖层次）；需要文字标签的场景。
- **真实 App 用例**：天气/效率类 App 的主导航——玻璃透镜 + 白色高光与「晴澈、专业」的产品气质一致，深色渐变背景正好给模糊层提供内容。
- **接入要点**：必须给导航下方铺有内容的背景（展台的斜向光带就是为此，`pages/index/index.uvue` L163-167）；原生毛玻璃层只在 `#ifdef APP-IOS || WEB` 生效（L96-98）。

### 1.5 05 flip · 翻面选中

- **视觉/动效**：米白外壳 + 深棕托盘里插 5 块键帽磁贴，选中块金色渐变带标签；新旧两块绕水平轴「翻面」180°（scaleY 压扁成横条再展开换面），随后轻微凸起回弹（`nav-flip.uts` L253-277、L171-191）。
- **推荐场景**：拟物/高端调性：奢侈品、汽车、高端会员、精品电商；米色 + 金色的「实体质感」品牌。
- **切换行为与注意点**：翻面 215ms + 落定回弹（L53、L273-275）；**不是真实 3D**（`README.md` L138，scaleY 模拟）；金色/米色/托盘深棕全部硬编码（L49-51、L135、L174-178、L83-86），是最需要主题化的款式之一；标签只在选中面显示。
- **不推荐/慎用**：扁平/年轻活泼风格；需要真实透视 3D 的场景；深色页面（浅色系设计）；超过 5 项（磁贴几何按 5 项）。
- **真实 App 用例**：高端会员/奢侈品牌 App 的频道切换——「翻牌」动作有仪式感，金色选中块像实体会员卡，与高端品牌调性一致。
- **接入要点**：磁贴宽 149 固定（L37），5 项正好铺满托盘；`slots` 为 5 项实测（L58）。

### 1.6 06 orbit · 环轨居中

- **视觉/动效**：深紫黑外壳内，中央薰衣草方块固定不动，5 个图标按环形偏移排布，像传送带一样依次经过中央方块（跨 2 格连滑 2 格），方块内并排双图标、标签交叉淡出，下方圆点胶囊随动（`nav-orbit.uts` L310-316、L195-202、L348-362、L365-378）。
- **推荐场景**：潮玩/二次元/年轻化内容社区、创作工具；深色 + 薰衣草紫的「夜间创作」气质。
- **切换行为与注意点**：**环形逻辑硬编码 5 项**（`wrapOffset` 取模 5，L205-210；点击命中也只特判 5 项，`nav-registry.uts` L214-231），非 5 项会出现视觉错乱；标签只在图标接近中心时淡入（L356-361），**没有常驻标签**；单次切换最多滑 4 格（430ms）。
- **不推荐/慎用**：3–4 项（布局与命中均未定义）；工具/效率类（无标签、动效偏玩乐）；需要明确「当前页」文字确认的场景。
- **真实 App 用例**：潮玩/二次元内容社区的「首页/发现/消息/收藏/我的」——传送带式切换强化「逛」的感觉，中央方块像展示台，深色紫调贴合社区夜间氛围。
- **接入要点**：圆点指示器在条下方（DOT_Y，L49），需要预留高度 276；换主题时薰衣草紫（COLOR_TILE_ICON 系，L57-61）是风格核心。

### 1.7 07 drawer · 抽屉书签

- **视觉/动效**：5 张马卡龙色书签卡插在奶白抽屉里，选中卡升起显示标签，旧卡同步等速回落、交错而过；抽屉正面与把手盖住卡片下半部（`nav-drawer.uts` L366-386、L343-347）。
- **推荐场景**：文艺/手账/阅读/女性向/生活方式类 App；浅色调、纸质触感、温和友好的品牌。
- **切换行为与注意点**：28ms 起步、212ms 交错（L60-61），**10 款中最快（280ms）**；卡片颜色按索引取 5 色调色板（L56-58），标签淡入取决于卡升到高位（L343-347）；把手固定居中（L48-51）；非选中卡无标签。
- **不推荐/慎用**：商务/深色主题（浅色系设计）；需要「图标 + 标签同显」的导航；超过 5 项（调色板按 index%5 循环，L126/L181-190）。
- **真实 App 用例**：手账/阅读类 App 的「章节/分类」切换——书签升起像翻开的便签，马卡龙色与手账纸张气质一致；若卡片色支持按项覆盖（见第二部分），可映射为不同笔记本的颜色。
- **接入要点**：视觉重心在卡片上部，建议上方留白（展台 padTop 86，`pages/index/index.uvue` L104）；卡片底部被抽屉遮住是设计意图，不要把重要信息放在低位卡下半部。

### 1.8 08 spot · 聚光追踪

- **视觉/动效**：深色条顶部一条发光灯条，梯形光锥随选中滑动并拉长/收窄，扫过的图标依次变白放大 1.16× 上移，标签淡入淡出（`nav-spot.uts` L313-321、L340-347、L229-252）。
- **推荐场景**：影音/直播/夜间模式/科技感产品；深色界面 + 舞台灯光隐喻。
- **切换行为与注意点**：行程 270ms + 灯条过冲收窄（L313-321）；光锥弥散晕为多层叠渐变近似模型（L96-99、L229-252；`README.md` L140）；**iOS 模拟器帧耗时 83ms，是唯一超 40ms 线的款**（`README.md` L106），低端机/性能敏感场景慎用；灯条最上层骑在条顶边（L371-372）。
- **不推荐/慎用**：浅色主题；对帧率极敏感的长列表页；需要标签常驻。
- **真实 App 用例**：视频/直播类 App 的底部频道切换——「聚光灯扫过」与舞台/放映的产品叙事一致，深色条在视频内容上不抢眼。
- **接入要点**：灯条外发光超出条体上沿（灯条中心逻辑 y≈39.5，L34-35），导航容器顶部需留 ~40px 视觉空间；换色时灯条核心/光锥紫（L43-45、L152-155、L183-185）需一起考虑。

### 1.9 09 split · 双岛开合

- **视觉/动效**：白色双胶囊岛被一颗蓝色圆球沿抛物线「跳」向新槽位切开，圆球飞行中水平拉伸、垂直压扁，途中携带的图标绕竖轴翻转（旧→新），两侧白岛内缘跟随蓝圆留缝（`nav-split.uts` L182-211、L237-256）。
- **推荐场景**：效率/工具/金融/商务类 App；白 + 商务蓝的清爽专业感。
- **切换行为与注意点**：纯图标导航（`LABEL_NONE`，L35），**无标签**；白岛会被蓝圆真实切开（两条独立圆角矩形 + 缝隙），缝隙透出下层背景；蓝圆覆盖的图标隐藏、「带走」的逻辑较复杂（L213-220、L237-250），自定义图标时需保持相同遮挡规则。
- **不推荐/慎用**：深色背景（白岛设计）；需要文字标签；超过 5 项（EDGE_PAD/单侧最小宽度按 5 项布局推导，L28-29、L190-211）。
- **真实 App 用例**：银行/效率工具类 App 的 5 大功能入口——蓝色圆球像「被选中的印章」，白岛开合给出明确的瓜分感，适合功能并列、无需文字的工具导航。
- **接入要点**：蓝圆直径 153（CIRCLE_R 76.5，L29）与白岛高 150 相当，命中区 hitTop 40 起（L49）；飞行时间是 340ms。

### 1.10 10 ink · 墨滴相连

- **视觉/动效**：白色胶囊条上，黑色墨圆切换时拉成头瓣 + 收腰颈部 + 尾瓣的墨滴，头瓣先行、尾瓣滞后，拖尾被主圆吸收；被墨覆盖的图标依次变白放大上移（`nav-ink.uts` L222-255、L143-160、L281-295）。
- **推荐场景**：极简/东方美学/文创/茶文化/出版阅读类 App；黑白墨色 + 留白。
- **切换行为与注意点**：时长按跨越格数计算（每步约 36ms，L40、L215-217）；颈部由重叠圆链拼出（近似，非 metaball，`README.md` L140）；标签无；墨色竖向渐变硬编码（L125-128）；飞行中尾瓣存在「原地膨出再收缩」的起步阶段（L244-248）。
- **不推荐/慎用**：深色背景（白条 + 黑墨为高对比浅色设计）；需要标签；对「流动的液体」真实性要求极高的品牌（当前是风格化近似）。
- **真实 App 用例**：阅读/文创类 App 的章节切换——墨滴相连像毛笔在纸面上行走，与出版/书写的东方美学一致；被墨「染黑」的图标变白形成记忆点。
- **接入要点**：墨圆直径 130（INK_R 65，L32），高 244；「被覆盖即变白」的判定在 `inkCoverAt`（L165-195），自定义图标若改变中心高度需同步该判定。

### 1.11 横向对比速览

| # | variant | 时长 | 标签 | 深浅 | 强项 | 主要约束 |
|---|---|---|---|---|---|---|
| 01 | expand | 440 | 选中 | 浅 | 经典胶囊、信息明确 | 长标签裁切 |
| 02 | island | 480 | 选中 | 深 | 记忆点强、年轻 | 依赖深色/干净背景 |
| 03 | line | 660 | 选中 | 浅 | 进度隐喻 | 最慢、红发风格 |
| 04 | lens | 470 | 无 | 深/玻璃 | 高级感 | Android 无真模糊 |
| 05 | flip | 420 | 选中 | 浅/金 | 拟物仪式 | 非真 3D、浅色系 |
| 06 | orbit | 430 | 中央 | 深 | 传送带趣味 | 硬编码 5 项、无常驻标签 |
| 07 | drawer | 280 | 选中 | 浅/彩 | 最快、手账感 | 浅色系、低位无标签 |
| 08 | spot | 470 | 选中 | 深 | 舞台灯光 | iOS 83ms 超标 |
| 09 | split | 340 | 无 | 浅/蓝 | 商务干净 | 无标签 |
| 10 | ink | 360 | 无 | 浅/墨 | 东方美学 | 无标签、近似模型 |

---

## 第二部分 · 可扩展性设计（开源版本的核心卖点）

### 2.1 现状：硬编码清单与目标

**现状 Props 实际是 5 个**（不止任务描述里的 4 个）：`variant / items / modelValue / motion` 在 `mx-bottom-nav.uvue` L26-42，另有面向滚动场景的 `paused` L48-51（README 属性表未列出，属进阶/演示向）。颜色、字号、图标尺寸、圆角、高度全部写死在各自的 `.uts` 里，典型证据：

- 颜色常量集中在各 variant 顶部：`nav-expand.uts` L59-64、`nav-line.uts` L50-55、`nav-lens.uts` L37-38、`nav-flip.uts` L49-51、`nav-island.uts` L49-52、`nav-orbit.uts` L57-61、`nav-drawer.uts` L53-58、`nav-spot.uts` L43-45、`nav-split.uts` L37-38、`nav-ink.uts` L37-38；渐变停靠色同样硬编码（如 expand 胶囊 L241-245、flip 金色 L174-178、island 薄荷 L307-311、orbit 中央块 L154-156、spot 光锥 L152-155）。
- 字体字符串硬编码：`'700 39px sans-serif'`（expand L261）、`'700 32px'`（island L52）、`'700 30px'`（line L404 / drawer L319 / spot L350）、`'700 28px'`（flip L211）、`'700 26px'`（orbit L349）；`README.md` L142 明确「标签字体固定 sans-serif」。
- 图标枚举硬编码：`nav-types.uts` L16 注释限定 `home | discover | message | bookmark | person`；`nav-icons.uts` L58-78 分支 + L260-264 未知 id 兜底圆框；光学尺寸系数 `navIconNaturalSize` L43-49。
- 尺寸/圆角/阴影强度均为模块常量（如 expand `BAR_R=75` L34、flip `TILE_R=14` L41、drawer `CARD_W=140` L35、ink `INK_R=65` L32、各款多层阴影 alpha L93-110 / L258-266 / L151-160 / L192-203 / L62-83）。

**目标**：一套**纯增量、向后兼容**的开放 API，让使用者不修改源码即可完成：换主题（选中/未选中/条体/标签/指示器/圆角/阴影/高度/字号/字重/图标尺寸）、单项换色与换图标、内置 preset、减弱动效；默认不传参时与现状**逐像素一致**（零回归）。

### 2.2 完整 API 字段表

#### 2.2.1 宿主 Props（新增 4 个，其中 `ariaLabel` 为建议项；其余全部保留现状）

| 字段 | 类型 | 默认值 | 作用域 | 说明 |
|---|---|---|---|---|
| `variant` | String | `'expand'` | — | 现状不变（L27-30） |
| `items` | `MXNavItem[]` | 默认 5 项 | — | 现状不变；`MXNavItem` 增可选字段（见 2.2.2），旧数据结构原样可用 |
| `modelValue` | String | `''` | — | 现状不变 |
| `motion` | Boolean | `true` | — | 现状不变 |
| `paused` | Boolean | `false` | — | 现状不变（滚动暂停） |
| `theme` | `MXNavTheme \| null` | `null` | 全局 | 主题覆盖对象；`null` = 完全走各款现状常量。字段全部可选，合并优先级：**各款内置默认 < preset < theme < items 单项覆盖** |
| `preset` | String | `'none'` | 全局 | 内置预设名：`light` / `dark` / `brand`（见 2.2.4），`theme` 字段优先于 preset |
| `reducedMotion` | Boolean | `false` | 全局 | `true` 时强制无动画（等价 `motion=false` 的效果链，见 2.6）；建议同时保留 `motion` 显式控制 |
| `ariaLabel`（建议） | String | `''` | 全局 | 透传到根 `view` 的无障碍标签；canvas 内容本身无读屏语义（`README.md` L142），需实测 uni-app x 支持情况（见 2.9 决策点 5） |

#### 2.2.2 `MXNavItem` 单项字段（全部可选，向后兼容）

| 字段 | 类型 | 默认 | 作用域 | 说明 |
|---|---|---|---|---|
| `key` / `label` / `icon` | String | 必填 | 单项 | 现状不变 |
| `color` | String | `null`（取主题 `inactiveColor`） | 单项 | 该项未选中主色。语义随款映射：多数款=图标色；drawer=卡片底色；line=图标色（见 2.4） |
| `activeColor` | String | `null`（取主题 `activeColor`） | 单项 | 该项选中主色（图标/胶囊/岛/圆/磁贴/卡片） |
| `labelColor` | String | `null`（取主题 `labelColor`/`labelActiveColor`） | 单项 | 该项标签色 |
| `iconSize` | Number | `null`（取主题 `iconSize`） | 单项 | 图标基础边长（逻辑 px） |
| `iconText` | String | `''` | 单项 | 字符/emoji 图标（Unicode `fillText` 方案，见 2.5） |
| `iconImage` | String | `''` | 单项 | 图片图标（本地相对路径或 base64 data URI，`drawImage` 方案，见 2.5） |

> 不建议开放「单项字号/字重」：标签位置（如 expand 的 `LABEL_DX`、island 的 measureText 居中）按统一字号推导，逐项异号会破坏对齐且命中区不变、易产生视觉重叠。如确需，放入 P2 评估。

#### 2.2.3 `MXNavTheme` 主题 token（全部可选；默认 = 该款现状硬编码）

| 字段 | 类型 | 默认（=现状） | 作用域 | 说明 |
|---|---|---|---|---|
| `activeColor` | String | 各款选中主色（见 2.4） | 全局 | 选中胶囊/岛/圆/磁贴/墨/卡片等主色 |
| `inactiveColor` | String | 各款未选中图标色 | 全局 | 未选中图标/环图标色 |
| `barColor` | String | 各款条体主色 | 全局 | 条/卡片主体底色；传单色时自动生成「上浅下深」竖渐变（lerp ±5%），未传时沿用现状渐变 |
| `barColorFrom` / `barColorTo` | String | `null`（用现状渐变） | 全局 | 需要精确渐变时的显式起止色；一旦提供，忽略 `barColor` 的派生 |
| `labelColor` | String | 各款标签色 | 全局 | 未选中/淡出标签色（如 expand 旧标签灰 #9a9a9f） |
| `labelActiveColor` | String | 各款选中标签色 | 全局 | 默认与 `labelColor` 同值（除 expand 淡出态） |
| `fontSize` | Number | 各款：39/32/30/28/26/30/30（01/02/03/05/06/07/08） | 全局 | 标签字号（逻辑 px）；lens/split/ink 无标签，忽略 |
| `fontWeight` | Number\|String | `700` | 全局 | 标签字重 |
| `fontFamily` | String | `'sans-serif'` | 全局 | 标签字体族（`ctx.font` 拼接） |
| `iconSize` | Number | 各款 ICON_BASE（52/52.8/52/54/52/57/49.5/51.5/52/52） | 全局 | 图标基础边长（逻辑 px） |
| `iconStrokeWidth` | Number | 各款（4.5~5.6） | 全局 | 图标描边宽（逻辑 px）；选中加粗系数保留现状比例 |
| `indicatorColor` | String | 各款指示器色（线/点/灯条/光环/圆点） | 全局 | 进度线、红点、圆点胶囊、灯条核心等 |
| `radius` | Number | 各款主圆角（75/40.5/46/90/42/95/22/91/75/80.5） | 全局 | 主容器（条/卡片/外壳）圆角；内部小圆角由特有色 token 承担 |
| `padding` | Number | `0` | 全局 | 条体内上下内边距（逻辑 px）；>0 时 iconCy 平移、命中区同步内缩（默认 0 = 零回归） |
| `height` | Number | `1.0` | 全局 | 纵向倍率：`spec.height × height`（默认 1.0 = 零回归）。**语义取舍见决策点 2** |
| `shadowIntensity` | Number | `1.0` | 全局 | 投影强度系数：0=关闭投影，1=现状；作用于多层阴影的 alpha（渐变型软阴影以 globalAlpha 同乘，见 2.6） |
| `glowColor` / `haloColor` | String | island：#55e0b9 / #a8ead8 | 变体级（仅 island） | 浮岛柔光 / 落位光环色（L94-108） |
| `lineFarColor` | String | line：#e8cbc5 | 变体级（仅 line） | 红线远端色（L53） |
| `glassTint` / `lensColor` | String | lens：rgba(128,158,225,0.30) / 透镜蓝白系 | 变体级（仅 lens） | 玻璃底/透镜像色（L114、L168-178） |
| `faceColor` / `trayColor` / `shellColor` | String | flip：#f3f0e9 / #2c2925 / #fffaf3→#c8bea8 | 变体级（仅 flip） | 未选中磁贴 / 托盘 / 外壳（L83-86、L135、L182） |
| `tileColor` / `dotColor` | String | orbit：#dccff8 / #7f788c | 变体级（仅 orbit） | 中央方块 / 圆点色（L154-156、L60） |
| `cardColors` | String[] | drawer：5 色板（L56-58） | 变体级（仅 drawer） | 卡片竖渐变顶色数组，索引取 `index % len`；与单项 `color`/`activeColor` 组合 |
| `linerColor` / `drawerColor` | String | drawer：#666962 / #fbf9f2 | 变体级（仅 drawer） | 内衬 / 抽屉面（L72-74、L93-96） |
| `coneColor` / `stripColor` / `rimColor` | String | spot：#b0b8ff / #e9f2ff / rgba(150,150,185,0.62) | 变体级（仅 spot） | 光锥 / 灯条核心 / 条描边（L152-155、L183-185、L137-139） |
| `circleColor` / `islandColor` | String | split：#3d7af1 / #fbfdfe | 变体级（仅 split） | 蓝圆 / 白岛（L119-122、L71-73） |
| `inkColor` | String | ink：#191b20（渐变 #33363a→#0a0c10） | 变体级（仅 ink） | 墨滴渐变中部色（L125-128） |

> 「变体级」= 仅在对应 `variant` 下参与绘制，其他款忽略；这样避免一个扁平大对象里塞满仅某款使用的字段。

#### 2.2.4 预设 preset 示例

preset 是命名好的 `theme` 片段（数据来自 2.4 的语义映射），merge 顺序：**各款默认 < preset < theme prop**。示例（最终色值可由用户拍板微调）：

```jsonc
// light：适合 01/03/07/10 等浅色系款
{ "barColor": "#ffffff", "inactiveColor": "#6b7280", "activeColor": "#1f2937",
  "labelColor": "#1f2937", "labelActiveColor": "#1f2937", "indicatorColor": "#1f2937",
  "shadowIntensity": 1.0 }

// dark：适合 02/04/06/08 等深色系款
{ "barColor": "#1c1c22", "inactiveColor": "#9aa0ae", "activeColor": "#f4f7ff",
  "labelColor": "#f4f7ff", "labelActiveColor": "#f4f7ff", "indicatorColor": "#a5b4ff",
  "shadowIntensity": 1.0 }

// brand：品牌色驱动（示例 #2f6bff）
{ "barColor": "#ffffff", "inactiveColor": "#6b7280", "activeColor": "#2f6bff",
  "labelColor": "#1f2937", "labelActiveColor": "#2f6bff", "indicatorColor": "#2f6bff" }
```

### 2.3 零回归原则：默认值 = 现状硬编码

1. **resolveTheme 的「空输入」必须逐字段等于现状常量**：不传 `theme`/`preset` 时，函数返回的各字段与 2.4 表逐一对应现有代码常量；任何一款在未传参时渲染结果必须与 `docs/preview/NN_*_compare.jpg` 上半部分一致。
2. **缓存快路径**：现有性能收益依赖模块级缓存与 LUT（expand 条渐变 L78-88、旧标签 LUT L68-75；line 线色/图标 LUT L78-89；drawer 卡片暗化 LUT L131-148；island 缺口/柔光/光环 LUT L71-114；spot 光锥/灯条缓存 L146-189）。实现要求：`resolveTheme` 产出 `theme.key`（颜色/数值签名串）；缓存 getter 形如 `getGrad(theme.key)`，`key == ''`（默认）复用现有模块缓存，非默认 key 走「按 key 缓存的新建」或每帧新建（正确性优先），**不允许**把默认路径改成每帧新建而引入掉帧。
3. **不做的事**：不改 `MXNavFrame` 的确定性契约（draw 仍只依赖 `frame`，`nav-registry.uts` L11），主题经 `frame.theme` 注入，重放不受影响；不改 `RES_SCALE=0.62`（L75）与坐标体系（逻辑 960 宽）。
4. **验收门禁**：P0 完成后跑一轮 10 款静止态 + 过渡帧对照（复用 `scripts/perf/` 与 `内部归档证据（未随仓库公开）` 的既有流程）；任何像素差异视为回归缺陷。

### 2.4 各款 token → 绘制映射（含特有色）

| variant | activeColor → | inactiveColor → | barColor → | indicatorColor → | 特有色默认 |
|---|---|---|---|---|---|
| 01 expand | 选中胶囊渐变基色（现 #3f3f42→#0a0c10，L241-245） | 胶囊外图标 #24232a | 条渐变 #ffffff→#f8f8f9（L59-61） | —（胶囊即指示器） | 胶囊圆角 54.5 |
| 02 island | 浮岛渐变基色（#cafde8→#5bcda7，L307-311） | 浅青白 #d3ebed | 条渐变 #324e4b→#1d3537（L220-224） | 缺口描边 rgba(148,188,182,0.92)（L434） | glowColor #55e0b9、haloColor #a8ead8 |
| 03 line | 选中图标/标签红 #fb412e | #1f1b1c | 卡片 #ffffff→#f8f8f9（L103-105） | 红线近端 #e8452f、红点 #f64e32 | lineFarColor #e8cbc5 |
| 04 lens | 透镜内图标深藏青 #0b1b40 | #f4f8ff | 玻璃底 rgba(128,158,225,0.30) / Android 渐变（L63-66） | —（透镜即指示器） | glassTint、lensColor（透镜渐变 #f8fdff→#aecbf8，L171-175） |
| 05 flip | 金色磁贴（#fddb83→#f3bd4b，L174-178） | #33302b | 外壳 #fffaf3→#c8bea8 / 托盘 #2c2925 | — | faceColor #f3f0e9、trayColor #2c2925 |
| 06 orbit | 中央方块图标 #221540 | 环图标 #d5d0e2 | 外壳 #2b2834→#15131c / 内体 | 圆点 #7f788c、激活 #e7dcff | tileColor #dccff8 |
| 07 drawer | 选中卡渐变（卡色板顶/底，L56-58） | 未选中卡底面色板 | 抽屉面 #fffdf7→#e8e5d9 | 白色描边 rgba(255,255,255,0.85)（L334） | cardColors[5]、linerColor、drawerColor；**item.color/activeColor 覆盖该卡色** |
| 08 spot | 点亮图标 #f4f7ff | #b8bcc5 | 条 rgba(54,56,78,0.96)→rgba(14,15,22,1) | 灯条核心 #e9f2ff | coneColor #b0b8ff 系、rimColor |
| 09 split | 蓝圆（#5190f7→#2044bd） | #1b2034 | 白岛 #ffffff→#f6f7f9 | — | circleColor、islandColor；携带图标 #ffffff |
| 10 ink | 墨色（#33363a→#0a0c10，L125-128） | #191b26 | 条 #ffffff→#f7f7f8（L94-96） | — | inkColor |

### 2.5 自定义图标在 uni-app x canvas 下的可行性

现状：`icon` 是 5 选 1 的内置 id（`nav-types.uts` L16；`nav-icons.uts` L58-78 分支，未知 id 画圆框兜底 L260-264）。三条扩展路线评估：

| 方案 | 做法 | 可行性 | 限制 |
|---|---|---|---|
| **A. 内置 id 扩展** | 在 `nav-icons.uts` 增加 `metricsOf`/`drawNavIcon` 分支 + `navIconNaturalSize` 系数 | 高（有现成模式） | UTS 是**编译期语言，无运行时动态注册**（无 eval / 动态 require，新增图形必须改源码重新编译）；开源仓库用户可改，但插件市场**付费加密**场景用户拿不到源码 → 只能作为「贡献者向」能力，不能作为开放 API 的核心 |
| **B. base64 / 本地图 `drawImage`** | `item.iconImage` 传 data URI 或打包内相对路径，canvas 绘制前解码 | 中（需实测） | ① `drawImage` 与图片对象获取方式（`uni.getImageInfo` / `new Image()` 等）在 uni-app x 的可用性**未验证**，须先在空工程试；② **无法着色**：选中/未选中需两张图（或叠加半透明色块，效果差）；③ 异步解码与缓存要自建，首帧可能空白；④ 资源必须随包分发，网络图受平台限制；⑤ DPR 缩放质量与透明边距需自行处理 |
| **C. Unicode 字符 `fillText`** | `item.iconText`，按主题 `fontWeight/fontSize/fontFamily` 绘制 | 高（纯 canvas API） | ① emoji 走系统彩色字形，**忽略 fillStyle**，无法随主题变色；② 字符度量/基线逐平台不同，居中需用 `measureText` 补偿；③ 可用字符集受系统字体限制，品牌定制图形做不了 |
| D. DOM 图标库（uni-icons 等） | 绝对定位 DOM 覆盖到 canvas 槽位上 | 低（架构改动） | 破坏单画布确定性绘制与命中模型（`nav-registry.uts` L205-233），动画同步复杂；建议作为独立的 `mx-bottom-nav-dom` 形态评估，不进 v1 |

**结论**：v1 只做 **A（内置扩展规范）+ C（字符）**；B（图片）作为 P2 可选项，先做平台 API 验证再决定是否承诺。第三方图标库不承诺。

### 2.6 实现路径（文件级）

1. **`nav-types.uts`**：扩展 `MXNavItem`（2.2.2 字段）；新增 `MXNavTheme` 类型（2.2.3 字段，全部可选）；`MXNavFrame` 增加 `theme: MXNavTheme`（L46-56），保持 draw 契约不变。
2. **`nav-math.uts`**：新增纯函数 `resolveTheme(variantDefaults, presetName, userTheme): MXNavTheme`（归一化：缺省字段补默认、派生渐变、计算 `theme.key`），以及派生辅助（`deriveBarGradient`、`mixAlpha`）；复用已有 `parseHexColor/withAlpha/lerpColor`（L146-197）。为避免循环依赖，**各款默认值由各 variant 导出 `THEME_DEFAULTS_XXX`，经 `nav-registry.uts` 聚合**（registry 已 import 全部 variant），`resolveTheme` 只接收「默认表 + preset + 用户对象」做纯合并。
3. **`mx-bottom-nav.uvue`**：
   - `defineProps` 增 `theme/preset/reducedMotion/ariaLabel`；`let resolvedTheme = resolveTheme(...)` 在 `variant/preset/theme` 变化时重算（watch；UTS 深度监听支持需实测，否则文档要求「整体替换对象」）；
   - `buildFrame()` 注入 `theme: resolvedTheme`；
   - `switchTo` 的无动画分支加入 `props.reducedMotion`（L384）；
   - `applyLayout` 按 `resolvedTheme.height` 计算根高（L203-217）；`padding` 叠加到 `hitTop/hitBottom`；
   - `onMounted/initCanvas` 首次渲染前确保 theme 已解析（避免首帧默认色闪烁）。
4. **10 个 `variants/*.uts`**：常量替换为 `frame.theme.*`；所有模块级缓存/LUT 改造为「默认 key 快路径 + 非默认 key 按 key 缓存」；多层阴影 alpha × `shadowIntensity`；特有色字段读取；逐项 `item.color/activeColor/labelColor/iconSize` 在绘制循环内合并。**建议每款独立提交并跑对照截图**。
5. **`nav-registry.uts`**：增 `getVariantThemeDefaults(variant)` 聚合导出；其余（spec/draw/命中中心）不动。`getNavHitCenters` 在 `padding` 改变命中区时的换算在宿主完成，保持 registry 纯净。
6. **回归**：`docs/preview/NN_*_compare.jpg` 上半（设计帧）与下半（实现帧）逐款比对 + `内部归档证据（未随仓库公开）`；性能抽测至少覆盖 08 spot（现 83ms，`README.md` L106）与 02 island（缓存/LUT 最重）。

### 2.7 分阶段实施计划与规模估计

> 假设：1 名熟悉本仓库的前端；不含真机验证、插件打包与市场审核等待。人日为净开发量。

| 阶段 | 内容 | 改动面 | 估计 |
|---|---|---|---|
| **P0 · 主机 + 公共 token** | 类型、`resolveTheme`、preset 数据、宿主 props/watch/frame 注入、`height/padding/reducedMotion` 接线；**默认路径零视觉变化** | 5 文件（types/math/uvue/registry + 测试） | **1.5–2.5 人日** |
| **P1 · 10 款变体迁移** | 逐款 token 替换 + 缓存键重构 + 单项覆盖 + 每款对照截图 | 10 个 variant | **8–11 人日**（简单款 expand/line/ink/split/spot 各 0.5–0.75d；复杂款 lens/flip/orbit/drawer/island 各 1–1.5d） |
| **P2 · 预设 / 文档 / 示例 / 图标 / 无障碍** | preset 示例落地、示例页 theme playground、字符/图片图标、aria、reducedMotion 收口、changelog | 示例页 + 文档 + nav-icons | **4.5–7 人日**（图片 `drawImage` 的平台验证占 1–2d，若不可行则砍掉） |
| 合计 | | | **14–20 人日** |

### 2.8 风险与缓解

1. **10 款视觉回归（最高风险）**：LUT/缓存是像素级敏感的（如 expand 旧标签 64 档 LUT L68-75、line 64 档线色 LUT L78-89、drawer 64 档卡片暗化 L131-148、island 128 档缺口轮廓 + 64 档柔光 L71-114）。缓解：默认 key 快路径不改现有计算；每款对照截图门禁；一次只迁移一款。
2. **uts 无动态 require / 运行时代码生成**：新增内置矢量图标必须改源码；开放 API 不能承诺「用户注入任意 SVG/path 函数」。缓解：文档明示；图标能力走数据（字符/图片）而非回调。
3. **图标库限制**：DOM 图标无法进 canvas；图片无法着色、字符无法用 emoji 变色（见 2.5）。缓解：v1 承诺内置 id + 字符，图片作为实验特性。
4. **性能劣化**：主题解析必须放在 props 变更时（每帧只读 `frame.theme`）；非默认主题若每帧新建渐变会拖慢（尤其 08 spot 已 83ms）。缓解：`theme.key` 缓存 + 基准抽测。
5. **固定 5 项与命中几何**：`resolveSlots` 均分只保证槽位，不保证装饰（`README.md` L143）；`padding/height` 改变后必须同步 `hitTop/hitBottom` 与 `getNavHitCenters`（01/06 特判，registry L205-233），否则点击与画面错位。
6. **平台差异**：Android 毛玻璃退化（`README.md` L84）；中文 `measureText` 居中在 `fontFamily` 改变后可能位移（island L459-478、orbit L349-362）；`aria*` 属性在 uni-app x 的支持未验证。缓解：字体族默认 `sans-serif`，变更需双端复测。
7. **主题对象响应性**：UTS 对 props 深度 watch 的支持需实测；文档统一要求「不可变更新」或在示例页提供 `themeVersion` 自增键。

### 2.9 需要用户决策的点

1. **单色 vs 渐变**：接受「`barColor` 传单色 → 自动派生渐变」，还是要 `barColorFrom/To` 这类显式渐变 token（字段更多、实现更复杂）？
2. **`height` 语义**：定义为「纵向倍率」（≠1 时圆变椭圆）还是「仅整体等比缩放、高度不可独立调」？前者灵活但有形变，后者安全但满足不了「加高」需求。
3. **首版图标范围**：内置 id（需改源码，开源 OK / 加密插件不可用）＋字符图标为保底；**图片 `drawImage` 是否进 v1**（需先花 1–2 人日验证平台 API）。
4. **预设是否跟随系统暗色**：uni-app x 能否读到 `prefers-color-scheme` 未验证；若不能，preset 只能手动指定。
5. **无障碍投入**：仅文档建议外层包 `view` 做语义，还是组件内建 `ariaLabel/ariaRole` 透传（需验证引擎支持）。
6. **单项样式边界**：是否开放单项 `labelColor/iconSize`（建议开放），是否开放单项字号/字重（建议不开放，避免布局错位）。
7. **未知 `icon` 兜底行为**：现状画圆框不崩（L260-264）；是否改为「占位方块 + console 警告」，涉及老调用方兼容。

---

## 第三部分 · 实施状态（v1 已完成）

> 更新：2026-12-28。本节记录第二部分的落地结果；行号引用基于当前工作区版本，如与代码不符以代码为准。

### 3.1 迁移完成度

- **10/10 款全部完成** `theme` token 接线与缓存键改造（expand / island / line / lens / flip / orbit / drawer / spot / split / ink）。
- 宿主新增 props：`theme`（对象）、`preset`（`light` / `dark` / `brand`，默认 `light`）；`items` 增加可选覆盖字段 `color` / `activeColor` / `labelColor` / `iconSize`。
- 合并优先级：**款内置默认 < preset < theme < items 单项覆盖**；不传参时 `ResolvedTheme.key == ''`、`isDefault == true`，各款走原精确常量路径（零回归）。

### 3.2 实际 API 面（以代码为准）

**`MXNavTheme` 共 20 个可选全局 token**（`nav-types.uts`）：`activeColor`、`inactiveColor`、`barColor`、`barColorFrom`、`barColorTo`、`labelColor`、`labelActiveColor`、`fontSize`、`fontWeight`、`fontFamily`、`iconSize`、`iconStrokeWidth`、`indicatorColor`、`radius`、`paddingX`、`paddingY`、`heightScale`、`shadowIntensity`、`badgeColor`、`badgeTextColor`。

> v1.2.0 新增 13 个款级特有色 token（`glowColor` / `haloColor` / `lineFarColor` / `lensColor` / `glassTint` / `faceColor` / `trayColor` / `tileColor` / `cardColors` / `linerColor` / `coneColor` / `stripColor` / `inkColor`）与 `items[].iconText` 字符图标；v1.3.0 新增全局 token `badgeColor` / `badgeTextColor`（全局 token 共 20 个）与 `items[].badge / badgeColor / dot`、`reselect` 事件、`durationScale` / `safeArea` props、`locale="auto"` 与 8 种新语言、内置图标扩到 20 枚，详见 `README.md` 与 `nav-types.uts`。

> 与第二部分 2.2.3 设计的差异：`padding` 拆为 **`paddingX` / `paddingY`**，纵向倍率命名为 **`heightScale`**（非 `height`）；其余字段一致。变体级特有色并入各款默认表，由 `resolveTheme` 统一补齐。

**preset 实际值**（`nav-math.uts`）：

| preset | 覆盖内容 |
|---|---|
| `light` | 空对象 = 各款现状默认 |
| `dark` | `barColor #1c1c22` / `inactiveColor #9aa0ae` / `activeColor #f4f7ff` / `labelColor #f4f7ff` / `labelActiveColor #f4f7ff` / `indicatorColor #a5b4ff` |
| `brand` | `barColor #ffffff` / `inactiveColor #6b7280` / `activeColor #2f6bff` / `labelColor #1f2937` / `labelActiveColor #2f6bff` / `indicatorColor #2f6bff` |

**items 单项覆盖的按款生效范围**（v1.2.0 起已统一，以 variants 实现为准）：

| variant | color | activeColor | labelColor | iconSize |
|---|---|---|---|---|
| expand | ✅ | ✅ | ✅（选中标签） | ✅ |
| island | ✅ | ✅ | ✅ | ✅ |
| line | ✅ | ✅ | ✅ | ✅ |
| lens | ✅ | ✅ | —（无标签） | ✅ |
| flip | ✅ | ✅ | ✅ | ✅ |
| orbit | ✅ | ✅ | ✅ | ✅ |
| drawer | ✅ | ✅ | ✅ | ✅ |
| spot | ✅ | ✅ | ✅ | ✅ |
| split | ✅ | ✅ | —（无标签） | ✅ |
| ink | ✅ | ✅ | —（无标签） | ✅ |

> v1.2.0 补齐：island / orbit 单项 `iconSize`、expand 选中标签 `labelColor`；并新增 `items[].iconText` 字符/emoji 图标。`iconImage` 图片图标明确不支持（uni-app x 原生 canvas `drawImage` 需 `Image` 元素而非路径/URI）。

### 3.3 示例页调试入口

单款展台（`pages/index/index.uvue`）支持页面参数：

- `?variant=<id>&theme=<JSON>`：把 JSON 绑定到 `:theme`（20 个全局 token + 13 个款级特有色 token）；
- `?variant=<id>&preset=dark|brand|auto`：切换预设（`auto` 跟随系统深浅色）；
- `?variant=<id>&items=<JSON>`：覆盖 5 项数据（可含 `iconText`、`badge`、`badgeColor`、`dot` 与单项覆盖字段）；
- `?variant=<id>&locale=en|zh-Hant|ja|ko|es|fr|de|pt|ru|th|vi|id|auto`：未传 `items` 时切换内置默认标签语言（`auto` 跟随系统语言）；
- `?variant=<id>&reducedMotion=1`：开启减弱动效（等价 `motion=false`）；
- `?variant=<id>&durationScale=0.5`：动效时长倍率（0.5 快一倍 / 2 慢一倍）；
- `?variant=<id>&safeArea=1`：开启组件底部安全区留白（tabbar 演示页同样支持 `?safeArea=1`）。

### 3.4 零回归与自定义证据

- **默认主题逐像素对照**：默认路径 meanAbs ≤ **0.005**（对照 `docs/preview/内部归档图（未随仓库公开）`、`内部归档图（未随仓库公开）` 与 `visual_regression/`）。
- **性能**：主题化后相对基线波动 ≤ **5%**。
- **静态检查**：10 款 lint **0 诊断**；`DEBUG_PERF=false`、`DEBUG_LOG=false`。
- **原始采集**（`本地临时采集目录/`，未入库）：P0 `qios_p0_custom_expand.png` / `p0_and_custom_compare.jpg` / `reg_p0_*`；P1a `qios_p1a_custom_{flip,line}.png`、`qios_p1a_dark_{flip,island,lens,line}.png`、`shot_and_p1a_*`；P1b `qios_p1b_custom_{orbit,ink}.png`、`qios_p1b_dark_*`、`qios_p1b_itemcolor_{expand,split}.png`、`shot_and_p1b_*`。
- **入库证据**：精选截图与拼图见 `docs/preview/extensibility/`。

### 3.5 已知近似与限制（v1 收口口径）

1. **自定义派生渐变为近似**：只给单色 `barColor` 时由主题层做同色/明暗派生，并非各款原始多段渐变；需要精确渐变请用 `barColorFrom` / `barColorTo`。
2. **lens 毛玻璃不随 padding 变化**：04 的原生 `backdrop-filter` 层几何固定，`paddingX/paddingY` 不作用于该原生层。
3. **iOS 抗锯齿噪声底**：默认主题对照在 iOS 存在极低幅度（meanAbs ≤0.005）的抗锯齿差异，属噪声底而非回归。
4. **验证口径**：以上验证均为 iOS / Android 模拟器口径；真机表现随设备与负载不同，适配持续验证中。
5. **单项覆盖按款不等价**：见 3.2 矩阵；跨款复用同一 `items` 覆盖对象时效果可能不一致。补充真机确认：island 单项 `activeColor` 仅改选中图标色，浮岛渐变仍由主题 `activeColor` 控制；expand 单项 `labelColor` 不生效（选中标签固定白色）；split / ink 无单项覆盖。
6. **UTS 深度 watch**：更新 `theme` 建议整体替换对象；主题解析在 props 变更时完成。
7. **padding 生效范围**：`paddingX/paddingY` 绘制内缩覆盖 02/03/04/05/07/08/10（命中已同步内缩）；01/06/09 的槽位不内缩（06 仅外壳条内缩、环位置不变）；04 原生毛玻璃层不随 padding 变化。
8. **items 数量边界**：1 项落在首槽（不居中）；0 项不绘制不崩溃；建议 2–8 项（默认 5 项槽位表为精确观感）。未知 `icon` 回退为 `home`。
9. **示例页自定义 items**：示例页「当前选中」文案只按默认项表查标签，自定义 key 时显示 key 本身（仅演示页限制）。

---

## 附：关键证据索引

- 宿主：`uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/mx-bottom-nav.uvue`（props L26-52、emit L54、渲染 L164-183、布局 L203-230、动画 L330-401、paused L404-418、点击 L422-473、watcher L477-523）
- 类型：`nav-types.uts`（MXNavItem L11-18、MXNavVariantSpec L21-43、MXNavFrame L46-56、默认项 L64-70）
- 工具：`nav-math.uts`（clamp01 L14、resolveSlots L111-136、颜色 L146-197、roundRectPath L219）
- 图标：`nav-icons.uts`（naturalSize L43-49、metrics L58-78、drawNavIcon L88、兜底 L260-264、bookmark 横线版 L272）
- 注册：`nav-registry.uts`（款型表 L65-97、显示名 L99-112、分发 L157-199、命中中心 L205-233、扩展指南 L4-30）
- 变体：`variants/nav-{expand,island,line,lens,flip,orbit,drawer,spot,split,ink}.uts`
- 文档：`README.md`（属性 / 事件 / 主题 token / 使用场景）、`docs/plugin-publish-checklist.md`（uni_modules 约束、package.json 模板）
