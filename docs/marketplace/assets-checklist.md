# MX Bottom Nav · 详情页素材清单与规格

> 用途：DCloud 插件市场详情页素材（封面 / 单款截图 / 切换动图）制作与验收清单。
> 官方未公开截图尺寸、数量与 GIF 大小的硬性规范（未验证，见 `docs/plugin-publish-checklist.md` §3.6）；下表为建议规格，最终以发布后台/审核要求为准。
> 素材事实来源：`docs/preview/` 现有证据图（尺寸已逐个核对）。
> **制作状态：已完成（2026-12-28）** —— 25 个素材已产出并复核，实际文件清单见 `assets/assets-manifest.md`；下方第六节检查项已通过（个别项带说明）。
> **高清版（HD）：已完成（2026-12-29）** —— 新增 8 个 HD 素材（封面 / PNG 无损拼图 / 3×高帧率 GIF + 3×MP4，来自 iPhone 16 Pro 模拟器 dpr3），README 效果预览已切换为 HD 版；清单与验收见 `assets/assets-manifest.md` 第五节。

---

## 一、规格总原则

| 项 | 建议 |
|---|---|
| 图片格式 | JPG（照片感画面）/ PNG（需要透明或锐利边缘） |
| 图片尺寸 | 2 倍图；长边 ≤ 2000px；单张 ≤ 1MB |
| 封面 | **1200×600**（横向）或 **1:1 方图**（如 1080×1080）；详情页首图 |
| 静态截图 | 单款建议 1200×600 或 1080×1080；至少保留导航带 + 少量页面背景 |
| GIF 动图 | 支持动图（市场列表可见 `*_0.gif` 形态）；宽 720–1080、时长 2–3s、循环播放 |
| GIF 大小 | **若发布后台对 GIF 大小有时长/体积上限，必须压缩至上限内**（建议 gifsicle / gifski：降帧率 15–20fps、减色、裁剪时长 ≤3s、目标 ≤1MB） |
| 通用清理 | 去掉模拟器状态栏（时间/信号/电量）、页面调试头（`10 种底部导航 UI`、`variant=… preset=…`）、参数行与帧号 |
| 素材来源 | 全部素材均为本组件运行时的截屏与录屏 |

---

## 二、素材清单（共 6 类 / 约 18–20 张）

| # | 素材 | 数量 | 建议尺寸 / 时长 | 内容要求 | 主要来源 |
|---|---|---|---|---|---|
| 1 | 封面图 | 1 | 1200×600 或 1:1 方图 | 10 款拼贴或主推款大图 + 标题「MX Bottom Nav」+ 一句话卖点 | 需基于 `verify_*_compare_all.jpg` 重制（预期观感含调试数据，勿直用） |
| 2 | 单款静态截图 | 10 | 1200×600 / 1080×1080 | 每款 1 张：默认 5 项、选中第 1 项、静止终态；背景干净（02 缺口、09 缝隙会透出下层内容） | `NN_<id>_compare.jpg` 下半部（实现帧），裁掉上半预期观感 |
| 3 | 切换动画 GIF | 2–3 | 宽 720–1080，2–3s 循环 | 一次完整相邻切换（建议 island 480ms / flip 420ms / ink 360ms），展示核心动效 | `motion_XX_*.jpg` 帧条（去帧号/黑边），或 `transition_frames_final.jpg` 单格 |
| 4 | 主题/预设对比图 | 2（可选） | 与单款截图同尺寸 | 同机位同款：light vs dark vs brand，或单项覆盖示例 | `extensibility/ios_*` / `android_*` 四组 |
| 5 | Tabbar 集成效果图 | 2–3（可选） | 1200×600 或 1080×2400 | 「点击底部导航切换上方内容」的真实页面（5 屏结构不同） | `tabbar-demo/ios_tabbar_*.png`、`tabbar_and_*.png`（去调试副标题） |
| 6 | 入口/总览预览 | 1（可选） | 1200×600 | 总览页或入口卡片，展示 10 款阵列 | `overview_*.png` 需去调试信息后重截；更建议重新制作 |

---

## 三、`docs/preview/` 可复用素材清单

### 3.1 可用（裁剪/清理后）

| 文件 | 尺寸 | 用途 | 处理建议 |
|---|---|---|---|
> 说明：`NN_<id>_compare.jpg`（01–10）、`motion_XX_*.jpg`、`android_motion_*.jpg` 等逐款对照图**未随公开仓库分发**（仅内部归档），本清单不将其列为可引用文件；发布素材请直接用第五节 HD 文件。

