# motion-nav-x 上架 uni-app 插件市场 · 可执行清单

> 对象：`motion-nav-x`（uni-app x 蒸汽模式，`<canvas>` 2D 自绘底部导航，10 款 variant）
> 目标：以 **开源免费前端组件（uvue 组件）** 形式发布到 DCloud 插件市场（<https://ext.dcloud.net.cn/>）
> 调研日期：2026-12；信息来源以 DCloud 官方文档为主，未能核实的条目已显式标注「未验证」。
> 约束：本文档仅为方案清单，不改动组件/页面源码。

---

## 0.0.4 更新发布 v1.3.0（2027-01-02）

| 项 | 值 |
|---|---|
| 状态 | **已发布 / 已上线**（详情页显示 版本 1.3.0，更新日期 2027-01-02） |
| 插件详情页 URL | https://ext.dcloud.net.cn/plugin?id=32308 |
| 版本 / 更新日期 | `1.3.0` / 2027-01-02（versionCode 130） |
| 详情页核验 | `curl` 抓取详情页确认：版本 1.3.0、更新日期 2027-01-02、插件包体积 116.2KB、更新记录含「1.3.0（2027-01-02）」8 条；平台兼容性两张表保持：老版 uni-app 全 ×，uni-app x 行 Chrome √ Safari √ Android 5.0 iOS 12 鸿蒙 √ 微信小程序 √ 支付宝小程序 √ |
| 上传文件 | 插件包 `docs/marketplace/dange-mx-bottom-nav.zip`（上传提示 117.75 KB，详情页 116.2KB）、使用说明 `uni_modules/dange-mx-bottom-nav/readme.md`（18.26 KB）、示例工程 `docs/marketplace/motion-nav-x-demo.zip`（172.02 KB，已按 v1.3.0 重建） |
| 更新日志 | 8 条 markdown：角标/红点与单项角标色 + 主题 badgeColor/badgeTextColor；`reselect` 事件；`durationScale`；`safeArea`；`locale="auto"`；内置图标 12→20；语言 +8（共 13 种）；示例页调试参数。无版本号日期与联系方式 |
| 简介（发布后修正） | 在 `op=edit` 页改为「uni-app x 蒸汽模式 canvas 自绘底部导航：10 款动效、零图片零依赖；支持角标、自定义图标、主题、多语言与跟随深浅色；已适配 App/Web/微信/支付宝小程序/鸿蒙，附场景演示。」（98 字）；保存后详情页已核验更新 |
| 后台操作 | `https://ext.dcloud.net.cn/publish?id=32308&op=update` 填版本 1.3.0 与更新日志 → 文件选择器依次上传三份文件（均显示「上传成功」）→ 页面底部「保存」→ 弹窗「插件发布成功了」→ 点「好的」 |
| 其他 | 标签、平台兼容性、预览截图、隐私三栏等沿用 v1.2.0 终态未改 |

## 0.0.3 更新发布 v1.2.0（2027-01-01）

| 项 | 值 |
|---|---|
| 状态 | **已发布 / 已上线**（详情页显示 版本 1.2.0，更新日期 2027-01-01） |
| 插件详情页 URL | https://ext.dcloud.net.cn/plugin?id=32308 |
| 版本 / 更新日期 | `1.2.0` / 2027-01-01（versionCode 120） |
| 详情页核验 | `curl` 抓取详情页确认：版本 1.2.0、更新日期 2027-01-01、插件包体积 110.1KB、标签 `底部导航 tabbar uni-appx canvas 动效` 5 个、更新记录含 1.2.0（2027-01-01）；平台兼容性两张表保持：老版 uni-app 全 ×，uni-app x 行 Chrome √ Safari √ Android 5.0 iOS 12 鸿蒙 √ 微信小程序 √ 支付宝小程序 √ |
| 上传文件 | 插件包 `docs/marketplace/dange-mx-bottom-nav.zip`（上传提示 111.60 KB，详情页 110.1KB）、使用说明 `uni_modules/dange-mx-bottom-nav/readme.md`（15.50 KB）、示例工程 `docs/marketplace/motion-nav-x-demo.zip`（163.94 KB，已按 v1.2.0 重建） |
| 更新日志 | 7 条 markdown：iconText 字符/emoji 图标与 12 枚内置图标；13 个款级特有色主题参数；reducedMotion 与 preset=auto；expand 长标签自适应；items 单项覆盖统一；修复自定义主题 rgb()/rgba() 颜色解析（spot/lens/island）；示例页调试参数。无版本号日期与联系方式 |
| 后台操作 | `https://ext.dcloud.net.cn/publish?id=32308&op=update` 填版本 1.2.0 与更新日志 → 文件选择器依次上传三份文件（均显示「上传成功」）→ 页面底部「保存」→ 弹窗「插件发布成功了」→ 点「好的」 |
| 简介（发布后修正） | 在 `op=edit` 页改为「uni-app x 蒸汽模式 canvas 自绘底部导航：10 款动效、零图片零依赖；支持自定义图标、主题颜色、多语言与跟随系统深浅色；已适配 App/Web/微信/支付宝小程序/鸿蒙，附场景演示。」（99 字）；保存后详情页已核验更新，版本/日期/兼容性两张表保持 1.2.0 终态 |
| 其他 | 标签、平台兼容性、预览截图、隐私三栏等沿用 v1.1.0 终态未改 |

