# bubble：气泡图

用标记面积和颜色在同一面板编码额外维度。这是一个完整、独立的仓颉可执行项目，只依赖仓库根目录的 PlotMore 库。

![bubble](../gallery/bubble.png)

## 演示要点

- 用标记面积和颜色在同一面板编码额外维度。
- 核心 API：`ScatterSeries.sizeBy`、`colorBy`、`ColorBar`。
- 窗口默认启用标准工具栏、悬停读数和光标状态，可直接缩放、平移与保存。

## 文件结构

| 文件 | 职责 |
|---|---|
| [main.cj](src/main.cj) | 窗口入口和本案例的完整构图逻辑。 |
| [main_test.cj](src/main_test.cj) | 无窗口构建 Figure，并核对预期的面板布局。 |
| [data.cj](src/data.cj) | 本示例所需的最小确定性数据生成器。 |

## 运行

在仓库根目录执行：

```powershell
cd examples/bubble
cjpm run
```