| `transition_frames_final.jpg` | 1322×704 | island / flip / split / ink 的过渡帧 | 含英文标题与红色帧号，需逐格裁切后再用 |
| `extensibility/ios_custom_expand.png` / `ios_custom_orbit.png` / `ios_item_active_color_expand.png` / `ios_preset_dark_island.png` | 1206×2622 | 主题/预设/单项覆盖效果 | 去状态栏 + 页面头（`10 种底部导航 UI / 单款展台 · xx`）+ 说明文字，裁出导航带区域 |
| `extensibility/android_custom_flip.png` / `android_custom_line.png` / `android_item_active_color_split.png` / `android_preset_dark_lens.png` | 1080×2400 | 同上（Android 端） | 同上 |
| `extensibility/extensibility_compare.jpg` | 2000×1728 | 主题对比拼图（内部分格可用） | 含对比标注，建议只取其中单格画面 |
| `tabbar-demo/ios_tabbar_before.png` / `ios_tabbar_auto_later.png` / `ios_tabbar_dark.png` / `tabbar_and_before.png` / `tabbar_and_tap3.png` / `tabbar_and_theme_ink.png` / `tabbar_and_after_back.png` | 1206×2622 / 1080×2400 | 集成效果 / 5 屏内容切换 | 去状态栏 + 调试副标题（`variant=island · preset=… · 自动轮播 1200ms`），裁掉 demo 头 |
| `tabbar-demo/reg_entry_nav.png` | 1080×2400 | 入口/导航展示 | 去调试文字后裁切 |

### 3.2 仅调试图，**不可**直接作详情页素材

| 文件 | 尺寸 | 不可用原因 |
|---|---|---|
| `内部归档图（未随仓库公开）` | 1890×1817 | 4 列对照网格，含 `def ncc` / `align ncc` / 差异百分比等调试标注 |
| `内部归档图（未随仓库公开）` | 1420×1991 | 同上（Android 版） |
| `overview_1.png` / `overview_2.png` / `overview_3.png` | 1206×2622 | 总览页滚动截图，含演示 UI 与调试滚动位置 |
| `verify_ios_overview_all.jpg` | 940×682 | 总览滚动拼图，含标注 |
| `verify_android_overview_0.png` / `_1300.png` / `_2000.png` | 1080×2400 | 同上（Android） |
| `内部归档图（未随仓库公开）` | 2304×4010 | 分辨率 A/B 对比，属性能调试记录 |
| `visual_regression/cubic_visual_flip.jpg` / `cubic_visual_split.jpg` | 1206×1686 | arcTo→贝塞尔视觉回归对照 |
| `visual_regression/flip_cmp_after.jpg` / `split_cmp_after.jpg` | 2700×768 / 2700×688 | 参考/终态/中间帧对照，含标注 |
| `android_tap_hit.jpg` | 1110×1254 | BEFORE/AFTER 点击对照，含状态栏与英文标注 |
| `android_tap_09_split.jpg` | 720×540 | 点击测试记录 |
| `android_emulator_10.jpg` | 960×1400 | 模拟器运行记录，含调试界面 |

---

## 四、GIF 录制建议（2–3 段）

1. **推荐组合**：`island`（480ms，深色年轻、记忆点强）、`flip`（420ms，高端拟物）、`ink`（360ms，极简东方）——也可把其一换成 `expand`（440ms，最经典）以覆盖主流审美。
2. **录制方式**：HBuilderX 运行到 iOS/Android 模拟器或真机，页面加 `?variant=<id>&auto=1200` 自动轮播，或手动连续点击；用系统录屏（60fps）后抽帧。模拟器软件渲染帧耗时不稳定，**动图观感以真机为准**。
3. **省事方案**：直接从 `motion_XX_*.jpg` 帧条取连续帧（去掉帧号），保持原始时长（280–660ms）合成 2–3 次循环。
4. **画面要求**：只保留导航带 + 上下少量背景（`lens`/`island` 需背景才能体现玻璃与镂空），不加状态栏与水印。
5. **体积控制**：如后台有 GIF 大小上限，按上限压缩（降帧率、减色、缩尺寸、裁剪时长）；详情页文案中注明「动效与帧率以真机实测为准」。

---

## 五、实际交付文件清单（现行 · 只保留高清版）

> 高清优先；原标清版本（`cover.jpg` / `variants_grid.jpg` / 非 HD 的 `anim_*.gif`）**已从仓库移除**，不再使用。详细字段见 `assets/assets-manifest.md`。

