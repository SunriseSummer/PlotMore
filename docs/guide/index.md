# PlotMore 使用指南

PlotMore 是面向仓颉开发者的数据可视化库。程序先构建 `Figure`，再将其显示在桌面窗口中或导出为 PNG。本指南按照绘图任务组织内容，帮助开发者完成图表选择、坐标配置、分布与不确定性表达、二维场绘制、交互和最终交付。

## 阅读说明

初次使用时，建议按“快速入门”和“学习路径”依次阅读；已有项目可直接从“按任务查找”进入。教程提供完整程序，操作指南聚焦具体任务，概念页解释设计原则，排错页按照症状给出检查步骤。

如需查询构造参数、字段、默认值、异常或完整成员列表，请参阅 [`plot` API 参考](../api/index.md)。使用指南回答“何时使用”和“如何完成”，API 参考说明精确签名与行为约束。

文档示例基于仓颉工具链 1.0.5。显示窗口和导出图片都需要可用的 SDL 原生运行环境；窗口程序会持续运行，直至用户关闭窗口。

## 快速入门

开始前，请确认以下条件：

- `cjpm --version` 能正常执行；
- 示例项目已通过本地路径依赖 `plot`；
- SDL 原生运行库已正确配置。

先完成[打开第一张折线图](getting-started/first-chart.md)，了解 `Figure`、`Axes`、`LineSeries` 与 `PlotWindow` 的基本协作方式。随后阅读[图形、面板与系列](concepts/figure-axes-series.md)，掌握整图、面板和数据系列的职责边界。

接下来阅读[问题与视觉编码](concepts/chart-question-and-encoding.md)和[数据范围与标度](concepts/data-domain-and-scales.md)，先确定图表要回答的问题，再配置数据到坐标轴的映射。最后完成[可复用交互仪表板](tutorials/advanced-dashboard.md)，综合使用多面板布局、连续色图和窗口交互组件。

遇到构建、原生库或窗口问题时，参阅[构建与窗口运行排错](troubleshooting/build-and-runtime.md)；程序能够运行但图表为空、范围错误或导出异常时，参阅[数据、坐标与导出排错](troubleshooting/data-and-output.md)。

## 学习路径

### 入门：从首个窗口到多面板图形

[第一张折线图](getting-started/first-chart.md) → [图形、面板与系列](concepts/figure-axes-series.md) → [问题与视觉编码](concepts/chart-question-and-encoding.md) → [数据范围与标度](concepts/data-domain-and-scales.md) → [选择图表](how-to/choose-chart.md) → [进阶仪表板](tutorials/advanced-dashboard.md)

### 数据分析：从区间和分布到二维场

[不确定性与分布](concepts/uncertainty-and-distribution.md) → [误差和置信带](how-to/show-uncertainty.md) → [比较两组分布](how-to/compare-distributions.md) → [二维场与色图](concepts/field-data-and-colormaps.md) → [热图和等高线](how-to/draw-field-data.md) → [非笛卡尔面板](concepts/non-cartesian-panels.md) → [饼图与雷达图](how-to/build-pie-and-radar.md)

### 交互与交付：从数据检查到图像输出

[交互与视图状态](concepts/interaction-and-view-state.md) → [启用窗口交互](how-to/interactive-window.md) → [样式、可读性与输出](concepts/style-accessibility-and-output.md) → [添加上下文](how-to/add-context.md) → [导出 PNG](how-to/export-image.md)

## 按任务查找

| 目标 | 入口 | 完成后的结果 |
|---|---|---|
| 打开第一个 PlotMore 窗口 | [第一张折线图](getting-started/first-chart.md) | 窗口显示标题、坐标轴、折线和图例 |
| 组合多种图形并复用构建代码 | [可复用交互仪表板](tutorials/advanced-dashboard.md) | 四面板窗口支持缩放、悬停和导出 |
| 按趋势、比较、关系或构成选择图形 | [按问题选择图表](how-to/choose-chart.md) | 图表类型与分析问题相匹配 |
| 固定范围、设置类别轴或对数轴 | [配置坐标范围和标度](how-to/configure-axes.md) | 坐标边界和刻度符合数据语义 |
| 比较分类组或显示总量构成 | [分组或堆叠柱形](how-to/group-and-stack-bars.md) | 并列柱和堆叠柱使用一致的类别顺序 |
| 为散点增加连续颜色和大小编码 | [颜色和大小编码](how-to/map-color-and-size.md) | 气泡图包含可解释的连续颜色条 |
| 显示点误差与连续区间 | [误差和置信带](how-to/show-uncertainty.md) | 图中清楚区分误差棒和置信带 |
| 比较两批原始样本 | [比较两组分布](how-to/compare-distributions.md) | 两组数据使用一致的范围和统计口径 |
| 显示二维标量场 | [绘制热图和等高线](how-to/draw-field-data.md) | 热图、等高线与颜色条使用一致值域 |
| 显示整体构成或多指标轮廓 | [构建饼图和雷达图](how-to/build-pie-and-radar.md) | 两种非笛卡尔面板加入同一 `Figure` |
| 启用缩放、平移、复位和读数 | [启用窗口交互](how-to/interactive-window.md) | 窗口具有标准工具栏和数据读数 |
| 添加阈值、事件区间和文字说明 | [添加上下文](how-to/add-context.md) | 标注随数据坐标和视图变化 |
| 在批处理任务中生成图片 | [导出可交付 PNG](how-to/export-image.md) | 程序同步生成指定尺寸的 PNG |
| 定位依赖、SDL 或窗口生命周期问题 | [构建与窗口运行排错](troubleshooting/build-and-runtime.md) | 根据构建与运行症状缩小故障范围 |
| 定位空图、范围或文件异常 | [数据、坐标与导出排错](troubleshooting/data-and-output.md) | 从数据、坐标或文件层定位问题 |

## 核心概念

- [图形、面板与系列](concepts/figure-axes-series.md)：整图、局部面板和数据系列的职责。
- [问题与视觉编码](concepts/chart-question-and-encoding.md)：根据比较关系选择位置、长度、颜色或形状。
- [数据范围与标度](concepts/data-domain-and-scales.md)：自动范围、显式限制、标度与临时视图的区别。
- [不确定性与分布](concepts/uncertainty-and-distribution.md)：中心值、误差、区间和完整分布的适用场景。
- [二维场与色图](concepts/field-data-and-colormaps.md)：网格、值域、`Colormap` 与 `ColorBar` 的一致性。
- [非笛卡尔面板](concepts/non-cartesian-panels.md)：饼图和雷达图的数据约束与适用边界。
- [交互与视图状态](concepts/interaction-and-view-state.md)：缩放和平移如何改变视图而不修改数据。
- [样式、可读性与输出](concepts/style-accessibility-and-output.md)：主题、图例、标注和尺寸对最终阅读体验的影响。

## API 参考

精确查询请使用 [`plot` API 参考](../api/index.md)。常用入口包括 [`Figure`](../api/plot/Figure.md)、[`Axes`](../api/plot/axes/Axes.md)、[`PlotWindow`](../api/plot/PlotWindow.md) 和 [`FigureExport`](../api/plot/FigureExport.md)。

## 问题排查

- 构建失败、SDL 加载失败、窗口无法打开或 `show()` 未返回：[构建与窗口运行排错](troubleshooting/build-and-runtime.md)。
- 图表为空、坐标范围错误、对数轴失败或 PNG 异常：[数据、坐标与导出排错](troubleshooting/data-and-output.md)。
