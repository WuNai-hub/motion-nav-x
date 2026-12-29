# Showcase 发布视频 · 分镜脚本与复现

> 用途：插件市场发布视频的**可录屏演示流程**。一个列表涵盖 10 款 tabbar 的名字，点击某款进入其使用场景页，点底栏切换内容界面，场景页内可进入二级页（底部 tabbar 隐藏），返回后 tabbar 重新显示。10 款全部出镜，最终集成为一条视频。
>
> 页面：`pages/showcase/list.uvue`、`pages/showcase/scene.uvue`、`pages/showcase/detail.uvue`（已注册进 `pages.json`）。
> 口径：**类似原生的隐藏/显示** —— `uni.navigateTo` 打开的二级页整页覆盖，手写底栏自然不可见；`uni.navigateBack` 返回后底栏恢复（选中态保持离开前标签）。

---

## 一、视频结构总览（约 80s）

| 段落 | 内容 | 时长 |
|---|---|---|
| 片头 | 列表页竖向滚动一周（展示 10 款名字/调性） | 3s |
| 主体 ×10 | 每款：列表停留 → 点击 → 场景页 → 切 2~3 个 tab → 点「下一页」→ 二级页停留 → 返回恢复 | 每款约 7s |
| 片尾 | 回到列表，字幕「10 款 · 插件市场搜索 MX Bottom Nav」 | 3s |

每款镜头序列固定为 7 镜，差异只在 variant / 场景标题 / 屏幕字幕：

1. **列表停留**（1.0s）：镜头停在目标卡片上；
2. **点击卡片**（0.4s）：点击进入场景页（`uni.navigateTo('/pages/showcase/scene?variant=<id>')`）；
3. **场景页首屏**（1.2s）：顶部场景标题 + 底栏（默认选中「首页」）；
4. **切第 2 个 tab**（0.8s）；
5. **切第 4 个 tab**（0.8s）：内容面板随 `activeKey` 切换；
6. **点「查看下一页 · 详情」→ 二级页停留**（2.0s）：整页覆盖、无底栏；
7. **点左上角「返回」**（1.0s）：回到场景页，底栏恢复且选中态保持。

> 说明：场景页底栏 `:motion="false"`，用户点击时组件直接落终态；切换过程中的可见来自动画的是**内容面板过渡**（180ms 淡入 + 上移，`scene.uvue` `.anim`）。这样底栏保持原生般的干脆手感，面板仍有连续感。

---

## 二、逐款分镜脚本表

统一镜头代号：A 列表停留｜B 点击｜C 场景首屏｜D 切 tab2「发现」｜E 切 tab4「收藏」｜F 下一页 + 二级页停留｜G 返回恢复。

### 01 expand · 伸缩标签 · 资讯

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 1 张卡 | 1.0s | 01 expand · 资讯 / 效率工具的主频道切换 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：晨间资讯 · 五大频道 | 1.2s | 晨间资讯 · 五大频道 |
| D | 点底栏「发现」 | 0.8s | 面板跟随选中项切换 |
| E | 点底栏「收藏」 | 0.8s | 胶囊滑动 · 右侧槽位让位 |
| F | 点「查看下一页 · 详情」→ 详情页 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 点「返回」 | 1.0s | 底栏恢复，选中态保持 |

### 02 island · 浮岛让位 · 潮玩社区

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 2 张卡 | 1.0s | 02 island · 深色年轻化内容社区 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：潮玩社区 · 夜间模式 | 1.2s | 潮玩社区 · 夜间模式 |
| D | 点「同好圈」 | 0.8s | 浮岛滑行 · U 形缺口让位 |
| E | 点「心愿单」 | 0.8s | 薄荷绿岛屿落位回弹 |
| F | 下一页 → 详情 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 返回 | 1.0s | 底栏恢复，选中态保持 |

### 03 line · 弹线落点 · 阅读

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 3 张卡 | 1.0s | 03 line · 阅读类 App 章节切换 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：阅读 · 章节进度 | 1.2s | 阅读 · 章节进度 |
| D | 点「书城精选」 | 0.8s | 红线进度轴隐喻 |
| E | 点「划线笔记」 | 0.8s | 红点冲过目标再拉回 |
| F | 下一页 → 详情 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 返回 | 1.0s | 底栏恢复，选中态保持 |

### 04 lens · 磨砂透镜 · 天气/效率

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 4 张卡 | 1.0s | 04 lens · 天气 / 效率的高级质感 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：晴澈天气 · 效率面板 | 1.2s | 晴澈天气 · 效率面板 |
| D | 点「生活指数」 | 0.8s | 玻璃透镜横向过冲 |
| E | 点「城市收藏」 | 0.8s | 扫过图标放大变深 |
| F | 下一页 → 详情 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 返回 | 1.0s | 底栏恢复，选中态保持 |

### 05 flip · 翻面选中 · 精选

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 5 张卡 | 1.0s | 05 flip · 高端精选的仪式感 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：精品精选 · 会员频道 | 1.2s | 精品精选 · 会员频道 |
| D | 点「品牌馆」 | 0.8s | 键帽磁贴翻面 |
| E | 点「心愿单」 | 0.8s | 金色选中块像会员卡 |
| F | 下一页 → 详情 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 返回 | 1.0s | 底栏恢复，选中态保持 |