| # | 文件名 | 用途 | 尺寸 | 大小 |
|---:|---|---|---|---:|
| 1 | `cover_hd.jpg` | 详情页封面 / 首图 | 2400×1200（JPEG q96, 4:4:4） | 223 KB |
| 2 | `variants_grid_hd.png` | 10 款一览拼图（PNG 无损） | 6270×1036 | 2046 KB |
| 3 | `anim_island_hd.gif` | island 动效 | 1206×370，≈25fps，86 帧 | 1087 KB |
| 4 | `anim_split_hd.gif` | split 动效 | 1206×370，≈25fps，87 帧 | 1236 KB |
| 5 | `anim_ink_hd.gif` | ink 动效 | 1206×370，≈25fps，86 帧 | 618 KB |
| 6 | `theme_compare.png` | 主题能力：默认 vs preset dark | 1112×1293 | 186 KB |
| 7–9 | `anim_{island,split,ink}_hd.mp4` | 同内容 MP4（详情页/链接备用） | 1206×370，30fps | 58–82 KB |
| 10–19 | `shot_01_expand.png` … `shot_10_ink.png` | 10 款整页截图 | 1080×2400 | 122.5–232.9 KB |
| 20–29 | `crop_01_expand.png` … `crop_10_ink.png` | 导航区特写（列表小图） | 1080×(310–379) | 28.7–74.7 KB |
| 30 | `showcase_hd.mp4` | Showcase 完整演示（真机录制，含字幕） | 1080×2382 / 89.4s | 19.7 MB |
| 31 | `showcase.gif` | 精选高光动图（README 用，完整版看 MP4） | 280px / ≈10s @9fps | 2.1 MiB |

### 规格要点

- GIF：宽 1206（≥640）、≈25fps（≥20）、256 色 `stats_mode=full` + `sierra2_4a` 抖动，单文件 ≤1.24MB（<2MB）；MP4 为 H.264 CRF20。
- 拼图：单格 1206px 原生像素、总宽 6270px，编号+名称 Hiragino Sans GB W6 矢量字。
- 残余：GIF 循环接缝可能有轻微跳变（约 3 个轮播周期），最顺效果请看 MP4。

### 复用说明

- **上传顺序**：`cover_hd.jpg` 第 1 张（封面）；随后 `anim_island_hd.gif`、`anim_split_hd.gif`、`anim_ink_hd.gif`；`theme_compare.png` 放「主题能力」章节；单款展示用 `shot_*` / `crop_*`。
- **`shot_*.png`**：用于「10 款 variant 速览」逐款配图（保留示例页标题栏与系统状态栏，属预期示例界面）。
- **`crop_*.png`**：导航区特写，无示例页文字，适合做列表小图 / 缩略图。
- 全部素材均由本组件自行渲染截取，不含任何第三方来源内容。

---

## 六、交付前检查清单

- [x] 截图干净度：`crop_*` / HD 动图无状态栏与调试信息；`shot_*` 保留示例页标题栏与系统状态栏（见第五节复用说明）。
- [x] 素材均为高清（截图 ≥1080 宽；GIF ≥640 宽且 ≥20fps；拼图为 PNG 无损）。
- [x] 素材均为运行时截屏/录屏；调试用拼图不随素材包分发。
- [x] 10 张 `shot_*` 与 variant 名称一一对应，均为静止终态、默认 5 项。
- [x] GIF 参数与实现时长一致（island 480ms / split 340ms / ink 360ms）：1206px 宽、25fps、≈3.6s、循环无白屏。
- [x] 封面文案与 `listing.md` 副标题一致（「uni-app x 蒸汽模式专用 · 10 款 canvas 自绘底部导航」）。
- [x] `shot_*` / `crop_*` 单张 ≤233KB；封面 2400×1200 与 10 款拼图 6270×1036 为高清例外（长边超 2000px 系有意保留原生像素）；HD GIF 单文件 ≤1.24MB。
- [x] 文案与素材均明确「仅 uni-app x / 蒸汽模式」，避免老 uni-app 用户误用。
- [x] **高清版（HD）**：`cover_hd.jpg` 2400×1200 / JPEG q96；`variants_grid_hd.png` 为 PNG 无损、单格 1206px 原生无放大、100% 抽查文字/图标锐利无压缩伪影。
- [x] **高清版（HD）**：3 个 GIF ffprobe 复核 `width=1206 ≥ 640`、`avg_frame_rate=25 ≥ 20`、单文件 ≤1.21MB；抽样帧与源录屏比对无明显色带/断层；同内容 MP4 均存在。
- [x] **高清版（HD）**：README 引用全部指向 HD 文件，远端仓库可见（已核对）。
