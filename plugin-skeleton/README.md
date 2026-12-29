# plugin-skeleton · 发布骨架（已回填，勿直接发布）

> 本目录是 `motion-nav-x` 上架 DCloud 插件市场（uni-app x / 蒸汽模式前端组件）的**发布骨架**。
> 2026-12-28 已按已定信息完成回填：作者 **蛋哥（dange）**、插件 ID **`dange-mx-bottom-nav`**、协议 **MIT**、价格 **免费**、仓库 **`github:WuNai-hub/motion-nav-x`**。
> 它仍**不是最终发布件**：发布前需官方核对插件 ID 唯一性、补齐真机兼容矩阵与详情页素材。
> **2026-12-28 已执行 uni_modules 落位**：仓库根真实路径为 `uni_modules/dange-mx-bottom-nav/`，组件源码已迁入，工程级 `components/` 已删除；本骨架目录保留作模板留档。
> 字段规范来源：[`docs/plugin-publish-checklist.md`](../docs/plugin-publish-checklist.md)（以该文档为准）。

## 目录内容

```
plugin-skeleton/
├── README.md                        # 本说明
├── LICENSE-MIT.txt                  # MIT 协议全文（已采用）
├── LICENSE-Apache-2.0.txt           # Apache-2.0 协议全文（未采用，留档备查）
└── uni_modules/
    └── dange-mx-bottom-nav/         # ← 目录名 = 插件 ID（已回填）
        ├── package.json             # 插件元信息（含 dcloudext / uni_modules）
        ├── readme.md                # 插件市场版说明
        ├── changelog.md             # 更新记录（含 1.0.0 草案）
        └── license.md               # 插件使用协议说明（MIT）
```

注意：本骨架目录仅含 4 个元文件，**不含** `components/`、`pages/` 等（发布时也不应含）。
源码已于 2026-12-28 迁出到仓库根 `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/`，工程级 `components/` 已删除。

## 决策状态（2026-12-28）

| # | 项 | 状态 | 取值 / 说明 |
|---|---|---|---|
| 1 | **开源协议** | ✅ 已定 | **MIT**；根 `LICENSE` 已新增（Copyright (c) 2026 蛋哥）；Apache-2.0 全文保留为未选备用 |
| 2 | **作者显示名 / 英文 ID** | ✅ 已定（ID 待官方唯一性核对） | 显示名 **蛋哥**，ID **dange**（≥2 字符、仅英文数字） |
| 3 | **插件 ID / 目录名** | ✅ 已定（占位待官方唯一性核对） | `dange-mx-bottom-nav` |
| 4 | **插件显示名** | ✅ 已定 | `MX Bottom Nav`（作者「蛋哥」在 readme/license/changelog 注明） |
| 5 | **仓库地址** | ✅ 已定（占位） | `github:WuNai-hub/motion-nav-x` |
| 6 | **是否收费** | ✅ 已定 | **免费**（普通授权版 / 源码版均 0.00 元；前端组件不支持付费） |
| 7 | **版本** | ✅ 已定 | `1.0.0`（首版） |
| 8 | **联系方式** | ⬜ 待办 | `dcloudext.contact.qq` 仍为空，建议发布前补 QQ/微信等联系渠道 |
| 9 | **截图 / GIF / 演示页** | ✅ 已交付（2026-12-29） | `docs/marketplace/assets/`：HD 封面 + 10 款整页/特写截图 + 3 段 GIF/MP4；清单见 `assets-manifest.md` |
| 10 | **平台兼容性实测结论** | ⬜ 待办 | iOS/Android 已按模拟器口径验证；HarmonyOS/Web/小程序未适配；`platforms` 需按实际兼容结论回填 |
| 11 | **官方插件 ID 唯一性核对** | ⬜ 待办 | `dange` / `dange-mx-bottom-nav` 需在 DCloud 侧确认未被占用 |
| 12 | **是否执行 uni_modules 落位** | ✅ 已执行（2026-12-28） | 源码位于 `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/`；工程级 `components/` 已删除 |
| 13 | **`dcloudext.type` 确切字符串** | ⬜ 待办 | `component-uvue` 为推断值，以 HBuilderX 发布界面下拉项为准 |

另需注意（源自调研文档的未验证项）：
- `dcloudext.vapor` 取值 `√`（HBuilderX 4.71+ 新规范）。
- zip 打包不得包含 `unpackage/`、`.git/`、`node_modules/`。

## 落地步骤：template → 真实 `uni_modules/`

1. **拍板剩余项**：完成上表 #8、#10~#13（联系方式、平台兼容结论、官方 ID 唯一性、是否落位、type 字符串）。
2. **建插件目录（已完成）**：已新建仓库根 `uni_modules/dange-mx-bottom-nav/`，并把 `components/mx-bottom-nav/**` **移动**进去
   （现为 `uni_modules/dange-mx-bottom-nav/components/mx-bottom-nav/`，保持 easycom 命名 `mx-bottom-nav`）；
   `nav-*.uts` 随组件一起迁移，保持相对引用。工程级 `components/` 已删除。
3. **替换模板（已完成）**：已用本目录下 4 个文件写入 `uni_modules/dange-mx-bottom-nav/`；`package.json` 已去注释为合法 JSON。
4. **核对目录红线**：插件目录内不得出现 `manifest.json / pages.json / App.vue(App.uvue) / main.js(main.ts) / uni.scss`
   （这些保留在仓库根作为示例工程）。
5. **真机复验兼容性**：在独立空工程导入该 `uni_modules`，跑 Android / iOS 真机，回填 `platforms` 的
   `√/x/-` 与 `minVersion`；HarmonyOS / Web / 小程序未验证项保持 `-` 或 `x`，不要凭跨端能力想当然填 `√`。
6. **补详情素材**：封面图 + 10 款静态图 + 2~3 段切换动画 GIF（2 倍图、长边 ≤2000px、单张 ≤1MB），
   可从 `docs/preview/` 挑选裁切，需去调试信息与模拟器状态栏。
7. **发布**：HBuilderX 中右键 `uni_modules/dange-mx-bottom-nav` → 发布到插件市场（或 ext.dcloud.net.cn 网页端），
   填详情页（标签 ≤5、关键词、仓库地址），提交；前端组件类是否免审请在发布界面或 DCloud 官方支持渠道确认。
8. **收尾（可选）**：发布后删除或归档 `plugin-skeleton/` 目录，避免被误当作正式文件提交。

## 边界声明

骨架回填阶段仅在 `plugin-skeleton/` 下改动/重命名文件。2026-12-28 的 uni_modules 落位另执行了：迁移 `components/mx-bottom-nav/**` → 真实 `uni_modules/`、删除工程级 `components/`、同步全仓路径引用、更新文档。
全程未触碰其它在研项目，未执行 git commit。
