# 插件上架交接手册（uni-app 插件市场）

> 用途：当主智能体无法继续操作插件市场后台时，把本文件整份交给接手的智能体（在用户 Edge 内操作）执行上架。
> 最后更新：2027-01-02（已更新发布 v1.3.0）
> 结果：已上线 → https://ext.dcloud.net.cn/plugin?id=32308 （最新 v1.3.0，2027-01-02；v1.0.0 于 2026-12-30 21:54 首发，v1.0.1 于 2026-12-31 更新，v1.1.0 / v1.2.0 于 2027-01-01 更新；预览图 11 张，10 款全覆盖，首图为新封面）
> 更新发布 v1.3.0 记录：2027-01-02 通过 `publish?id=32308&op=update` 更新版本 1.3.0、更新日志（8 条）、插件包（116.2KB）、readme（18.26KB）、示例工程（`motion-nav-x-demo.zip`，172.02KB）；随后在 `op=edit` 页更新简介（98 字，含角标）；详情页 `curl` 核验版本 1.3.0 / 更新日期 2027-01-02 / 简介已更新 / 平台兼容性两张表保持 v1.2.0 终态。
> 更新发布 v1.2.0 记录：2027-01-01 通过 `publish?id=32308&op=update` 更新版本 1.2.0、更新日志（7 条）、插件包（110.1KB）、readme（15.50KB）、示例工程（`motion-nav-x-demo.zip`，163.94KB）；随后在 `op=edit` 页更新简介（99 字，含自定义图标与跟随系统深浅色）；详情页 `curl` 核验版本 1.2.0 / 更新日期 2027-01-01 / 标签 5 个 / 简介已更新 / 平台兼容性两张表保持 v1.1.0 终态。
> 更新发布 v1.1.0 记录：2027-01-01 通过 `publish?id=32308&op=update` 更新版本 1.1.0、更新日志、插件包、readme、示例工程（`motion-nav-x-demo.zip`）与预览截图（首图换新封面）；随后在 `op=edit` 页修正平台兼容性（老版 uni-app 表全部不支持，uni-app x 表勾 Chrome/Safari/鸿蒙/微信/支付宝）与简介。
> 更新发布 v1.0.1 记录：2026-12-31 通过管理页 `publish?id=32308&op=update` 更新插件版本 1.0.1、更新日志、新插件包与 readme；标签因上限 5 个调整为 `底部导航 tabbar uni-appx canvas 动效`；详情页已显示 版本 1.0.1 / 更新日期 2026-12-31。
> **状态：已完成（已发布 / 已上线），2026-12-30 21:54:11（GMT+8）**
> **详情页 URL：https://ext.dcloud.net.cn/plugin?id=32308**（市场记录 ID `32308`，插件 ID `dange-mx-bottom-nav`，未发生重名，无需改 ID）

## 一、当前进度
- **代码/仓库**：已完成并公开在 `https://github.com/WuNai-hub/motion-nav-x`（MIT）。插件主体位于 `uni_modules/dange-mx-bottom-nav/`。
- **发布材料**：全部就绪于 `/Users/yyds/Documents/workCode2/motion-nav-x/docs/marketplace/`
  - 发布包：`docs/marketplace/dange-mx-bottom-nav.zip`
  - 使用说明：`uni_modules/dange-mx-bottom-nav/readme.md`
  - 文案：`docs/marketplace/listing.md`；关键词 `keywords.txt`；素材 `assets/`（高清截图/GIF/MP4）。
- **已完成**：2026-12-30 21:54:11 在 uni-app 插件市场发布成功，后台状态「已上线」，详情页 https://ext.dcloud.net.cn/plugin?id=32308 ；提交即公开，插件不能自助下架，需下架只能邮件 service@dcloud.io。
- **前置状态**：市场后台已登录；表单可由智能体填写；平台强制「插件包」「插件使用说明」两个文件由**真人/真实文件选择器**上传（自动注入 input 不生效）。

## 二、目标
在 `https://ext.dcloud.net.cn/publish` 提交并发布插件 `MX Bottom Nav`，随后回填文档。