### 06 orbit · 环轨居中 · 夜间社区

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 6 张卡 | 1.0s | 06 orbit · 潮玩 / 夜间创作社区 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：夜间创作社区 · 传送带 | 1.2s | 夜间创作社区 · 传送带 |
| D | 点「话题广场」 | 0.8s | 图标沿环形依次经过中央 |
| E | 点「作品草稿」 | 0.8s | 中央方块双图标交叉淡入 |
| F | 下一页 → 详情 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 返回 | 1.0s | 底栏恢复，选中态保持 |

### 07 drawer · 抽屉书签 · 手账

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 7 张卡 | 1.0s | 07 drawer · 文艺手账与生活方式 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：手账 · 笔记本分类 | 1.2s | 手账 · 笔记本分类 |
| D | 点「素材库」 | 0.8s | 书签升起显示标签 |
| E | 点「贴纸收藏」 | 0.8s | 旧卡同步等速回落 |
| F | 下一页 → 详情 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 返回 | 1.0s | 底栏恢复，选中态保持 |

### 08 spot · 聚光追踪 · 影音

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 8 张卡 | 1.0s | 08 spot · 影音 / 直播的舞台感 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：影音 · 放映厅频道 | 1.2s | 影音 · 放映厅频道 |
| D | 点「片库」 | 0.8s | 梯形光锥随选中滑动 |
| E | 点「想看清单」 | 0.8s | 扫过图标变白放大 |
| F | 下一页 → 详情 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 返回 | 1.0s | 底栏恢复，选中态保持 |

### 09 split · 双岛开合 · 效率工具

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 9 张卡 | 1.0s | 09 split · 效率 / 金融工具入口 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：效率工具 · 五大入口 | 1.2s | 效率工具 · 五大入口 |
| D | 点「模板中心」 | 0.8s | 蓝圆沿抛物线跳向新槽位 |
| E | 点「常用模板」 | 0.8s | 双岛被真实切开留缝 |
| F | 下一页 → 详情 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 返回 | 1.0s | 底栏恢复，选中态保持 |

### 10 ink · 墨滴相连 · 文创

| 镜 | 操作 | 时长 | 屏幕字幕 |
|---|---|---|---|
| A | 列表停在第 10 张卡 | 1.0s | 10 ink · 文创 / 出版书写美学 |
| B | 点卡片 | 0.4s | 点击进入使用场景 |
| C | 场景页：文创 · 墨色书架 | 1.2s | 文创 · 墨色书架 |
| D | 点「文房市集」 | 0.8s | 墨滴拖尾被主圆吸收 |
| E | 点「墨迹收藏」 | 0.8s | 被墨染黑的图标变白 |
| F | 下一页 → 详情 | 2.0s | 底部导航隐藏，返回恢复 |
| G | 返回 | 1.0s | 底栏恢复，选中态保持 |

---

## 三、拍摄设备与参数建议

| 项目 | 建议 |
|---|---|
| 主机 | macOS（HBuilderX 5.39 蒸汽模式） |
| Android 机位 | 专用 AVD（Pixel 7 / 1080×2400 / dpr 2.625 / Android 14 / `swiftshader_indirect`），序列号以 `adb devices` 为准 |
| iOS 机位 | iPhone 16 Pro 模拟器（iOS 18.6 / dpr 3 / 1206×2622） |
| 录屏 | Android：`adb shell screenrecord --bit-rate 16000000 --size 1080x2400`；iOS：`xcrun simctl io <UDID> recordVideo --codec=h264 --force` |
| 帧率/时长 | 成片 30fps；切换动作留 0.8~1.0s，详情停留 1.5~2.0s；如想强调动效可用 60fps 录制后放慢 |
| 分辨率 | 输出 1080×1920（16:9）或 1080×2400 竖屏；字幕放在画面安全区内（顶部标题下方、底部导航上方留 ≥8% 高度） |
| 稳定性 | 录制前冷启动并重启 App（Android `am force-stop io.dcloud.uniappx`），避免残留选中态；只操作专用 AVD，不触碰其它模拟器/真机 |

### Android 关键点击坐标（1080×2400，列表顶部态）

| 目标 | x | y |
|---|---|---|
| 列表卡 01~07（自上而下） | 540 | 708 / 906 / 1098 / 1296 / 1494 / 1692 / 1890 |
| 列表卡 04~10（下滑一次后） | 540 | 744 / 948 / 1146 / 1344 / 1548 / 1746 / 1944 |
| 底栏 5 个槽位 | 198 / 372 / 552 / 732 / 912 | 2190 |
| 「查看下一页 · 详情」 | 540 | 882 |
| 详情页「‹ 返回」 | 90 | 206 |

> 坐标为本次实测值；若换分辨率需按「槽位中心等比换算」。iOS 无触摸注入，抽测用直接启动对应页面截图。

---

## 四、本工程复现方式

