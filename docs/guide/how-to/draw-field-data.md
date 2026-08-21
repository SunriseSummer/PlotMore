# 绘制热图和等高线

## 目标

从同一个二维函数生成热图和等高线，并使用一致的色图和值域。导出图片的左侧显示连续填色，右侧在半透明热图上叠加等高线。

![PlotMore 热图示例](../../../examples/gallery/heatmap.png)

![PlotMore 等高线示例](../../../examples/gallery/contour.png)

图片分别由 [`heatmap`](../../../examples/heatmap/README.md) 和 [`contour`](../../../examples/contour/README.md) 独立示例项目生成。

## 适用场景

适用于规则二维区域上每个位置都有数值的温度、地形、模拟或指标矩阵。只有散乱观测点时，应先采用有依据的插值或直接画散点，不能假装它们已经形成规则场。

## 准备工作

确定 x/y 空间范围、行列分辨率、值的单位与合理范围。下面使用简单的 `x*x - y*y`，无需外部数据。热图和等高线必须调用同一个函数并使用同一 Bounds，才能互相核对。

## 操作步骤

程序建立左右面板。左侧 HeatmapSeries 自动解析值域并创建 ColorBar；右侧先加半透明热图，再加 10 条等高线。`showGrid = false` 避免普通坐标网格干扰场结构。

```cangjie verify role=complete
package guide_examples

import plot.{Figure, FigureExport}
import plot.axes.ColorBar
import plot.core.{Bounds, Colormap}
import plot.series.{ContourSeries, HeatmapSeries}

func fieldValue(x: Float64, y: Float64): Float64 {
    x * x - y * y
}

main(): Unit {
    let xRange = Bounds(-3.0, 3.0)
    let yRange = Bounds(-3.0, 3.0)
    let figure = Figure("二维标量场")
    figure.setGrid(1, 2)

    let heatAxes = figure.addAxes()
    heatAxes.title = "连续填色"
    heatAxes.showGrid = false
    let heat = HeatmapSeries.fromFunction(60, 60, xRange, yRange) {x, y => fieldValue(x, y)}
    heat.map = Some(Colormap.coolWarm())
    heat.cellGap = 0.0
    heatAxes.add(heat)
    let bar = ColorBar(heat.resolvedValueRange(), Colormap.coolWarm())
    bar.label = "x² - y²"
    heatAxes.setColorBar(bar)

    let contourAxes = figure.addAxes()
    contourAxes.title = "填色 + 等高线"
    contourAxes.showGrid = false
    let background = HeatmapSeries.fromFunction(60, 60, xRange, yRange) {x, y => fieldValue(x, y)}
    background.map = Some(Colormap.coolWarm())
    background.opacity = 0.48
    contourAxes.add(background)
    let contour = ContourSeries.fromFunction(70, 70, xRange, yRange) {x, y => fieldValue(x, y)}
    contour.levelCount = 10
    contour.map = Some(Colormap.coolWarm())
    contourAxes.add(contour)

    FigureExport.renderToPng(figure, "field.png", width: 1200, height: 620)
    println("已写入 field.png") // 输出: 已写入 field.png
}
```

相关矩阵通常将第 0 行置于顶部。以下代码使用直接值数组、发散色图和对称值域，并将零映射为中性色。

```cangjie role=variation
let matrix = HeatmapSeries([
    1.0, -0.4, 0.2,
    -0.4, 1.0, -0.7,
    0.2, -0.7, 1.0
], rows: 3, columns: 3)
matrix.originTop = true
matrix.valueRange = Some(Bounds(-1.0, 1.0))
matrix.map = Some(Colormap.coolWarm())
matrix.showValues = true
axes.add(matrix)
```

## 确认结果

程序应打印文件名，并生成可打开的 PNG。左图在 x 方向两侧为正、y 方向两侧为负，中心接近零；颜色条范围跨越负值和正值。右图的等高线应与底图结构一致，且在半透明背景上清晰可见。

## 常见错误

行列数和扁平数组长度不一致、ColorBar 使用了另一套值域、热图和等高线调用不同函数、用顺序色图表达正负偏差，都会破坏解释。增加网格密度只提高采样分辨率，不会补回原始数据没有的精度。矩阵上下颠倒时，应核对 `originTop` 与类别顺序，而不是旋转导出图片。

## 相关 API

- [`HeatmapSeries`](../../api/plot/series/HeatmapSeries.md)：把规则网格值绘制为单元颜色。
- [`ContourSeries`](../../api/plot/series/ContourSeries.md)：在规则网格上追踪等值线。
- [`ColorBar`](../../api/plot/axes/ColorBar.md)：解释连续颜色与数值范围。

## 下一步

阅读[非笛卡尔面板](../concepts/non-cartesian-panels.md)，理解没有普通 x/y 标度的面板为何采用另一套数据约束。