## 0.0.2 更新发布 v1.1.0（2027-01-01）

| 项 | 值 |
|---|---|
| 状态 | **已发布 / 已上线**（详情页显示 版本 1.1.0） |
| 插件详情页 URL | https://ext.dcloud.net.cn/plugin?id=32308 |
| 版本 | `1.1.0`（多语言 + Web / 微信小程序 / 支付宝小程序 / 鸿蒙适配） |
| 预览截图（已重传） | 11 张，顺序：`cover_hd.jpg`（主图/首图，2400×1200）→ `shot_01_expand.png`、`shot_02_island.png`、`shot_03_line.png`、`shot_04_lens.png`、`shot_05_flip.png`、`shot_06_orbit.png`、`shot_07_drawer.png`、`shot_08_spot.png`、`shot_09_split.png`、`shot_10_ink.png`（均 1080×2400，单张 <1MB） |
| 上传核验 | 详情页公开可见 版本 1.1.0 与 11 张 `plugin_screens/..._0.jpg` ～ `_10.png`；`_0.jpg` 为封面主图 |
| 后台操作 | 在 `https://ext.dcloud.net.cn/publish?id=32308&op=update` 通过文件选择器逐张重传预览截图后点击「保存」，后台提示「插件发布成功了」 |
| 上传文件 | 插件包 `docs/marketplace/dange-mx-bottom-nav.zip`（102 KB，详情页显示 100.5KB）、使用说明 `uni_modules/dange-mx-bottom-nav/readme.md`（11.27 KB）、**示例工程** `docs/marketplace/motion-nav-x-demo.zip`（152 KB，详情页「示例 → 下载示例项目ZIP」可见） |
| 更新日志 | 6 条 markdown（locale 多语言；Web/微信/支付宝小程序/鸿蒙适配；小程序 canvas/rect/rAF；支付宝转场补绘与 tap 接管；鸿蒙图标变换与 2in1 点击偏移；平台兼容标记），无日期版本与联系方式 |
| 平台兼容性（发布后修正） | 「前端平台兼容性」折叠块内有**两张表**（老版 uni-app / uni-app x），默认显示老版那张。首次保存误把支持项勾在老版表；随后在 `op=edit` 页把老版表全部改为「不支持」、uni-app x 表改为 Chrome/Safari/鸿蒙/微信小程序/支付宝小程序「支持」（Android 5.0 / iOS 12 保留）。现详情页：老版 uni-app 全 ×；uni-app x 行 Chrome √ Safari √ Android 5.0 iOS 12 鸿蒙 √ 微信 √ 支付宝 √；多语言 √ |
| 简介（发布后修正） | 改为「uni-app x 蒸汽模式 canvas 自绘底部导航：10 款动效、零图片零依赖；支持主题、多语言与 renderScale；已适配 App/Web/微信/支付宝小程序/鸿蒙，附场景演示。」（96 字） |
| 其他 | 标签保持 `底部导航 tabbar uni-appx canvas 动效`；普通授权版 0.00、源码授权版不勾；隐私三栏「无」；蒸汽模式/宽屏/暗黑模式/多语言 = 是 |

## 0.0.1 更新发布 v1.0.1（2026-12-31）

| 项 | 值 |
|---|---|
| 状态 | **已发布 / 已上线**（详情页显示 版本 1.0.1，更新日期 2026-12-31） |
| 插件详情页 URL | https://ext.dcloud.net.cn/plugin?id=32308 |
| 版本 / 更新日期 | `1.0.1` / 2026-12-31 |
| 更新日志 | 修复 orbit 点击失效、页面栈首帧导航裁切、运行期 renderScale 缩放、drawer 单项色、island 选中标签色、paddingX 命中内缩，并补充 Android 真机验证记录 |
| 上传文件 | 新 `docs/marketplace/dange-mx-bottom-nav.zip`（98.39 KB，含 1.0.1 源码与 changelog）、`uni_modules/dange-mx-bottom-nav/readme.md`（10.35 KB） |
| 标签 | 后台上限 5 个，调整为 `底部导航 tabbar uni-appx canvas 动效`（原 `uni-app x` 拆成 2 个词导致 6 个被拒） |
| 可见性核验 | 详情页公开显示 版本 1.0.1、更新日期 2026-12-31、插件包体积 96.9 KB、标签 5 个、仓库链接正常 |

## 0.0 发布结果（2026-12-30，v1.0.0）

| 项 | 值 |
|---|---|
| 状态 | **已发布 / 已上线**（公开可访问，无需审核等待） |
| 插件详情页 URL | https://ext.dcloud.net.cn/plugin?id=32308 |
| 市场记录 ID | `32308` |
| 插件 ID | `dange-mx-bottom-nav` |
| 显示名称 / 版本 | `MX Bottom Nav` / `1.0.0`（最新 1.0.1，见 0.0.1） |
| 发布时间 | 2026-12-30 21:54:11（GMT+8） |
| 后台管理页 | https://ext.dcloud.net.cn/manage |
| 上传文件 | `docs/marketplace/dange-mx-bottom-nav.zip`（96.30 KB）、`uni_modules/dange-mx-bottom-nav/readme.md`（10.35 KB） |
| 预览截图 | 5 张（按交接手册：`cover_hd.jpg`、`shot_01_expand.png`、`shot_03_line.png`、`shot_05_flip.png`、`shot_10_ink.png`，均 <1MB） |
| 可见性核验 | 详情页公开打开正常：名称/简介/标签/仓库链接/5 张预览图/使用说明与 @xiaxia-motion 第 37 期 MIT 致谢均正常展示；后台「我的插件」显示「已上线」 |