```bash
# 公共
PROJ=<你的项目路径>
SER=$(adb devices | awk '/emulator-5554/{print $1}')   # 仅用专用 AVD
CLI=/Applications/HBuilderX.app/Contents/MacOS/cli
LOCK=/tmp/mx-nav-perf/launch.lock                      # 启动串行锁，相邻 launch ≥4s

# 1) 列表页（片头/列表镜头）
flock -w 900 "$LOCK" bash -c "\"$CLI\" launch app-android --project \"$PROJ\" \
  --deviceId $SER --pagePath pages/showcase/list"

# 2) 单款场景页（分镜 C~E 可直接起播该页，省去列表点击）
flock -w 900 "$LOCK" bash -c "\"$CLI\" launch app-android --project \"$PROJ\" \
  --deviceId $SER --pagePath pages/showcase/scene --pageQuery variant=line"

# 3) 二级详情页（分镜 F）
flock -w 900 "$LOCK" bash -c "\"$CLI\" launch app-android --project \"$PROJ\" \
  --deviceId $SER --pagePath pages/showcase/detail --pageQuery 'from=line&tab=message'"

# iOS（iPhone 16 Pro 模拟器）
IOS_UDID=<你的 iPhone 模拟器 UDID>
flock -w 900 "$LOCK" bash -c "\"$CLI\" launch app-ios --project \"$PROJ\" \
  --deviceId $IOS_UDID --iosTarget simulator \
  --pagePath pages/showcase/scene --pageQuery variant=ink"
```

页面参数：
- `pages/showcase/scene`：`variant=<id>`（expand/island/line/lens/flip/orbit/drawer/spot/split/ink，非法回退 expand）；
- `pages/showcase/detail`：`from=<variant>&tab=<key>`（key ∈ home/discover/message/bookmark/person）。

交互链路（代码位置）：
- 列表点击 → `pages/showcase/list.uvue` `goScene()`：`uni.navigateTo({ url: '/pages/showcase/scene?variant=' + id })`；
- 场景底栏：`pages/showcase/scene.uvue` `<mx-bottom-nav :variant="variant" v-model="activeKey" :items="navItems" :motion="false" @change="onNavChange" />`；
- 「下一页」→ `scene.uvue` `goDetail()`：`uni.navigateTo('/pages/showcase/detail?from=<variant>&tab=<activeKey>')`；
- 返回 → `detail.uvue` `goBack()`：`uni.navigateBack({ delta: 1 })`。

底栏显隐原理：`navigateTo` 由原生导航容器压栈，二级页**整页覆盖**场景页，手写底栏随场景页一起不可见（无需手动隐藏）；`navigateBack` 弹栈后场景页恢复，底栏与 `v-model` 选中态原样保留。

---

## 五、实测证据（2026-12-29）

- **Android**（专用 AVD / 1080×2400）逐步截图，证明「列表→点击→切 tab→进二级页→返回」链路与底栏隐藏/恢复：
  `docs/preview/showcase/showcase_android_list_top.png`（列表顶部）、`showcase_android_list_scrolled.png`（下滑见 04~10）、
  `showcase_android_lens_home.png`（lens 场景）→ `showcase_android_lens_tab_message.png`（切到消息）→ `showcase_android_lens_detail.png`（二级页无底栏）→ `showcase_android_lens_restored.png`（返回后底栏恢复）；
  spot 同款链路：`showcase_android_spot_home.png` → `showcase_android_spot_tab_bookmark.png` → `showcase_android_spot_detail.png` → `showcase_android_spot_restored.png`。
  其余 8 款场景页渲染：`showcase_android_scene_<variant>.png`（expand/island/line/flip/orbit/drawer/split/ink）。
- **iOS**（iPhone 16 Pro / iOS 18.6）：`showcase_ios_line.png`、`showcase_ios_ink.png`、`showcase_ios_detail.png`、`showcase_ios_list.png`。
- 日志关键字：`[showcase-scene] onLoad variant=...`、`[showcase-scene] change key=... index=...`、`[showcase-detail] onLoad from=... tab=...`；编译日志含「项目 motion-nav-x 开始编译」+「应用【motion-nav-x】已启动」。


## 成片信息（2026-12-30 更新）
- **设备**：Android 真机（HONOR REP-AN00，Android 15，1224×2700@520dpi，60Hz）；serial/UDID 不入公开材料。
- **渲染配置**：组件默认全分辨率（RES_SCALE=1.0），画面高清无锯齿。
- **流程**：逐款 `cli launch ... --pagePath pages/showcase/scene?variant=<id>` → `adb shell screenrecord --bit-rate=24000000` 分段录制（11 段，每段含列表停留/进入/切 tab×2/CTA/返回）→ 同名 `.txt` 计时字幕 → `scripts/video/make_showcase_video.sh` 合成（1080×2382、25fps、烧录字幕）。
- **成片**：`docs/marketplace/assets/showcase_hd.mp4`（89.4s / 19.7MB）；精选 GIF `showcase.gif`（≈10s / 2.1MiB，README 引用）。
- **复现**：`SHOWCASE_SIZE=1080:2382 SHOWCASE_FPS=25 ./scripts/video/make_showcase_video.sh <clips目录> docs/marketplace/assets/showcase_hd.mp4`。
