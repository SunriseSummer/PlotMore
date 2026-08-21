# `plot` API 参考

`plot` 是基于 `sdl` 的仓颉数据可视化库，提供常用图表、图像导出和可选的窗口交互组件。图形描述与渲染相互独立：[`Figure`](plot/Figure.md) 不持有窗口、渲染器或 GPU 资源，因此同一个图形既可在窗口中显示，也可按指定尺寸导出。

应用在 `cjpm.toml` 中声明 `plot` 依赖即可。公开 API 使用的 `Color`、`Rect` 和 `Pen` 等类型已由 [`plot.core`](plot/core/index.md) 再导出，无需直接依赖 `sdl`。

```toml
[dependencies]
plot = { path = "<path-to-plotmore>" }
```

## 快速示例

```cangjie verify
package demo

import plot.{Figure, PlotWindow}
import plot.series.LineSeries

main(): Unit {
    let (figure, axes) = Figure.single(title: "月度销量")
    axes.add(LineSeries([1.0, 2.0, 3.0, 4.0], [12.0, 18.0, 15.0, 22.0], label: "华东"))
    PlotWindow(figure).show()
}
```

## 使用指南

本目录按照包、类型和成员组织，用于查询精确签名、默认值、返回值和异常。若要系统学习绘图流程、按任务选择方案或排查运行问题，请参阅 [PlotMore 使用指南](../guide/index.md)。

## 包

| 包 | 说明 |
|---|---|
| [`plot`](plot/index.md) | 顶层入口：`Figure`、`PlotWindow` 与 `FigureExport`。 |
| [`plot.axes`](plot/axes/index.md) | 面板、坐标轴、图例、颜色条与标注。 |
| [`plot.series`](plot/series/index.md) | 数据系列、分组与堆叠构建器、描述统计工具。 |
| [`plot.canvas`](plot/canvas/index.md) | 填充、描边、标记、文本和裁剪等绘制原语。 |
| [`plot.core`](plot/core/index.md) | 范围、标度、投影、刻度、主题和颜色。 |
| [`plot.image`](plot/image/index.md) | RGBA 图像缓冲、BMP 解码与 PNG 编码。 |
| [`plot.ui`](plot/ui/index.md) | 工具栏、悬停读数、状态栏与缩放/平移交互。 |

## 文档约定

- 适用版本：`plot 0.1.0`。
- 文档使用简体中文；包名、类型名、成员名和代码保持源码形式。
- 类型页提供成员概览，并分别说明签名、参数、返回值和异常。
- 标记为 `cangjie verify` 的示例按完整仓颉程序维护。