---

## 0. 一句话结论

当前仓库是一个**可直接运行的 uni-app x 演示工程**；2026-12-28 已完成发布骨架回填（`plugin-skeleton/`）：`package.json`、插件版 `readme.md`、`changelog.md`、`license.md`、根 `LICENSE` 均已就位；**同日已完成 uni_modules 落位**：`components/mx-bottom-nav/**` 整体迁入 `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/`，工程级 `components/` 已删除；**同日完成双端运行时复验（PASS）**，`docs/marketplace/` 详情页素材与文案亦已交付。剩余工作集中在：官方核对插件 ID 唯一性、真实仓库地址、联系方式、发布界面 `dcloudext.type` 核对与真机兼容矩阵复核。

### uni_modules 落位执行记录（2026-12-28）

| 项 | 结果 |
|---|---|
| 插件目录 | `uni_modules/dange-mx-bottom-nav/`（= 插件 ID） |
| 元文件 | `package.json`（去注释后为合法 JSON，`python json.loads` 校验通过）、`readme.md`、`changelog.md`、`license.md`（MIT） |
| 源码位置 | `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/`（宿主 + nav-types/math/icons/registry + variants/10 款，共 16 文件） |
| 工程级副本 | `components/mx-bottom-nav/` → 已删除（删前确认目录仅含该组件，无其它文件），消除 easycom 双份冲突 |
| 引用同步 | 全仓 `components/mx-bottom-nav` → `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav`（pages / README / PROGRESS / docs / scripts/perf） |
| 目录红线 | 插件目录内无 `manifest.json / pages.json / App.vue(App.uvue) / main.ts(main.js) / uni.scss / unpackage / .git / node_modules` |

### 决策状态（2026-12-28 已定）

| 决策项 | 结论 |
|---|---|
| 开源协议 | **MIT**（根 `LICENSE` 已新增，Copyright (c) 2026 蛋哥） |
| 作者 | 显示名 **蛋哥**，英文 ID **dange**（≥2 字符，仅英文数字） |
| 插件 ID / 目录名 | **`dange-mx-bottom-nav`**（暂定，待官方唯一性核对） |
| 插件显示名 | **MX Bottom Nav** |
| 仓库地址 | **`github:WuNai-hub/motion-nav-x`**（暂定） |
| 是否收费 | **免费**（普通授权版 / 源码版均 0.00 元） |
| 版本 | **1.0.0**（首版） |
| uni_modules 落位 | **已执行（2026-12-28）**：源码位于 `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/`；工程级 `components/` 已删除；详见上方「uni_modules 落位执行记录」 |

> 仍待用户决策/执行：官方 ID 唯一性、真实仓库地址、联系方式、发布界面 `dcloudext.type` 核对、真机兼容矩阵复核。

---

## 已发布（2026-12-30）

- 详情页：https://ext.dcloud.net.cn/plugin?id=32308 （MX Bottom Nav v1.0.0，状态：已上线；预览图 11 张，10 款全覆盖）
- 管理入口：https://ext.dcloud.net.cn/manage ；插件 ID：dange-mx-bottom-nav

## 发布就绪核对表（2026-12-28，历史）

### 已就绪
- [x] **uni_modules 落位**：源码位于 `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/`（16 文件），工程级 `components/` 已删除，全仓引用已同步（见上「uni_modules 落位执行记录」）。
- [x] **运行时复验 PASS**：总览、tabbar、单款 `expand` 三个入口，iOS + Android 双端各跑通；easycom 唯一解析 `mx-bottom-nav`（来自 uni_modules），编译 / 运行 **0 错误**。
- [x] **详情页素材 / 文案**：`docs/marketplace/`（`listing.md`、`keywords.txt`、`assets-checklist.md`）+ `docs/marketplace/assets/`（25 个素材：cover 1 + shot 10 + crop 10 + anim 3 + theme_compare 1，详见 `assets/assets-manifest.md`）。
- [x] **交付态**：`DEBUG_PERF=false` / `DEBUG_LOG=false`（`mx-bottom-nav.uvue` L70/L71）；终检 `cli lsp lint` 19 个 `.uts/.uvue` 文件 **0 诊断**。

### 仍需你确认
- 插件 ID **`dange-mx-bottom-nav`** 在 DCloud 插件市场的唯一性（官方后台核对）。
- **真实仓库地址**：`repository` 现占位 `github:WuNai-hub/motion-nav-x`。
- **联系方式**：`dcloudext.contact.qq` 当前为空。
- 发布界面核对 **`dcloudext.type`**：uvue 组件的确切字符串（package.json 现为 `component-uvue`，未获官方确认，以下拉项实际选项为准）。
- **平台兼容矩阵（已更新）**：App Android / iOS（模拟器；Android 另完成真机复测）、Web（Chrome / Safari）、微信小程序、支付宝小程序均已实测并标 `√`；HarmonyOS 因缺 DevEco Studio 工具链未验证，标 `x`。`minVersion` / `extVersion` 可在真机复核后再定稿。

