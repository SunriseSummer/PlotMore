# 图形、面板与系列

## 概述

Figure 管整体布局，面板管坐标和局部显示，Series 把一组数据画进面板。

这三个层次对应三个不同问题：整张图要放几块内容；某一块内容用什么坐标、标题和图例；一组数据具体画成折线、柱形还是散点。先分清职责，后续增加面板、替换图表或切换输出方式时就不用重写整个程序。

## 重要性

如果将标题、范围、数据和窗口配置全部集中在 `main` 中，图形将难以复用和维护。PlotMore 允许先构建不依赖窗口的 `Figure`，再交给 `PlotWindow` 或 `FigureExport`。面板也不限于 `Axes`：饼图和雷达图实现了 `Panel`，虽然没有普通的 x/y 坐标，仍可参与 `Figure` 的网格布局。

## 工作原理

可以把对象关系看成一棵树。Figure 保存标题、主题、网格和有序面板；普通 Axes 保存 x/y 标度、坐标标签、图例、标注与一组 Series；每个 Series 保存数据和该图形自己的样式。绘制时 Figure 给每个面板分配矩形，面板再把数据通过标度映射到像素。窗口负责事件和显示，不拥有数据语义。

下面对比“一个面板叠加两组数据”和“两个面板分别显示”。前者适合共享单位并需要直接比较的系列；后者适合单位、范围或问题不同的内容。

```cangjie role=contrast
let (figure, axes) = Figure.single(title: "共享坐标")
axes.add(LineSeries(xs, actual, label: "实际"))
axes.add(LineSeries(xs, target, label: "目标"))
```

```cangjie role=trace
let figure = Figure("独立面板")
figure.setGrid(1, 2)
let traffic = figure.addAxes()
traffic.add(LineSeries(hours, requests, label: "请求量"))
let latency = figure.addAxes()
latency.add(LineSeries(hours, milliseconds, label: "延迟"))
```

## 设计取舍

系列共享横轴含义和纵轴单位时，可放在同一个 `Axes` 中直接比较。单位不同的系列应拆分为多个面板，避免范围差异压缩曲线或造成共用刻度的误解。应先按分析问题分组，再确定网格布局。

构建函数返回 Figure 是推荐边界。它能接收业务数据并完成标题、面板和系列设置，但不应在内部打开窗口。窗口配置属于交付方式，文件名和图片尺寸也属于调用端。这样同一构建器可被 GUI、命令行报告和测试使用。

## 应用方法

阅读 PlotMore 代码时，先找到 `Figure` 的创建和 `setGrid`，再按 `addAxes` 或 `addPanel` 的顺序列出面板，最后检查每个面板中的系列。排查空图时依次确认 `Figure` 包含面板、面板包含系列、系列包含有效数据。新增曲线通常只修改系列层；新增独立指标需要修改面板和网格；切换窗口显示与 PNG 导出只修改交付层。

该模型是后续[问题与视觉编码](chart-question-and-encoding.md)的前提：先知道对象放在哪里，才谈选择哪种系列。完整构建可回到[第一张折线图](../getting-started/first-chart.md)逐行对应。

## 常见误区

一张 `Figure` 可以包含多个 `Axes`，也可以同时包含 `PieAxes` 或 `RadarAxes`。`Series` 只报告数据范围，最终范围由 `Axes` 合并可见系列后确定。关闭窗口不会删除 `Figure`，窗口只是图形的一种呈现方式。`add` 也不会复制系列；样式修改仍会作用于同一个对象。

## 相关 API

- [`Figure`](../../api/plot/Figure.md)：整图、网格和面板集合。
- [`Axes`](../../api/plot/axes/Axes.md)：普通二维坐标面板。
- [`Series`](../../api/plot/series/Series.md)：所有普通数据系列的共同接口。

## 下一步

阅读[问题与视觉编码](chart-question-and-encoding.md)，把“数据画在哪里”推进到“数据应该怎样表达”。
