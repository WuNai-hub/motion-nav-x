# 更新记录

## 1.0.0（2026-12-29）

- 首版：10 款 canvas 自绘底部导航 variant（expand / island / line / lens / flip / orbit / drawer / spot / split / ink），零图片、零三方依赖
- 主题化：新增 `theme`（18 token 对象）与 `preset`（light / dark / brand）props，合并优先级为「款内置默认 < preset < theme < items 单项覆盖」；不传参时逐像素等于各款现状配色
- `items` 单项覆盖：支持 `color` / `activeColor` / `labelColor` / `iconSize`（按款生效范围见插件 readme）
- 支持 `v-model` 双向绑定、`change` 事件、`motion` 动画开关与 `paused` 滚动暂停
- 适配 uni-app x 蒸汽模式（vapor），示例页提供 `?theme=<JSON>&preset=dark|brand&items=<JSON>` 调试入口
- 性能二轮优化：`RES_SCALE` 0.62 → 0.56，spot 光锥/投影减层 + clip 合并、flip 金面渐变缓存、drawer 投影减层；iOS 模拟器稳态均值 31.75 → 22.7ms/帧

> 发布日期与版本号以实际上架为准；真机表现随设备与负载不同，适配持续验证中。