### 发布动作步骤
1. 用 HBuilderX 打开 `uni_modules/dange-mx-bottom-nav`（确认活动工程为 `motion-nav-x`）。
2. 右键该目录 →「**发布到插件市场**」；或登录 <https://ext.dcloud.net.cn/> 网页端提交。
3. 填写：分类（前端组件 / uvue 组件）、标题、副标题、简介 / 详情页文案、标签（≤5）、截图与 GIF、repository、联系方式。
4. 核对发布界面的 `dcloudext.type` 实际选项与平台兼容声明后提交（uts 插件免审；前端组件是否免审以官方 / 发布界面为准）。

---

## 一、发布流程与材料清单（账号 → 开发 → 打包 → 提交 → 审核 → 上架）

| # | 步骤 | 要做的事 | 关键要求（来源见文末） | 状态 |
|---|---|---|---|---|
| 1 | 注册开发者账号 | 在 <https://dev.dcloud.net.cn/> 注册 DCloud 账号，并用 **HBuilderX 登录**同一账号 | 插件上传依赖 HBuilderX 登录态；发布/提现相关能力要求**实名认证**（官方表述见 uni-push 文档「通过实名认证后」）[注1] | ⬜ 待办 |
| 2 | 实名认证 | 个人/企业实名认证（为后续赞赏、销售、提现预留；纯免费开源插件是否强制未明） | 官方未在发布指南正文强制写「必须实名」；但账号体系与购买/试用绑定 appid，建议完成 [注1] | ⬜ 待办 |
| 3 | 建插件目录 | 在工程内新建 `uni_modules/<plugin_id>/`，把组件迁入 | 目录名 = 插件 ID，格式 `作者ID-插件英文名称`；作者 ID ≥2 字符，禁用 `DCloud`/`uni` 关键字，仅英文数字 | ✅ 已建 `uni_modules/dange-mx-bottom-nav/`（2026-12-28） |
| 4 | 迁组件 + uts | `components/mx-bottom-nav/**` 整体移入插件目录；`nav-*.uts` 随宿主一起保留相对引用 | 插件目录**不允许** `manifest.json / pages.json / App.vue(uvue) / main.js(uts) / uni.scss`；组件不能含根级工程文件 | ✅ 已迁移（16 文件），工程级 `components/` 已删除 |
| 5 | 写 `package.json` | 按第三节模板补齐字段 | `id/displayName/version/description/keywords/repository/engines/dcloudext/uni_modules` 均必填 | ✅ 骨架已回填（MIT/免费/dange） |
| 6 | 平台兼容声明 | `uni_modules.platforms.client["uni-app-x"]` 按实测勾选；`dcloudext.vapor = "√"` | HBuilderX 4.71+ 新规范：`√`支持 / `x`不支持 / `-`不确定 | ✅ 已按实测更新（Web / 微信 / 支付宝 `√`，鸿蒙 `x`，多语言 `√`）；下一版发布时一并带上 |
| 7 | 隐私/权限声明 | 填 `dcloudext.declaration.{ads,data,permissions}` | **必填**；本项目无三方 SDK，可写「无 / 插件不采集任何数据 / 无」 | ✅ 骨架已填 |
| 8 | 补文档 | `readme.md`、`changelog.md`、`license.md`、根仓 `LICENSE` | `license.md` 为「插件使用协议说明」，`readme.md` 为插件文档，均为 uni_modules 约定文件名（非强制，但强烈建议） | ✅ 均已就位（骨架内 + 根 LICENSE） |
| 9 | 本地验证 | 在**独立空工程**里用 HBuilderX 导入该 uni_modules，跑 Android / iOS（+ 可选鸿蒙/Web） | 插件必须在「使用者工程」可用，而非只在演示工程可用 | ⬜ 待办 |
| 10 | 打包/提交 | HBuilderX 中右键 `uni_modules/<id>` → 发布到插件市场（或 ext.dcloud.net.cn 网页端） | 免费插件同样走此入口；zip 不得含 `unpackage/`、`.git/`、`node_modules/` | ⬜ 待办 |
| 11 | 填详情页 | 标题/简介/标签(≤5)/截图/动图/示例代码/API 表/GitHub 链接 | 详情页由发布向导生成；GitHub 地址写入 `package.json.repository` | ⬜ 待办 |
| 12 | 审核 → 上架 | 前端组件类按官方流程等待审核（见风险 §5.4） | 官方正文明确「uni-app 原生 SDK 及 web 项目」发布后需审核；**uts 插件明确免审核、更新免审核** | ⬜ 待办 |

**插件分类怎么选（已核实）**：本项目属于 **前端组件**，其下细分「vue 组件 / uvue 组件 / nvue 组件 / 小程序自定义组件」（来源：publish.html）。uvue 组件对应 `dcloudext.type` 的**确切字符串未在本次抓取内容中列出**（已知 vue 为 `component-vue`），发布前请以 HBuilderX 发布界面下拉项为准 —— **未验证**。

