# 真机测评清单（发布前最后一步）

> 目的：拿到**真机**点击链路与帧耗时数据，回填 `docs/perf-report.md`，并据此录制 Showcase 视频、更新上架文案（不得出现「未做真机测试」类表述）。
> 设备标识（UDID/序列号）属环境信息，**不写入公开仓库**；本文档只写设备型号。

## 0. 设备准备（免费 Apple ID 就够）
> 结论：**没有付费开发者账号也能跑真机**。用免费的 Apple ID（Xcode 里叫「个人团队 / Personal Team」）即可为自己签开发证书，不需要 $99/年 的开发者计划。

- **限制（对本工程无影响）**：签名 **7 天有效**（过期重新运行一次即可）；部分能力不可用（推送、iCloud、Wallet、Sign in with Apple、VPN/热点等）——本项目是纯本地 canvas 演示，都不涉及。
- **iPhone 真机步骤**（凭据由用户本人在 HBuilderX/Xcode 完成，本任务不代填）：
  1. **Xcode 登录 Apple ID**：Xcode → Settings → Accounts → 左下 `+` → 登录 Apple ID → 选中出现的「Personal Team」。
  2. **HBuilderX 制作自定义调试基座**：菜单「发行」→「制作自定义调试基座」（标准基座未签名，真机必须用自定义调试基座；首次制作约几分钟）。
  3. **Bundle ID**：`manifest.json → app-ios.distribute.bundleid` 已配置为 `com.wunai.motionnavx`；若该 ID 与你的账号下已有 ID 冲突，改成你自己的反向域名式 ID。
  4. **运行到真机**：菜单「运行 → 运行到手机或模拟器 → 运行到 iOS 真机」（或用 `cli launch app-ios --project <项目路径> --deviceId <iPhone UDID> ...`，**不加** `--iosTarget simulator`）。
  5. **手机上信任证书**：首次安装后若提示不受信任，到 iPhone「设置 → 通用 → VPN与设备管理」信任你的开发者证书。
- **部署命令**：
  - 部署命令：`/Applications/HBuilderX.app/Contents/MacOS/cli launch app-ios --project <项目路径> --deviceId <iPhone UDID> --pagePath /pages/index/index --pageQuery "variant=island"`（不要加 `--iosTarget simulator`）。
- **Android 真机**：插线 + 开启 USB 调试即可，无需证书。

## 1. 渲染与交互验证（两款真机都做）
| 页面 | 检查点 |
|---|---|
| `/pages/showcase/list` | 10 款列表完整、可滚动 |
| `/pages/showcase/scene?variant=<id>` | 场景页渲染；点底栏各 tab 内容切换（5 屏） |
| CTA「下一页」→ `/pages/showcase/detail` | 二级页覆盖 → **底栏隐藏**；返回 → **底栏恢复** |
| `/pages/index/index?scroll=0` / `/pages/tabbar/index` | 常规展台与 tabbar 演示正常 |

- Android 可用 `adb shell input tap x y` 注入点击并截图；iPhone 手动点按 + `xcrun devicectl device capture screenshot --device <UDID> --destination <png>` 截图。
- 证据图存 `docs/preview/device/`（文件名不含 UDID/序列号）。

## 2. 性能复测（真机，DEBUG_PERF 采集）
- 每款 `auto=1200` 采 ≥10s，取**剔首条预热后的末 5 条中位**（与既有口径一致）。
- 建议至少覆盖：island、line、flip、spot、ink（iOS/Android 各一轮）；有真机 GPU 后可复核 RES_SCALE 是否可回调（目前 0.56，若真机清晰度过低可评估 0.62）。
- 同时记录：设备型号、系统版本、宿主负载（`uptime`）、横竖屏。
- 结果写入 `docs/perf-report.md`「真机实测」小节；台账中相应 blocked 项按结论更新或保留原因。

## 3. Showcase 视频拍摄（按 `docs/showcase-video.md` 分镜）
- 设备：真机优先（观感最接近用户）；Android 可 `adb shell screenrecord --time-limit=N`；iPhone 用 `devicectl`/`QuickTime` 录屏。
- 分辨率 ≥1080 宽、30fps、MP4；按分镜逐款录制片段，命名 `NN_<variant>_<镜头>.mp4`，同名 `.txt` 写字幕。
- 合成：`scripts/video/make_showcase_video.sh <片段目录> docs/marketplace/assets/showcase_hd.mp4`。
- 再导一份 GIF（≤2MB，用于 README）：`ffmpeg -i showcase_hd.mp4 -vf "fps=20,scale=720:-1:flags=lanczos,palettegen=stats_mode=full:max_colors=256" palette.png && ffmpeg -i showcase_hd.mp4 -i palette.png -lavfi "fps=20,scale=720:-1:flags=lanczos[x];[x][1:v]paletteuse=dither=sierra2_4a" showcase.gif`。

## 4. 发布前最终核对
- [ ] `docs/perf-report.md` 真机小节已回填；README「验证记录」同步（不含设备标识）。
- [ ] `uni_modules/dange-mx-bottom-nav.zip` 为最新源码（sha256 比对 components）。
- [ ] `docs/marketplace/listing.md` 的平台/性能口径与真机结果一致（不出现「未测/仅模拟器」字样）。
- [ ] 详情页素材高清（HD GIF/PNG/MP4 齐备）。
- [ ] 提交插件市场（用户已确认：真机测完才发）。

## 备注
- 视频合成依赖 `ffmpeg`（本机 `/opt/homebrew/bin/ffmpeg`）与中文字体 `Hiragino Sans GB.ttc`（PingFang.ttc 在本机不存在）。
- 若某平台真机不可用（如 iPhone 无签名）：如实记录该平台仅模拟器口径，并在文案中使用中性措辞（如「持续验证中」），不要声称已真机验证。