## 三、发布字段（照抄）
| 字段 | 值 |
|---|---|
| 分类 | 前端组件 › vue 组件 |
| 插件显示名称 | `MX Bottom Nav` |
| 插件 ID | `dange-mx-bottom-nav`（若提示重复，改为 `dange-mx-bottom-nav-x` 并在文档同步） |
| 简介（≤100汉字） | uni-app x 蒸汽模式 canvas 自绘底部导航：10 款动效、零图片零依赖；支持角标、自定义图标、主题、多语言与跟随深浅色；已适配 App/Web/微信/支付宝小程序/鸿蒙，附场景演示。（v1.3.0 起使用，98 字；v1.2.0 版 99 字已替换） |
| 标签（空格分隔，≤5） | `底部导航 tabbar uni-app x canvas 动效` |
| 价格 | 普通授权版 `0.00`；源码授权版不开启 |
| 插件版本 | `1.0.0`；HBuilderX/cli 最低兼容 `5.39` |
| 更新日志 | 新增：10 款 canvas 自绘底部导航（expand/island/line/lens/flip/orbit/drawer/spot/split/ink）；主题系统（theme/preset/items 覆盖）；默认全分辨率高清渲染与 renderScale prop；Showcase/Tabbar 演示页与多尺寸适配；性能优化与问题修复；MIT 开源。 |
| git 仓库地址 | `https://github.com/WuNai-hub/motion-nav-x` |
| 插件作者 QQ | `645394230` |
| 权限/数据/广告 三栏 | 均填「无」（数据栏可写：无（不采集任何数据，无服务器交互）） |
| 平台（前端平台兼容性折叠块，内有**两张表**：老版 uni-app / uni-app x） | `支持的uni-app版本`只勾 `uni-app x`，最低兼容版本 `5.39`；**uni-app x 表**勾 Chrome、Safari、Android、iOS、鸿蒙、微信小程序、支付宝小程序 = 支持（Android 5.0(21) / iOS 12 沿用），其余保持不确定；**老版 uni-app 表**全部改「不支持」 |
| 旧 uni-app 各端兼容矩阵 | 全部选「不支持」（老版表默认全部「不确定」，v1.1.0 起显式点「不支持」） |
| 特性 | 蒸汽模式=是；宽屏=是；暗黑模式=是；多语言=是（v1.1.0 起）；R8 混淆=否（无该选项可不填） |
| 系统版本 | Android 最低 5.0 / 最高 16.0；iOS 最低 12 / 最高 26 |
| 详情页展示预览图 | 勾选；预览截图从 `docs/marketplace/assets/` 选 **5 张**：`cover_hd.jpg`、`shot_01_expand.png`、`shot_03_line.png`、`shot_05_flip.png`、`shot_10_ink.png`（单张 <1MB、≥480×800；**不要传 variants_grid_hd.png / showcase.gif，超过 1MB 会被拒**） |

## 四、必须真人/真实文件选择器上传的两项
- **\*插件包** → `docs/marketplace/dange-mx-bottom-nav.zip`
- **\*插件使用说明** → `uni_modules/dange-mx-bottom-nav/readme.md`

## 五、合规红线
- 简介/更新日志/使用说明中**不得出现 QQ、微信等第三方联系方式**（会被判导流违规）。
- 视觉风格来源为 @xiaxia-motion《10种底部导航UI》第 37 期（MIT），致谢已在 README/listing 中，保留勿删。
- 提交前复核：日志/截图不含设备序列号/UDID；仓库无敏感信息。

## 六、发布后与文档更新（必做）
1. 到 `https://ext.dcloud.net.cn/manage` 确认记录出现；记录插件详情页 URL。
2. 更新 `docs/plugin-publish-checklist.md`：状态改为「已发布」，写入详情页 URL、发布时间、插件 ID。
3. 更新 `README.md`「发布形态」段：加上市场链接。
4. 更新本文件（handover）：标记已完成并附详情页 URL。
5. 提交并推送（SSH：`git@github.com:WuNai-hub/motion-nav-x.git`，勿用 token）。
6. 回报用户：详情页 URL、状态（公开/审核中）、可见性。

## 七、验收清单
- [x] 「我的插件」出现 `MX Bottom Nav`（状态：已上线，2026-12-30 21:54:11）
- [x] 详情页公开可访问（https://ext.dcloud.net.cn/plugin?id=32308 ），名称/简介/标签/**11 张截图（10 款全覆盖）**/说明正常展示
- [x] 引入方式可用（uni_modules：`dange-mx-bottom-nav`；插件包与说明均「上传成功」）
- [x] 文档状态同步（checklist/README/handover）

> 发布复盘：本机缺 macOS「屏幕录制」授权导致桌面控制无法读写原生文件对话框；改为 Edge 浏览器扩展填表 + 用户在真实文件选择器手动选取文件完成上传。预览截图按交接手册只选 5 张（1 封面 + 01/03/05/10 四款），非 10 款全覆盖；如需覆盖全部 10 款，须另行调整手册口径并在后台「修改插件信息」替换截图。

---

## 八、更新发布流程（v1.0.x，2026-12-31 沉淀）

> 以后每次发新版按此流程走；本次 v1.0.1 已按此完成并上线。

### A. 发布前本地准备（本地同时做零回归复测）
1. 代码修复完成并真机回归通过：全量源文件 `cli lsp lint --file <abs> --project <abs>` **0 诊断**；`DEBUG_PERF=false`、`DEBUG_LOG=false`；默认态截图与修复前基线对比（导航带 `meanAbs` 阈值 0.05）。
2. 升版本号：
   - `manifest.json`：`versionName` → `1.0.x`，`versionCode` → `10x`（1.0.1 用 `101`，1.1.0 用 `110`）。
   - `uni_modules/dange-mx-bottom-nav/package.json`：`version` → `1.0.x`。