**是否支持开源免费（已核实）**：支持。官方明确「只有 uniCloud 插件和 App 原生或 uts 插件支持付费，其他类型插件不能设价格」；前端组件可设「普通授权版 0.00 元」即为免费。`license.md` 在 uni_modules 目录规范中列为可选的「插件使用协议说明」，并非强制，但开源项目应自带许可。来源：publish.html、plugin-ext-introduction.html。

---

## 二、建议的仓库目录结构

### 2.1 插件包（发布主体）

```
uni_modules/
└── yyds-mx-bottom-nav/            # ← 插件 ID = 目录名（示例作者ID=yyds，最终由你定）
    ├── package.json               # ★必填：插件元信息 + dcloudext + uni_modules
    ├── readme.md                  # ★插件文档（中文优先，可附英文）
    ├── changelog.md               # ★更新记录
    ├── license.md                 # 插件使用协议说明（可指向 LICENSE）
    ├── components/
    │   └── mx-bottom-nav/
    │       ├── mx-bottom-nav.uvue
    │       ├── nav-types.uts
    │       ├── nav-math.uts
    │       ├── nav-icons.uts
    │       ├── nav-registry.uts
    │       └── variants/nav-{expand,island,line,lens,flip,orbit,drawer,spot,split,ink}.uts
    ├── pages/                     # 可选：演示页（配合 pages_init.json 自动注册）
    │   └── demo/demo.uvue
    ├── static/                    # 插件内静态资源（当前组件零图片，可留空/不放）
    └── pages_init.json            # 可选：把演示页注册进使用者 pages.json（HX 3.5.0+）
```

要点：
- **插件目录内不放** `manifest.json / pages.json / App.uvue / main.ts / uni.scss`（规范明示不支持）。
- 组件 uts 与 uvue 同目录、以相对路径互相引用，符合「uni_modules 下复制一遍 uni-app 目录结构」的定位。**该做法在免费组件中的编译可用性需在 HBuilderX 中实测确认**（见风险 §5.5）。
- 若希望使用者 `import { ... } from '@/uni_modules/yyds-mx-bottom-nav'` 直接拿到类型/常量，需在插件根目录加 `index.uts` 统一导出；仅使用 `<mx-bottom-nav>` 标签时可不做（easycom 自动识别）。

### 2.2 演示工程（示例/体验用）

建议与插件包**并存于同一仓库**（这也是大多数高星组件的做法）：

```
motion-nav-x/                     # 仓库根（保留现有工程，作为示例/展台）
├── manifest.json  pages.json  App.uvue  main.ts  uni.scss   # 工程壳，保留
├── pages/index/index.uvue        # 现有 10 款总览展台（示例页，改为从 uni_modules 引入组件）
├── uni_modules/dange-mx-bottom-nav/    # ★发布主体（2026-12-28 已落位）
│   └── components/mx-bottom-nav/
├── docs/preview/                 # 现有对照图，可直接挑作详情页素材
├── screenshots/                  # ★新增：详情页专用截图（精修、去调试 UI）
├── LICENSE                       # ★新增：开源协议
└── README.md                     # 工程 README（保留）
```

> 注意：同名组件双份会触发 easycom 冲突提示。**已于 2026-12-28 采用方案 (a)**：删除工程级 `components/`，示例页只从 `uni_modules` 引入，让示例工程本身就是「插件用法示范」。

---

## 三、需新增文件清单

### 3.1 `LICENSE`（根仓库 + 建议同步一份到插件目录）

选型建议：

| 协议 | 适用场景 | 备注 |
|---|---|---|
| **MIT**（推荐） | 想最大化 adoption，允许闭源商用、只需保留版权声明 | 与「开源免费组件」最常见组合；DCloud 插件市场中大量免费组件采用 |
| **Apache-2.0** | 想明确授予专利权、防止二次封装侵权 | uni-app / uni-app x 引擎本身的开源部分即 Apache-2.0（来源：DCloud 产品使用许可说明 ask.dcloud.net.cn/m/article/35623、github.com/dcloudio/uni-app/blob/master/license） |
| MPL-2.0 | 弱 copyleft，文件级开源义务 | 不推荐给 UI 组件，理解成本高 |

> 已定：**MIT**（2026-12-28）。根目录已放 `LICENSE`；`plugin-skeleton/uni_modules/dange-mx-bottom-nav/license.md` 写明 MIT 与版权人蛋哥（dange），并保留 Apache-2.0 全文作为未选备用。

### 3.2 `uni_modules/<id>/package.json` 模板（字段以 HBuilderX 4.71+ 新规范为准）

