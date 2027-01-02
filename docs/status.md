# 项目进度与接手说明（motion-nav-x）

> 用途：给接手的智能体/协作者快速对齐。最近更新：2027-01-02（v1.3.0 已发布上线）。

## 一、这是什么
- **motion-nav-x**：uni-app x（蒸汽模式，`vapor:true`，HBuilderX 5.39）的 **canvas 自绘底部导航插件**，10 款动效 variant。
- 路径：`/Users/yyds/Documents/workCode2/motion-nav-x`
- 开源仓库：`git@github.com:WuNai-hub/motion-nav-x.git`（MIT；用 SSH 推送，勿用 token）
- 已上架 DCloud 插件市场：https://ext.dcloud.net.cn/plugin?id=32308 （**v1.3.0**，2027-01-02 更新发布，已上线；v1.0.0 于 2026-12-30 首发，v1.0.1 于 2026-12-31 更新，v1.1.0 / v1.2.0 于 2027-01-01 更新）
- **v1.3.0（已发布上线，2027-01-02）**：`items[].badge / badgeColor / dot` 角标红点 + 主题 `badgeColor / badgeTextColor`（全局 token 共 20 个）；`reselect` 事件；`durationScale` 动效倍率；`safeArea` 安全区适配；`locale="auto"`；内置图标 12→20 枚；内置语言 5→13 种。详情页核验：版本 1.3.0、更新日期 2027-01-02、插件包 116.2KB。详见 `CHANGELOG.md`、`docs/platform-adaptation.md` §v1.3.0。
- **v1.2.0（2027-01-01）**：`iconText` 字符/emoji 图标 + 12 枚内置图标；13 个款级特有色主题 token（glow/halo/lineFar/lens/glassTint/face/tray/tile/cardColors/liner/cone/strip/ink）；`reducedMotion`；`preset="auto"` 跟随系统深浅色；expand 长标签自适应；修复自定义主题 rgba/rgb 颜色解析（spot 变绿 / lens 半黑 / island 亮绿描边）；`iconImage` 明确不支持。

## 二、结构速览
```
uni_modules/dange-mx-bottom-nav/        发布主体（easycom 自动引入 <mx-bottom-nav>）
  components/mx-bottom-nav/
    mx-bottom-nav.uvue    宿主：尺寸/dpr/RES_SCALE 渲染、rAF、点击命中、v-model、props(theme/preset/paused/renderScale)
    nav-{types,math,icons,registry}.uts
    variants/nav-*.uts    10 款确定性绘制（expand/island/line/lens/flip/orbit/drawer/spot/split/ink）
pages/index/index.uvue                  10 款展台（variant/theme/preset/active/auto 参数）
pages/tabbar/index.uvue                  点底栏切内容演示
pages/showcase/{list,scene,detail}       发布视频用的完整演示流程
scripts/perf/                            性能采集（lib.sh + ios/and_measure.sh；锁 /tmp/mx-nav-perf/launch.lock）
scripts/video/make_showcase_video.sh     视频合成
docs/                                     报告/台账/场景/适配/素材清单/发布交接手册
docs/marketplace/                         发布文案、关键词、高清素材、发布 zip
```

## 三、当前状态（关键结论）
- **渲染**：默认 `RES_SCALE=1.0`（高清优先）；低档设备可用 `renderScale` prop 降档。
- **性能**：
  - Android 真机（HONOR REP-AN00 / Android 15 / 60Hz）：动画帧间隔 15.8–16.6ms 全部跟住 vsync，`dumpsys gfxinfo` janky **2.13%**、p95 **12ms**。
  - iOS/Android **模拟器**口径：iOS 稳态中位 15.9–30.2ms（均值 22.7），Android 19.3–25.5ms（均值 21.8，「≤20ms」目标在软件渲染下 blocked）。
  - **iOS 真机未测**（本轮暂缓）：2026-12-31 用户明确暂不测 iOS 真机；HBuilderX vapor 标准基座已用免费 Apple ID 重签（`com.wunai.motionnavx`），后续要测可直接部署。
  - **Android 真机复测（2026-12-31）**：10 款静止态目检通过；10 款动画日志无错误、稳态中位 10.5–10.9ms；10 款点击命中 9 通过，发现并修复 06 orbit 点击失效（PERF-AND-ORBIT-HIT-01）；island 快速连点 / 空白区点击正常；10 款各录屏 + 真实点击 5 槽位逐帧复核（50 次切换）无闪帧、选中态与文案一致。P1/P2 真机排查：页面链路 / 返回键与边缘返回手势 / theme·preset·items·motion·paused·variant 运行时切换 / 键盘 / 前后台 / 字体缩放·深色模式 / 10 款 gfxinfo（janky 0%，p95 5–9ms）/ 冷启动 / 200 连点内存均通过；另发现并修复页面栈首帧导航裁切（PERF-AND-NAV-STACK-SCALE-01）与运行期 renderScale 缩放错乱（PERF-AND-RENDERSCALE-RT-01）。自定义扩展排查：18 个 theme token / preset 优先级 / items 单项矩阵 / 0·1·2·8 项 / 未知图标 / 运行时换主题与 items 均通过，修复 drawer 单项色默认主题不生效、island 选中标签色、paddingX 命中内缩（PERF-CUSTOM-*）。详见 `docs/perf-issues.md`。跨平台适配：Web（Chromium/Safari）、微信小程序、支付宝小程序、鸿蒙（2in1 模拟器）均已通过真实场景运行验证（支付宝修复转场首帧丢绘与 canvas tap 归一化报错；鸿蒙修复画布变换顺序导致图标不显示与 2in1 窗口标题栏点击偏移），新增 `locale` 多语言（zh-Hans/zh-Hant/en/ja/ko）。详见 `docs/platform-adaptation.md`。
