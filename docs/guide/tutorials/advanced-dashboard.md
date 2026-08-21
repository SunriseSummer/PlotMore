# 构建可复用的交互仪表板

## 目标

本教程将首图扩展为四面板仪表板。最终窗口包含趋势折线、分类柱形、目标区间和带颜色条的散点图，并提供标准工具栏、悬停读数与光标坐标。构图代码集中在 `buildDashboard(): Figure` 中，可同时用于桌面显示和批量导出。

![PlotMore 四面板仪表板，包含折线、柱形、区间和散点图](../../../examples/gallery/dashboard.png)

本教程使用较短的固定数据，便于理解和复现；面板布局与交互入口应与画廊所展示的能力一致。

## 准备工作

先完成[第一张折线图](../getting-started/first-chart.md)，确认 `cjpm run` 能打开 PlotMore 窗口。以下程序只依赖 `plot`，不使用示例项目中的辅助类型。请先完整编译运行，再逐步替换为实际数据。各系列的相关数组必须等长。

## 工作原理

仪表板不是四张彼此无关的图片。`Figure.setGrid(2, 2)` 定义整体版面，四次 `addAxes()` 按加入顺序占据网格。每个 `Axes` 独立保存标题、坐标范围和系列，因此趋势面板使用连续数值轴，分类面板可以改用 `CategoryScale`。窗口只接收最终 Figure，并在其上叠加工具栏和读数组件。这样分层后，构图函数没有窗口副作用，测试、导出和桌面显示都能复用。

## 操作步骤

1. 先创建 Figure，设置 2×2 网格；不要先开四个窗口。
2. 为每个问题建立一个面板：趋势、按渠道比较、目标区间、点之间的关系。
3. 给散点的第三个变量设置连续色图，并创建使用相同值域的 `ColorBar`。
4. 让 `buildDashboard` 返回 Figure。`main` 只负责选择窗口尺寸、添加标准交互和调用 `show`。
5. 运行后依次检查四个面板，再用滚轮缩放、拖动平移、悬停数据点并点击复位按钮。

## 完整程序

```cangjie verify role=complete profile=gui-visual
package guide_examples

import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.ColorBar
import plot.core.{Bounds, CategoryScale, Colormap}
import plot.series.{AreaSeries, BarSeries, LineSeries, ScatterSeries}

func buildDashboard(): Figure {
    let figure = Figure("运营概览")
    figure.subtitle = "同一份 Figure 可用于窗口和文件导出"
    figure.setGrid(2, 2)

    let trend = figure.addAxes()
    trend.title = "访问量趋势"
    trend.xLabel = "日"
    trend.yLabel = "访问量"
    trend.add(LineSeries([1.0, 2.0, 3.0, 4.0, 5.0], [420.0, 510.0, 488.0, 620.0, 675.0], label: "实际"))

    let channels = figure.addAxes()
    channels.title = "渠道转化"
    channels.setXScale(CategoryScale(["搜索", "推荐", "直接", "活动"]))
    channels.showGridX = false
    channels.add(BarSeries([4.8, 6.2, 5.1, 7.4], label: "转化率 %"))

    let forecast = figure.addAxes()
    forecast.title = "预测区间"
    let days = [1.0, 2.0, 3.0, 4.0, 5.0]
    let low = [80.0, 86.0, 91.0, 94.0, 97.0]
    let high = [102.0, 111.0, 119.0, 126.0, 134.0]
    forecast.add(AreaSeries.between(days, low, high, label: "95% 区间"))

    let quality = figure.addAxes()
    quality.title = "延迟与错误率"
    quality.xLabel = "p95 延迟 (ms)"
    quality.yLabel = "错误率 (%)"
    let points = ScatterSeries([82.0, 95.0, 110.0, 128.0, 146.0], [0.4, 0.6, 0.9, 1.4, 2.1], label: "服务")
    points.colorBy([38.0, 51.0, 63.0, 76.0, 91.0], Colormap.viridis())
    points.sizeBy([12.0, 20.0, 31.0, 42.0, 58.0], minSize: 4.0, maxSize: 12.0)
    quality.add(points)
    let colorBar = ColorBar(Bounds(38.0, 91.0), Colormap.viridis())
    colorBar.label = "负载 %"
    quality.setColorBar(colorBar)

    figure
}

main(): Unit {
    let window = PlotWindow(buildDashboard(), options: WindowOptions(title: "运营概览", width: 1180, height: 760))
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
}
```