```jsonc
{
  "id": "yyds-mx-bottom-nav",              // 必填：作者ID-插件英文名
  "displayName": "MX Bottom Nav",          // 必填：市场显示名
  "version": "1.0.0",                      // 必填：语义化版本，每次发布递增
  "description": "uni-app x 蒸汽模式 canvas 自绘底部导航，10 款动效 variant",
  "keywords": ["底部导航", "tabbar", "canvas", "蒸汽模式", "uni-app x"], // ≤5
  "repository": "github:<你的账号>/motion-nav-x",
  "engines": {
    "HBuilderX": "^5.39.0",
    "uni-app": "^4.1.0",
    "uni-app-x": "^5.39.0"
  },
  "dcloudext": {
    "category": ["前端组件", "通用组件"],   // 若 HBuilderX 发布界面已选分类，此项可不填
    "type": "component-uvue",             // ⚠️ 未验证：以发布界面实际选项为准
    "sale": { "regular": { "price": "0.00" }, "sourcecode": { "price": "0.00" } },
    "contact": { "qq": "" },              // 审核沟通用，建议留可联系渠道
    "declaration": {
      "ads": "无",
      "data": "插件不采集任何数据，不访问网络",
      "permissions": "无"
    },
    "vapor": "√",                         // ★蒸汽模式支持标记（HBuilderX 4.71+）
    "npmurl": ""
  },
  "uni_modules": {
    "dependencies": [],
    "platforms": {
      "client": {
        "uni-app": {
          "vue": { "vue2": "x", "vue3": "x" },
          "web": { "safari": "-", "chrome": "-" },
          "app": { "vue": "x", "nvue": "x", "android": "x", "ios": "x", "harmony": "x" },
          "mp": { "weixin": "x", "alipay": "x", "toutiao": "x", "baidu": "x", "kuaishou": "x", "jd": "x", "harmony": "x", "qq": "x", "lark": "x" }
        },
        "uni-app-x": {
          "web": { "safari": "-", "chrome": "-" },
          "app": {
            "android": { "minVersion": "5.0", "extVersion": "1.0.0" },
            "ios":     { "minVersion": "12.0", "extVersion": "1.0.0" },
            "harmony": "x"
          },
          "mp": { "weixin": "x" }
        }
      }
    },
    "treeShaking": { "app": { "android": true, "ios": true, "harmony": false }, "web": false }
  }
}
```

> 上表的 `√ / x / -` 取值**只是占位**，必须按真机实测结果改；`minVersion` 也需实测（iOS 的 backdrop-filter 相关款对系统版本有要求）。
> 兼容性规范来源：<https://uniapp.dcloud.net.cn/plugin/uni_modules.html#new-platform>（HBuilderX 4.71 起）。旧版 `y/n/u` 写法会被市场自动转换，但建议直接用新版。

### 3.3 `changelog.md`

参考高星插件的「更新记录」样式（如 Uni ECharts 2.5.4 / uView Pro 0.6.24 均按 `版本(日期) + 变更` 分段）：

```markdown
## 1.0.0（2026-12-xx）
- 首版：10 款 canvas 自绘底部导航（expand / island / line / lens / flip / orbit / drawer / spot / split / ink）
- 支持 v-model、change 事件、motion 开关
```

### 3.4 隐私政策 / 权限说明

- 插件层：已并入 `package.json.dcloudext.declaration`（必填三项）。
- App 层（提醒）：若使用者把本组件打进 App 上架，按中国法规需在 **App 自己的隐私政策**中说明；DCloud 引擎自身也要求在其 App 隐私协议中加入引擎条款（来源：DCloud 产品使用许可说明）。本项目不申请任何系统权限、不联网，属最简情形。

### 3.5 `README.md` 章节模板（插件版）

建议章节顺序（对齐 uView Pro X / Uni ECharts 等详情页结构）：

1. 一句话简介 + 特性 bullet（canvas 自绘、零图片、10 款、蒸汽模式）
2. 平台兼容性表（uni-app x：Android/iOS/鸿蒙；Web/小程序标「未验证/不支持」）
3. 效果预览（截图 + **动图 GIF**：切换动画是本品最大卖点，务必放）
4. 安装（HBuilderX 导入 uni_modules / 手动拷贝目录）
5. 快速上手（3 行示例）
6. Props / Events / Types 表
7. 10 款 variant 速览表（复用现有 README 的表格）
8. 按需主题/自定义：`theme`（18 token）/ `preset` / `items` 单项覆盖均已支持；不传参时保持各款默认配色（零回归），文案可强调「换色无需改源码」
9. 已知限制（固定 5 项、图标为手绘矢量近似、04 毛玻璃仅 iOS/Web、性能为模拟器口径）
10. 许可证 / 交流群 / 更新日志链接

### 3.6 截图 / 动图规格

- 官方**未公开**截图尺寸与数量的硬性规范（未验证）。参考同类详情页实际形态：列表页与详情页均以横向截图为主，首图为封面，**数量 5~10 张**常见，且**支持 GIF 动图**（ext 列表出现 `*_0.gif` 形式的封面，来源：ext.dcloud.net.cn 首页）。
- 建议：封面 1 张（总览拼图或单款大图）+ 10 款各 1 张静态 + 2~3 段**切换动画 GIF**；图片建议 2 倍图、长边 ≤ 2000px、单张 ≤ 1MB。
- 现有 `docs/preview/` 已有 30+ 张对照图与动画截帧拼图，可挑选/二次裁切，但需**去掉调试信息、模拟器状态栏**。

---

## 四、分阶段 TODO

### P0 · 发布阻塞项（不做无法上架）

> 进度（2026-12-28）：文档/骨架类已完成；账号、真机、发布仍待办。骨架位置统一为 `plugin-skeleton/uni_modules/dange-mx-bottom-nav/`。