- **适配**：13 档矩阵（iPhone SE/16 Pro/16 Pro Max/iPad mini/iPad Pro 11/13 + Android 小屏/原生/大屏/平板/折叠等效/横屏受限），`docs/screen-adaptation.md`。
- **合规**：视觉灵感来自 @xiaxia-motion《10种底部导航UI》第 37 期（MIT），README/listing 已致谢；公开材料不含来源痕迹、无设备标识。

## 四、待办（按优先级）
1. **iOS 真机测评（暂缓：2026-12-31 用户明确本轮不测；签名基座已备好，后续可继续）**：需先用**免费 Apple ID** 完成签名——
   - 方式 A：HBuilderX「运行项目→iOS 设备」窗口选「使用标准基座运行」→「使用 Apple 证书签名」→ 登录 Apple ID 生成证书/描述文件；
   - 方式 B：菜单「发行→制作自定义调试基座」，再在运行窗口选择该基座。
   - 完成后执行：部署（`cli launch app-ios --deviceId <UDID>`，不加 `--iosTarget simulator`）→ 渲染/切换链路（`?auto=1200` 驱动）→ island/line/flip/spot/ink 帧耗时 → 回填 `docs/perf-report.md` §12.5/§12.6 → 提交推送。
   - 细则见 `docs/real-device-checklist.md`。
2. 可选：iOS 版 Showcase 录制（`scripts/video/`，分镜 `docs/showcase-video.md`）。
3. 收尾：撤销曾暴露在聊天中的 GitHub PAT（SSH 已可用）；微信作者通过后知会一声；如需迭代走管理页「发布新版」。

## 五、红线（务必遵守）
- 禁止修改 `/Users/yyds/Documents/workCode2/yueduuniappx` 与 `/Users/yyds/Documents/workCode2/motion-kit-x`；禁止真机之外随意操作他人 App。
- 测量只用授权设备：iPhone 15 真机（`00008120-…`，写入文档时脱敏）、专用 Android AVD `motion-kit-x-pixel`；不要碰 emulator-5558（Pixel）与其它未授权设备。
- 公开材料禁含：复刻/参考来源措辞、设备 UDID/序列号、本机绝对路径、邮箱/Token。
- 交付态必须 `DEBUG_PERF=false`、`DEBUG_LOG=false`；改动文件 lint 0 诊断（`cli lsp lint --file <abs> --project <工程>`，不加 `--platform`）。
- git 只推 SSH remote；提交信息自然（不要出现"中性化/自证"之类痕迹）。

## 六、常用命令
```bash
# iOS 模拟器
"/Applications/HBuilderX.app/Contents/MacOS/cli" launch app-ios --project "$(pwd)" \
  --deviceId "<模拟器UDID>" --iosTarget simulator --pagePath /pages/index/index --pageQuery "variant=island"
# Android 真机/AVD
"/Applications/HBuilderX.app/Contents/MacOS/cli" launch app-android --project "$(pwd)" \
  --deviceId "<serial>" --pagePath /pages/index/index --pageQuery "variant=island&auto=1200"
# 性能采集（真机/模拟器均可，需先 export MX_IOS_UDID / MX_ANDROID_SERIAL / MX_PROJ / MX_AVD_NAME）
source scripts/perf/lib.sh && set_debug true   # 结束前 set_debug false
```
- 启动串行锁：`/tmp/mx-nav-perf/launch.lock`（包装器 `flock`，见 `scripts/perf/README.md`）。

## 七、验收口径（任何后续改动都要满足）
- 默认参数视觉零回归（同条件截图 meanAbs < 0.05，越接近 0 越好）；
- 性能不劣化（真机以「跟住 60Hz vsync、janky<5%」为准；模拟器记录中位并标注负载）；
- lint 0 诊断；DEBUG 复位；文档同步（`docs/perf-report.md` 数据、`docs/screen-adaptation.md` 档位、`docs/status.md` 状态）。

## 八、文档索引
- 总进度：本文档（`docs/status.md`）｜跨平台适配进度：`docs/platform-adaptation.md`
- 性能：`docs/perf-report.md`（含 §13 真机高清化）｜问题台账：`docs/perf-issues.md`
- 场景/扩展：`docs/scenarios-and-extensibility.md`｜适配：`docs/screen-adaptation.md`
- 演示：`docs/tabbar-demo.md`｜视频分镜：`docs/showcase-video.md`｜真机清单：`docs/real-device-checklist.md`
- 发布：`docs/publish-handover.md`｜`docs/plugin-publish-checklist.md`｜`docs/marketplace/listing.md`
