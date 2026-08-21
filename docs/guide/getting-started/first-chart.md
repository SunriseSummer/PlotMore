# 打开第一张折线图

## 目标

本页从空目录创建一个可运行的仓颉项目，并显示“每周活跃用户”折线图。完整程序包含包声明、导入和 `main`，可直接保存并运行。完成后，你将了解数据、图形和窗口分别由哪些代码负责。

![PlotMore 折线图示例，包含坐标轴、折线和图例](../../../examples/gallery/line.png)

使用其他数据时，曲线形状可以不同；请核对标题、坐标轴、折线、数据点和图例是否完整。

## 准备工作

确认本机能够运行 `cjpm --version`，并已按照项目 [README](../../../README.md) 配置 SDL 原生运行库。在示例项目的 `cjpm.toml` 中添加指向 PlotMore 根目录的本地依赖。依赖解析成功后，`cjpm build` 应能找到 `plot` 包。窗口程序会进入事件循环，关闭窗口后命令才会返回。

建议先在桌面会话中运行。若只需在服务器上生成图片，可直接阅读[导出图片](../how-to/export-image.md)。

## 工作原理

首先了解三个对象：`Figure` 表示整张图，`Axes` 表示带坐标轴的面板，`LineSeries` 表示一组折线数据。`Figure.single` 返回图形及其第一个坐标面板，`axes.add` 将系列加入面板，`PlotWindow.show` 在桌面窗口中显示结果。图形描述与显示方式相互独立，因此同一个 `Figure` 既可显示，也可导出。

## 操作步骤

1. 新建仓颉可执行项目，并让 `cjpm.toml` 依赖本地 `plot`。
2. 将下面完整程序保存为 `src/main.cj`。数组中的七个 x 值和七个 y 值一一对应；长度不一致会在构造系列时失败。
3. 在项目目录运行 `cjpm run`。窗口标题应为“每周活跃用户”，图例应出现“用户数”。
4. 关闭窗口，确认命令正常返回终端。

若从空目录开始，先执行 `cjpm init --type=executable weekly_plot`，进入 `weekly_plot`，再将生成的 `cjpm.toml` 依赖部分改为以下内容。请将 `<path-to-plotmore>` 替换为 PlotMore 根目录相对于 `weekly_plot` 的实际路径。

```toml
[dependencies]
plot = { path = "<path-to-plotmore>" }
```

项目创建后，先运行 `cjpm build` 验证依赖，再替换 `src/main.cj`。这样可以分别定位项目配置和绘图代码问题。

## 完整程序

```cangjie verify role=complete profile=gui-visual
package guide_examples

import plot.{Figure, PlotWindow, WindowOptions}
import plot.canvas.MarkerStyle
import plot.series.LineSeries

main(): Unit {
    let (figure, axes) = Figure.single(title: "每周活跃用户")
    axes.xLabel = "周"
    axes.yLabel = "用户数"

    let weeks = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0]
    let users = [120.0, 138.0, 151.0, 147.0, 169.0, 181.0, 205.0]
    let series = LineSeries(weeks, users, label: "用户数")
    series.marker = MarkerStyle.Circle
    axes.add(series)

    let window = PlotWindow(
        figure,
        options: WindowOptions(title: "每周活跃用户", width: 960, height: 640)
    )
    window.show()
}
```

`show()` 会运行窗口事件循环，并在窗口关闭后返回。

## 确认结果

构建阶段不应出现“找不到 `plot` 包”或原生库加载错误。窗口应完整显示标题、七个数据点、折线和单个图例；横轴范围约为 1 至 7，纵轴范围约为 120 至 205。若窗口为空，请先检查数组长度和数值有效性，再参阅[数据与输出排错](../troubleshooting/data-and-output.md)。

## 扩展练习

在 `axes.add(series)` 之后、创建窗口之前加入以下代码，可在同一面板中显示第二条系列。两条折线共享坐标轴，图例会增加第二个条目。

```cangjie role=variation
let target = LineSeries(
    [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0],
    [130.0, 140.0, 150.0, 160.0, 170.0, 180.0, 190.0],
    label: "目标"
)
axes.add(target)
```

运行后，比较实际值与目标值在各周的高低关系，并确认两条系列共享同一面板。

## 问题排查

无法解析 `plot` 时，核对依赖路径和包名。SDL 动态库不可用时，检查原生库路径和桌面显示环境。窗口仍打开时，`show()` 不返回属于正常行为。窗口中缺少图例或曲线时，确认系列已经传给 `axes.add`。完整排查步骤见[构建与运行排错](../troubleshooting/build-and-runtime.md)。

## 相关 API

- [`Figure`](../../api/plot/Figure.md)：创建整张图和面板布局。
- [`PlotWindow`](../../api/plot/PlotWindow.md)：显示 Figure，并管理窗口事件循环。
- [`LineSeries`](../../api/plot/series/LineSeries.md)：保存并绘制成对的 x/y 数据。

## 下一步

继续阅读[图形、面板与系列](../concepts/figure-axes-series.md)，了解可复用的对象模型。