- [ ] 注册 DCloud 账号并完成 HBuilderX 登录（如需变现再补实名认证）
- [x] 确定插件 ID（`dange-mx-bottom-nav`）与插件显示名（`MX Bottom Nav`）——占位待官方唯一性核对
- [x] 建立发布骨架目录 `plugin-skeleton/uni_modules/dange-mx-bottom-nav/`
- [x] **uni_modules 落位（2026-12-28）**：`components/mx-bottom-nav/**` → `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/`；工程级 `components/` 已删除；全仓引用已同步；插件目录卫生检查通过
- [x] 插件骨架内不含 `manifest.json / pages.json / App.uvue / main.ts / uni.scss`（工程壳保留在仓库根）
- [x] 编写 `package.json`（含 `dcloudext`、`uni_modules.platforms`、`declaration`、`vapor`）→ `plugin-skeleton/.../package.json`
- [x] 添加 `LICENSE`（**MIT**）→ 仓库根 `LICENSE`
- [x] 添加插件版 `readme.md`（中文，含 Props/Events/variant/主题表）→ `plugin-skeleton/.../readme.md`
- [x] 添加 `changelog.md`（1.0.0 草案）→ `plugin-skeleton/.../changelog.md`
- [x] 添加 `license.md`（MIT + 版权人蛋哥(dange)）→ `plugin-skeleton/.../license.md`
- [x] **运行时复验（2026-12-28）**：总览 / tabbar / 单款 `expand`，iOS + Android 双端 PASS，easycom 唯一解析、0 错误
- [x] **详情页素材与文案（2026-12-28）**：`docs/marketplace/listing.md` + `keywords.txt` + `assets/`（25 个素材）
- [ ] 在独立空工程中导入 uni_modules 验证可用（Android + iOS 真机）
- [ ] HBuilderX 右键发布 → 填详情页（截图/动图/标签 ≤5/repository）→ 提交审核

### P1 · 体验项（影响下载转化与评分）

- [ ] 制作封面图与 2~3 段切换动画 GIF
- [ ] 补齐 10 款的静态截图（去调试 UI、统一背景）
- [ ] 提供 `pages/` + `pages_init.json` 让使用者一键看到演示页（可选）
- [ ] 插件版 README 增加英文版（或双语段落）
- [ ] GitHub/GitCode 仓库公开化（`repository` 字段 + 详情页外链），处理 `.gitignore` 确保 `unpackage/` 不入库
- [ ] 增加根 `index.uts` 统一导出类型/常量（方便 TS 用户获得提示）
- [ ] 视需要补 `mx-bottom-nav.easycom.json`（属性提示；付费加密时才必需，免费可选）
- [ ] 详情页写明「仅 uni-app x / 蒸汽模式可用」，避免老 uni-app 用户误购/误用

### P2 · 运营项（上架后）

- [ ] 挂交流群/客服方式（`dcloudext.contact.qq` 或详情页）
- [ ] 制定版本节奏与 CHANGELOG 规范（语义化版本）
- [ ] 收集 issue、定期更新并重新发布（前端组件更新同样走发布流程）
- [ ] 参与插件大赛/投稿等官方活动（可选）
- [ ] 若未来考虑收费：前端组件付费仅支持 uni-app x + uni_modules + easycom，且会**自动加密** vue/uvue/uts/js/ts，需评估对开源策略的影响（来源：publish.html「付费前端插件」）

---

## 五、风险与注意事项

### 5.1 平台边界：只对 uni-app x（且多为蒸汽模式）有效
- 本组件依赖 `<canvas>` 2D、`requestAnimationFrame`、UTS、`getCurrentInstance()`，并针对 **vapor（蒸汽模式）** 的渲染特性做过适配（如 transform-origin 不生效→改用外层 view）。
- 详情页应**显式声明仅支持 uni-app x**；老 uni-app（vue/nvue）及小程序/Web 很可能不可用。DCloud 已公告老版 uni-app 的 App 平台将在 2027 年初停止维护（第三方解读，非本次核心依据），因此插件定位应锁定 uni-app x，不必为老平台兜底。
- `dcloudext.vapor = "√"` 是 4.71+ 新增字段，用于标识蒸汽模式支持；老版本 HBuilderX 发布时需留意字段被忽略。

### 5.2 兼容性声明必须诚实
`uni_modules.platforms` 里的 `√/x/-` 会直接展示给使用者。当前仓库只在 iOS 模拟器与 Android 模拟器验证过；**HarmonyOS、Web、各小程序均未验证**（现有 README 亦如此写）。因此这些项应填 `-`（未验证）或实测后填，**不要凭 uvue 跨端能力想当然填 √**。若只对 Android/iOS 填 `√`，需在详情页注明「其他平台未适配」。

### 5.3 功能/视觉的已知短板要前置披露
- 04 磨砂透镜的真模糊只在 **iOS/Web** 由原生 `backdrop-filter` 提供，Android 回退为 canvas 半透明玻璃底。
- 03/08/10 的部分特效为近似模型；图标为手绘矢量，细节比例按各款适配（~1–3px 级差异）。
- **固定 5 项布局**：items 数量非 5 时槽位均分，但 02/05/06/07/09/10 的装饰几何按 5 项设计 —— 这是最容易被评价区质疑的点。
- 性能数据来自**模拟器**，Android 未达 ≤20ms 目标（blocked）；冷启动首次动画有 1–3s 预热停顿。不要把这些当作真机指标宣传。

