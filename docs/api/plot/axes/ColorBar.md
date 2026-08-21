[plot](../../index.md) › [plot.axes](index.md) › ColorBar

# ColorBar

`plot.axes` 中的 public class

连续颜色映射的图例，由色带和带标签的数值轴组成。热图、等高线和按值着色的散点可用它说明颜色与数值的对应关系。

## 声明

```cangjie
public class ColorBar
```

## 说明

色带由 [`resolution`](#resolution) 个条带组成。单次渐变只能在两种颜色之间插值，因此需要细分条带来呈现包含多个色停的[色图](../core/Colormap.md)。竖直颜色条的数值自下而上增加，水平颜色条的数值自左向右增加。

刻度由 [Ticks.linear](../core/Ticks.md#linear) 按 [`tickTarget`](#ticktarget) 生成，数量只是近似目标。给 [Axes.setColorBar](Axes.md#setcolorbar) 传入颜色条后，面板会按 [`extent`](#extent) 预留空间并自动完成绘制，[HeatmapSeries](../series/HeatmapSeries.md) 是最常见的搭配。

## 示例

```cangjie verify
package demo

import plot.{Figure, FigureExport}
import plot.axes.ColorBar
import plot.core.{Bounds, Colormap}
import plot.series.HeatmapSeries

main(): Unit {
    let (figure, axes) = Figure.single(title: "相关系数")
    axes.add(HeatmapSeries([0.1, 0.5, 0.8, 1.0], rows: 2, columns: 2))
    let colorBar = ColorBar(Bounds(0.0, 1.0), Colormap.viridis())
    colorBar.label = "相关系数"
    axes.setColorBar(colorBar)
    FigureExport.renderToPng(figure, "colorbar.png", width: 800, height: 600)
    println(colorBar.valueRange()) // 输出: Bounds(0.000000, 1.000000)
}
```

## 成员概览

**构造函数**

| 成员 | 说明 |
|---|---|
| [`init(range: Bounds, map: Colormap)`](#init) | 按数值区间和色图创建颜色条。 |

**方法**

| 成员 | 说明 |
|---|---|
| [`valueRange()`](#valuerange) | 返回颜色条覆盖的数值区间。 |
| [`extent(canvas, theme)`](#extent) | 返回颜色条沿短轴需要预留的总空间，含刻度标签与可选标题。 |
| [`draw(...)`](#draw) | 将颜色条绘制到 `rect`，该矩形应为按 `extent` 预留的条带。 |

**字段**

| 成员 | 说明 |
|---|---|
| [`side`](#side) | 颜色条依附的边。 |
| [`label`](#label) | 所映射量的标题；空字符串既不绘制也不占位。 |
| [`tickTarget`](#ticktarget) | 沿条带放置的带标签刻度的目标数量，只是近似值。 |
| [`thickness`](#thickness) | 色带条本身的厚度，逻辑像素。 |
| [`resolution`](#resolution) | 色带绘制所用的堆叠条带数，越高越平滑。 |

## 构造函数

### init

按数值区间和色图创建颜色条。区间与色图构造后不可更换；外观字段仍可调整。

```cangjie
public init(range: Bounds, map: Colormap)
```

**参数**

- `range`: [`Bounds`](../core/Bounds.md) — 色带两端对应的数值区间。
- `map`: [`Colormap`](../core/Colormap.md) — 用于生成色带的连续色图。

## 方法

### valueRange

返回颜色条覆盖的数值区间。

```cangjie
public func valueRange(): Bounds
```

**返回值** `Bounds` — 构造时传入的区间。

### extent

返回颜色条沿短轴需要预留的总空间，含刻度标签与可选标题。`side` 为 `Right` 时是需要的总宽度，为 `Bottom` 时是总高度；[`label`](#label) 非空会再加一行标题的高度。

```cangjie
public func extent(canvas: Canvas, theme: Theme): Float32
```

**参数**

- `canvas`: [`Canvas`](../canvas/Canvas.md) — 用于测量刻度标签；无渲染设备（headless）画布的文本测量返回 0，结果相应偏小。
- `theme`: [`Theme`](../core/Theme.md) — 提供刻度与标题的文字尺寸。

**返回值** `Float32` — 逻辑像素。

### draw

将颜色条绘制到 `rect`，该矩形应为按 `extent` 预留的条带。`side` 为 `Right` 时沿矩形高度竖直绘制，为 `Bottom` 时沿矩形宽度水平绘制。

```cangjie
public func draw(canvas: Canvas, rect: Rect, theme: Theme): Unit
```

**参数**

- `canvas`: `Canvas` — 目标画布。
- `rect`: `Rect` — 预留给颜色条的条带，逻辑像素。
- `theme`: `Theme` — 边框、刻度与文字颜色的来源。

## 字段

### side

颜色条依附的边。

```cangjie
public var side: ColorBarSide = ColorBarSide.Right
```

取值见 [ColorBarSide](ColorBarSide.md)。

### label

所映射量的标题；空字符串既不绘制也不占位。

```cangjie
public var label: String = ""
```

### tickTarget

沿条带放置的带标签刻度的目标数量，只是近似值。实际数量取决于把步长凑成整值后的结果。

```cangjie
public var tickTarget: Int64 = 5
```

### thickness

色带条本身的厚度，逻辑像素。默认 12.0（`BAR_THICKNESS`）。

```cangjie
public var thickness: Float32 = BAR_THICKNESS
```

### resolution

色带绘制所用的堆叠条带数，越高越平滑。细分的缘由见上文"说明"。

```cangjie
public var resolution: Int64 = 128
```

## 另请参阅

- [ColorBarSide](ColorBarSide.md)
- [Colormap](../core/Colormap.md)
- [HeatmapSeries](../series/HeatmapSeries.md)
- [Axes.setColorBar](Axes.md#setcolorbar)