3. 写更新日志（不得出现 QQ/微信等联系方式，不得写日期版本）：
   - `uni_modules/dange-mx-bottom-nav/changelog.md` 顶部新增 `## 1.0.x（YYYY-MM-DD）` 与条目（插件包内，会随 zip 上传）。
   - 根 `CHANGELOG.md`：`[Unreleased]` → `## [1.0.x] - YYYY-MM-DD`，底部补 release 链接。
   - `docs/marketplace/listing.md`：同步版本号与「更新记录」说明。
4. 重新打插件包并校验：
   - 推荐直接运行 `scripts/release/make_marketplace_zip.sh`（重建 `docs/marketplace/dange-mx-bottom-nav.zip`、解压 diff 校验与源码一致、打印大小）。
   - 手工命令等价：`cd uni_modules && zip -rq ../docs/marketplace/dange-mx-bottom-nav.zip dange-mx-bottom-nav -x "*.DS_Store" -x "__MACOSX/*"`；包内不得有 `unpackage/ .git/ node_modules/`。
5. 先在本地提交 release 改动（含 zip），发布成功后回填文档再提交并 SSH 推送。

### B. 插件市场更新（Edge 已登录 DCloud 账号）
1. 打开管理更新页：`https://ext.dcloud.net.cn/publish?id=32308&op=update`（插件记录 ID `32308`，ID `dange-mx-bottom-nav`）。
2. 改 `*插件版本` 为 `1.0.x`；`*更新日志` 填本次修复/新增的 markdown 列表（不写版本号日期、不写联系方式）。
3. `*标签` **上限 5 个**（空格分隔），当前固定用：`底部导航 tabbar uni-appx canvas 动效`；注意 `uni-app x` 会被拆成 2 个词导致 6 个而被拒。
4. 滚动到上传区依次上传：
   - `*插件包` → `docs/marketplace/dange-mx-bottom-nav.zip`；等待出现「上传成功」；
   - `插件使用说明` → `uni_modules/dange-mx-bottom-nav/readme.md`；等待出现「上传成功」；
   - `插件使用示例工程` 可选：1.1.0 起上传 `docs/marketplace/motion-nav-x-demo.zip`（完整 uni-app x 演示工程）。
   - 文件选择器操作：点「选择文件」→ 系统面板 `Cmd+Shift+G` → `Cmd+V` 粘贴绝对路径 → `Return` 选中 → 再 `Return` 打开；随后核对网页出现「上传成功」。
5. 滚到页面底部点「保存」→ 按钮变「正在保存...」→ 出现「插件发布成功了…」弹窗即成功，点「好的」。
6. 到详情页 https://ext.dcloud.net.cn/plugin?id=32308 核对：**版本号、更新日期、插件包体积、标签** 均已更新。
7. 回填文档并提交推送（SSH remote `git@github.com:WuNai-hub/motion-nav-x.git`）：
   - `docs/plugin-publish-checklist.md` 顶部新增本版本发布记录；
   - 本文件顶部结果行、`docs/status.md`「已上架」行、`README.md` 发布形态行。
8. 回报用户：新版本号、详情页 URL、核验到的版本/日期。

### C2. v1.1.0 的踩坑备忘（2027-01-01）
- **平台兼容性有两张表**：「前端平台兼容性」折叠块里默认显示的是**老版 uni-app** 表，另有「uni-app x」标签页；勾选前先点开目标表核对行名，勾错表会导致详情页老版行显示 √ 而 uni-app x 行仍是 ×。保存后用 `curl` 抓详情页文本核验。
- **发版后仍可改信息**：`op=update` 用于发新版；改简介/兼容性/截图等用 `op=edit`（或插件列表「修改插件信息」），保存后提示「插件发布成功了」即生效。
- **封面替换**：预览截图缩略图 hover 出现「眼睛 / 刷新」两个图标，点「刷新」→ 系统文件框 `Cmd+Shift+G` 粘贴路径 → 回车 → 点「打开」；进度条走完即上传，保存后详情页首图才更新。
- **示例工程**（`插件使用示例工程`）：zip 顶层为单个工程目录，路径/文件名全英文；本次 `motion-nav-x-demo.zip`（App.uvue / main.ts / manifest.json / pages.json / uni.scss / pages / common / static / uni_modules / README.md / LICENSE）。
- 浏览器在 Mission Control 或别的 App 前台时 CGEvent 点不到 Edge：先 `open -a "Microsoft Edge"` 再操作；`--pageQuery` 之类 CLI 参数与本页无关。
- 「保存」按钮在页面最底部，滚动后位置会变，务必截图定位再点。

### C. 本次 v1.0.1 的踩坑备忘
- 标签超 5 个会弹「标签数量上限为5个，请删减后再提交」，必须先改标签再保存。
- 文件选择器必须用真实系统对话框；直接点网页 input 不会触发上传。
- 浏览器自动化要点：先 `set frontmost` 再发点击/键盘；输入中文用 `pbcopy` + `Cmd+V`；操作前 `screencapture` 确认坐标（滚动后位置会变）。
- 详情页包体积显示 96.9 KB（后台按压缩后口径），上传提示 98.39 KB，属正常差异。
