[plot](../../index.md) › plot.ui

# plot.ui

```cangjie
import plot.ui.{Toolbar, ToolButton, Placement}
```

本包提供工具栏、悬停读数、光标状态栏和缩放/平移交互。所有组件均可选；不添加组件时，[`PlotWindow`](../PlotWindow.md) 仅显示静态图形。可通过窗口的便捷方法安装内置组件，也可从 [`Component`](Component.md) 派生自定义组件并调用 `addComponent` 添加。

`Component.handle` 和 [`Interactions.handle`](Interactions.md#handle) 等底层事件入口使用 `sdl.UiEvent`。该类型未由 `plot.core` 再导出；只有自行驱动事件循环时才需要直接依赖 `sdl`。

## 类型

**类**

| 类型 | 说明 |
|---|---|
| [`Component`](Component.md) | 停靠在图形上方的交互式悬浮界面基类——工具栏、坐标读数、状态行都由它派生。 |
| [`ToolButton`](ToolButton.md) | 工具栏中的一个按钮：一个图标、一条悬停工具提示和一个动作。 |
| [`Toolbar`](Toolbar.md) | 停靠在图形上方的一行浮动图标按钮。 |
| [`Interactions`](Interactions.md) | 笛卡尔面板上的缩放、平移与框选缩放交互。 |
| [`HoverReadout`](HoverReadout.md) | 悬停检查器：穿过光标的十字光标、最近数据点上的高亮环，以及标注其数值的数值标签。 |
| [`CursorStatus`](CursorStatus.md) | 以数据坐标报告光标当前位置的状态行。 |

**结构体**

| 类型 | 说明 |
|---|---|
| [`EventResponse`](EventResponse.md) | 组件事件处理结果：说明事件是否已消费、窗口是否需要重绘。 |

**枚举**

| 类型 | 说明 |
|---|---|
| [`Placement`](Placement.md) | 组件在窗口内的停靠位置：上、下两条边各有左、中、右三个槽位。 |
| [`ToolIcon`](ToolIcon.md) | 工具栏按钮可显示的图标字形。 |
| [`InteractionMode`](InteractionMode.md) | 拖拽在绘图区上的行为模式。 |

## 函数

| 函数 | 说明 |
|---|---|
| [`drawToolIcon`](functions.md#drawtoolicon) | 在 `rect` 内居中描边绘制 `icon`。 |
