# 更新记录

## 未发布

- 修复 06 环轨居中（orbit）点击失效：命中边界判断在槽位序列非升序时恒为越界，且 `|偏移|=2` 的命中中心计算错误
- 修复页面栈进入整页宽底栏页面首帧导航放大裁切
- 修复运行期切换 `renderScale` 后缩放错乱
- 修复自定义扩展：drawer 单项色默认主题不生效、island 选中标签色未取 `labelActiveColor`、`paddingX` 命中中心未同步内缩

## 1.0.0（2026-12-29）

- 首版：10 款 canvas 自绘底部导航 variant（expand / island / line / lens / flip / orbit / drawer / spot / split / ink），零图片、零三方依赖
- 主题化：新增 `theme`（18 token 对象）与 `preset`（light / dark / brand）props，合并优先级为「款内置默认 < preset < theme < items 单项覆盖」；不传参时逐像素等于各款现状配色
- `items` 单项覆盖：支持 `color` / `activeColor` / `labelColor` / `iconSize`（按款生效范围见插件 readme）
- 支持 `v-model` 双向绑定、`change` 事件、`motion` 动画开关与 `paused` 滚动暂停
- 适配 uni-app x 蒸汽模式（vapor），示例页提供 `?theme=<JSON>&preset=dark|brand&items=<JSON>` 调试入口
- 性能二轮优化：`RES_SCALE` 0.62 → 0.56，spot 光锥/投影减层 + clip 合并、flip 金面渐变缓存、drawer 投影减层；iOS 模拟器稳态均值 31.75 → 22.7ms/帧

> 发布日期与版本号以实际上架为准；真机表现随设备与负载不同，适配持续验证中。