## 拆分为多文件应用

单文件版本便于初次运行。[`dashboard` 独立示例项目](../../../examples/dashboard/README.md) 展示了更适合维护的结构：项目拥有独立的 `cjpm.toml` 和根包，`src/main.cj` 提供窗口入口，`src/data.cj` 保存确定性示例数据。该项目不依赖其他示例源码，可单独复制和构建。

拆分的判断标准是“是否需要窗口才能构图”。把构图相关导入和 `buildDashboard` 移到 `src/dashboard.cj`；让 `src/main.cj` 只保留窗口配置与应用入口。拆分后先运行 `cjpm build`，再运行 `cjpm run`，窗口内容应与单文件版本一致。

验证单个项目时，在 `examples/dashboard` 运行 `cjpm build`。验证全部独立示例时，在 `examples` 工作区运行 `cjpm build`。

业务应用继续增长时，可把构图函数从入口文件提取出来；最终结构至少包含下面两类真实源文件：

```text
src/
├── dashboard.cj   # buildDashboard(): Figure，只构图
└── main.cj        # 选择显示或导出，只处理应用入口
```

## 确认结果

窗口应只打开一次，并按左上到右下显示四个面板。趋势面板包含五个时间点，渠道面板包含四根柱，预测面板显示填充区间，散点面板右侧显示“负载 %”颜色条。缩放一个普通坐标面板时，其他面板的范围不应改变。悬停读数显示附近数据点，光标状态显示当前位置。最后复位视图并关闭窗口，确认命令正常返回。

## 扩展练习

构图函数已经与窗口分开，因此可用下面的变化替换 `main`：不打开桌面窗口，直接输出同一张仪表板。它验证的是“复用构建器”，不是只改颜色。运行后应打印文件名并在当前目录生成 PNG。

```cangjie role=variation
import plot.FigureExport

main(): Unit {
    let figure = buildDashboard()
    FigureExport.renderToPng(figure, "dashboard.png", width: 1180, height: 760)
    println("已写入 dashboard.png")
}
```

如果你的程序需要同时提供窗口和定时报告，保留一个 `buildDashboard`，分别写很薄的显示入口和导出入口。不要让构建函数内部调用 `show()`，否则批处理会意外等待用户关闭窗口。

## 问题排查

数组长度错误时，核对散点的 x、y、颜色和大小数组是否描述同一批观测。面板为空时，确认已调用 `add` 且数据有效。颜色含义错误时，核对 `ColorBar` 与 `colorBy` 是否使用一致的范围。滚轮或拖动无效时，确认已调用 `addStandardToolbar`，且鼠标位于普通 `Axes` 面板内。原生库或窗口生命周期问题见[构建与运行排错](../troubleshooting/build-and-runtime.md)。

## 相关 API

- [`Figure`](../../api/plot/Figure.md)：设置网格并按顺序添加面板。
- [`PlotWindow`](../../api/plot/PlotWindow.md)：装配交互组件并运行窗口。
- [`ColorBar`](../../api/plot/axes/ColorBar.md)：解释连续颜色所代表的数值范围。

## 下一步

分析任务继续阅读[不确定性与分布](../concepts/uncertainty-and-distribution.md)；要理解缩放为何不改变原始数据范围，则阅读[交互与视图状态](../concepts/interaction-and-view-state.md)。
