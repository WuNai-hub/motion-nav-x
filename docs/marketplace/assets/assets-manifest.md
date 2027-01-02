# 详情页素材清单（高清版 · 现行）

> 本目录只保留高清素材。原标清版本（`cover.jpg` / `variants_grid.jpg` / `anim_*.gif` 非 HD）已移除，不再对外使用。
> 单位：像素（px）；大小为当前文件实际值。

## 主素材（README 与发布详情页共用）

| # | 文件 | 用途 | 尺寸 | 帧率/参数 | 大小 |
|---|---|---|---|---|---|
| 1 | `cover_hd.jpg` | 详情页封面 / 首图（改版：右侧 2×5 网格展示 10 款导航特写，列表小缩略图也能看出多款；`scripts/release/make_marketplace_cover.py` 可复现） | 2400×1200 | JPEG q96、4:4:4 无子采样 | 485 KB |
| 2 | `variants_grid_hd.png` | 10 款总览拼图 | 6270×1036 | **PNG 无损**，单格 1206px 原生像素 | 2046 KB |
| 3 | `anim_island_hd.gif` | 切换动效：浮岛让位 | 1206×370 | 25fps、86 帧/3.6s、256 色 sierra2_4a | 1087 KB |
| 4 | `anim_split_hd.gif` | 切换动效：双岛开合 | 1206×370 | 25fps、87 帧/3.6s | 1236 KB |
| 5 | `anim_ink_hd.gif` | 切换动效：墨滴相连 | 1206×370 | 25fps、86 帧/3.6s | 618 KB |
| 6 | `theme_compare.png` | 主题能力（默认 vs preset dark） | 1112×1293 | PNG | 186 KB |

## 插件市场发布包 / 示例工程

| 文件 | 用途 | 位置 | 说明 |
|---|---|---|---|
| `docs/marketplace/dange-mx-bottom-nav.zip` | 插件包（上传「*插件包」） | 仓库 `docs/marketplace/` | 由 `scripts/release/make_marketplace_zip.sh` 重建并 diff 校验，仅含 `uni_modules/dange-mx-bottom-nav/` |
| `docs/marketplace/motion-nav-x-demo.zip` | 示例工程（上传「插件使用示例工程」） | 仓库 `docs/marketplace/` | v1.1.0 起上传；v1.3.0 已按最新源码与示例页重建；顶层目录 `motion-nav-x-demo/`（App.uvue、main.ts、manifest.json、pages.json、uni.scss、pages、common、static、uni_modules、README.md、LICENSE），路径全英文 |

## Showcase 演示视频（Android 真机录制合成）

| 文件 | 内容 | 尺寸/时长 | 参数 | 大小 |
|---|---|---|---|---|
| `showcase_hd.mp4` | 10 款使用场景完整演示（列表→进入场景→切 tab→二级页隐藏→返回恢复） | 1080×2382 / 89.4s | H.264 25fps CRF18，真机 REP-AN00（Android 15，60Hz）录屏 + 烧录字幕 | 19.7 MB |
| `showcase.gif` | 精选高光（每款 ~0.9s，共约 10s） | 280×~638 @9fps | 128→64 色 bayer；**完整动效请观看 MP4** | 2.1 MiB |

> 合成脚本：`scripts/video/make_showcase_video.sh`（支持 `.txt`/`.srt` 字幕）；分镜见 `docs/showcase-video.md`。

## 主题/单款视频（MP4，用于详情页链接/仓库内嵌说明）

| 文件 | 内容 | 尺寸 | 参数 | 大小 |
|---|---|---|---|---|
| `anim_island_hd.mp4` | 同 GIF 3 | 1206×370 | H.264 30fps CRF20 yuv420p faststart | 80 KB |
| `anim_split_hd.mp4` | 同 GIF 4 | 1206×370 | 同上 | 82 KB |
| `anim_ink_hd.mp4` | 同 GIF 5 | 1206×370 | 同上 | 58 KB |

## 单款截图（列表小图 / 详情页逐款展示）

| 文件 | 用途 | 尺寸 | 来源 |
|---|---|---|---|
| `shot_01_expand.png` … `shot_10_ink.png` | 10 款整页截图 | 1080×2400（Android dpr2.625 原生） | 各款静止态 |
| `crop_01_expand.png` … `crop_10_ink.png` | 导航区特写 | 1080×(310–379) | 由整页裁切 |

## 规格与说明

- 动效源：iOS 模拟器（iPhone 16 Pro，dpr3）录屏，ffmpeg `palettegen(stats_mode=full, max_colors=256)` + `paletteuse(dither=sierra2_4a)`，统一 3.6s / ≥20fps、宽 ≥1206。
- 拼图：5 列×2 行，编号 + 名称使用 Hiragino Sans GB（矢量绘制），无有损压缩。
- 残余：GIF 循环接缝处可能有轻微跳变（约 3 个自动轮播周期）；追求最顺可看 MP4。
- README「效果预览」直接引用本目录 HD 文件；插件市场详情页亦使用本套素材。