### 5.4 审核不确定性
- 官方正文明确：**uts 插件更新免审核**、**uni-app 原生 SDK 及 web 项目类发布后需审核**；本项目属**前端组件（uvue）**，是否免审未在官方正文中明确 —— 发布前请在 HBuilderX 发布界面或 DCloud 官方支持渠道确认。
- 前端组件**若将来改为付费**，会启用云编译加密（加密 vue/uvue/uts/js/ts），这与「开源」冲突，需提前决策。

### 5.5 包结构落地的两个待验证点
1. **uvue 组件内嵌 uts 子模块**：uni_modules 规范中 `utssdk` 主要面向独立 UTS 插件；组件级 uts 与 uvue 同目录并用相对路径互引是否在所有目标平台都能编译，**尚未在本项目以外的工程验证**。建议在空工程分别跑 `app-android / app-ios` 确认。
   - 落位后静态检查（2026-12-28）：对新路径 15 个 `.uts/.uvue` + 变更页面逐个 `cli lsp lint --project motion-nav-x`，全部 `No diagnostics found`。
   - **运行时复验已 PASS（2026-12-28）**：HBuilderX 活动工程切回 `motion-nav-x` 后，总览 / tabbar / 单款 `expand` 三入口在 iOS + Android 双端跑通，easycom 从 uni_modules 唯一解析 `mx-bottom-nav`，0 错误。
2. **easycom 命名冲突**：~~若同时保留仓库级 `components/mx-bottom-nav` 与 `uni_modules/.../components/mx-bottom-nav`，编译期可能报组件冲突~~（已于 2026-12-28 按方案 (a) 处理：删除工程级 `components/`，仅保留 `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav`）。

### 5.6 合规与许可
- 本项目不含广告、不采集数据、不申请权限，`declaration` 三项可如实填「无」。
- 使用 DCloud 引擎打包的**宿主 App** 需遵守引擎隐私条款；插件作者无需为使用者的 App 隐私政策负责，但应在文档中提示。
- 若选择 MIT/Apache-2.0，需在源码文件头或文档中保留版权与许可声明；`.uts` 源码头部注释建议统一追加一行许可说明（注意：改源码超出本次范围，属后续动作）。

### 5.7 维护成本
- 10 款 variant × 每款独立 spec/命中中心，扩展第 11 款需改 `nav-registry.uts`；开源后 issue/兼容性咨询会成为长期负担，建议先写好 CONTRIBUTING 与 FAQ。
- HBuilderX 版本演进快（vapor 字段、平台兼容性规范均在近两年多次变更），package.json 中的 `engines`/平台声明需随版本复核。

---

## 六、来源清单

**官方（DCloud）**
- 制作和发布插件指南（分类、目录规范、ID 规范、打包注意、uts 免审、付费规则、审核说明）：<https://uniapp.dcloud.net.cn/plugin/publish.html>
- uni_modules 文档（目录结构、`license.md/readme.md/changelog.md`、`package.json` 字段、HBuilderX 4.71 平台兼容性新规范）：<https://uniapp.dcloud.net.cn/plugin/uni_modules.html>
- 插件分类总览与变现机制：<https://uniapp.dcloud.net.cn/plugin/plugin-ext-introduction.html>
- 组件属性提示配置（`*.easycom.json`，付费加密相关）：<https://uniapp.dcloud.net.cn/plugin/components-config.html>
- DCloud 插件市场首页（截图/GIF 形态、分类、免费/付费榜）：<https://ext.dcloud.net.cn/>
- 同类产品详情页（结构参考）：
  - uView Pro X（uni-app x 蒸汽模式 UI 库，前端组件）：<https://ext.dcloud.net.cn/plugin?id=30343>
  - Uni ECharts（更新记录/兼容性表样式）：<https://ext.dcloud.net.cn/plugin?id=22035>
  - 自定义 tabbar（底部导航同类，前端组件）：<https://ext.dcloud.net.cn/plugin?id=13167>
  - tabbar 自定义底部标签栏：<https://ext.dcloud.net.cn/plugin?id=5593>
- DCloud 产品使用许可说明（uni-app 引擎开源部分为 Apache-2.0；App 隐私条款）：<https://ask.dcloud.net.cn/m/article/35623>
- uni-app 引擎许可证原文：<https://github.com/dcloudio/uni-app/blob/master/license>
- 实名认证相关表述（「通过实名认证后」进入控制台）：<https://uniapp.dcloud.net.cn/unipush-v2.html>
- uvue 概述（uvue 语法与 easycom）：<https://doc.dcloud.net.cn/uni-app-x/vue/>

**第三方（可信度较低，仅作旁证）**
- 「注册和实名认证 dcloud 开发者」流程帖：<https://blog.csdn.net/qq_41956789/article/details/103806732> —— 非官方，仅说明账号体系存在实名认证环节。

**未验证事项汇总（如实标注）**
1. `dcloudext.type` 中 uvue 组件的**确切字符串**（已知 vue 组件为 `component-vue`）。
2. 插件详情页**截图尺寸/数量/格式**的官方硬性规范（官方未公开，仅从市场页面形态推断）。
3. 前端组件（uvue）发布是否**免审核**（官方仅明确 uts 免审、原生 SDK/web 项目需审）。
4. 「免费开源插件是否强制实名认证」——官方未在发布指南正文明确。
5. uvue 组件内 uts 子模块在 uni_modules 中的**编译可用性**（需在空工程实测）。
