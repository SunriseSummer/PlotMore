[plot](../../index.md) › [plot.canvas](index.md) › Canvas

# Canvas

`plot.canvas` 中的 public class

Canvas 在 `Renderer` 之上提供图表需要的填充、折线、标记、扇形和文本绘制方法。条带类填充会缓存填充色纹理，Canvas 因此拥有 GPU 资源，用毕必须关闭；在无渲染设备（headless）的渲染器上，一切绘制入口都是空操作。

## 声明

```cangjie
public class Canvas <: Resource
```

## 继承

实现标准库接口 `Resource`（`isClosed`/`close`），可交由 try-with-resources 语法管理。

## 说明

**填充实现。** `fillPolygon` 通过渲染器的 `fillConvexPolygon` 完成多边形填充，支持逐顶点着色和羽化抗锯齿，不使用纹理。`fillBand`、`fillWedge` 和渐变填充通过 `texturedStrip` 绘制由上下顶点对组成的四边形条带。

`SDL_RenderGeometry` 不应用 `SDL_SetTextureColorMod`，因此条带的填充色保存在纹理中。`Canvas` 为每种纯色缓存一张 1×1 纹理；连续色图使用包含 256 个纹素的查找纹理。逐顶点透明度仍然有效，可用于面积渐变。多边形、线段、标记和矩形直接使用渲染器的顶点颜色，不分配这类纹理。

**填充色缓存上限。** 每种填充色缓存一张纹理，上限为 512 种（`SOLID_CACHE_LIMIT`）。达到上限后，需要新颜色的条带填充会抛出 [PlotException](../core/PlotException.md)，以避免异常调用持续分配 GPU 资源。逐点着色可使用标记或线条，这些原语使用顶点颜色，不占用该缓存。

**资源所有权。** Canvas 拥有缓存的纹理，必须调用 `close` 释放（幂等）。[PlotWindow](../PlotWindow.md) 会代为关闭；仅当自行驱动渲染循环时才直接构造 Canvas。

**无窗口渲染。** 使用 `Renderer.headless()` 时，绘制入口在完成参数校验后直接返回，布局、测量和事件处理仍可运行。这样可以避免填充方法在无设备环境中创建纹理。参数校验不受影响，例如 `fillBand` 和 `fillBandGradient` 在边界长度不一致时仍会抛出 `PlotException`。

**异常**

- `SdlException` — 在真实渲染设备上，Canvas 直接委托给 `sdl.Renderer` 的绘制、纹理、文本或裁剪调用如果被 SDL 拒绝，会把渲染器给出的异常原样交给调用方；headless 绘制会在进入这些原生调用前返回。

## 示例

```cangjie verify
package demo

import std.collection.ArrayList
import plot.canvas.{Canvas, MarkerStyle, TextOptions}
import plot.core.{Color, Pen, Point, Rect, Renderer}

main(): Unit {
    // 无渲染设备（headless）的画布：绘制入口全部为空操作，适合测试与布局
    let canvas = Canvas(Renderer.headless())
    canvas.fillRect(Rect(0.0, 0.0, 320.0, 200.0), Color.rgb(248, 249, 250))
    let path = ArrayList<Point>([Point(40.0, 160.0), Point(120.0, 60.0), Point(200.0, 100.0), Point(280.0, 40.0)])
    canvas.polyline(path, Pen(width: 2.0, color: Color.rgb(31, 119, 180)))
    canvas.marker(MarkerStyle.Circle, Point(120.0, 60.0), 4.0, Color.rgb(31, 119, 180))
    canvas.text("月度销量", Point(40.0, 16.0), Color.rgb(60, 60, 60),
        options: TextOptions(size: 16.0))
    println("headless=${canvas.isHeadless()}") // 输出: headless=true
    canvas.close()
    println("closed=${canvas.isClosed()}") // 输出: closed=true
}
```

## 成员概览

**构造函数**

| 成员 | 说明 |
|---|---|
| [`init(...)`](#init) | 在给定渲染器上创建画布。 |

**方法**

| 成员 | 说明 |
|---|---|
| [`renderer()`](#renderer) | 返回底层渲染器。 |
| [`isHeadless()`](#isheadless) | 画布是否没有渲染设备（headless），此时填充会被跳过。 |
| [`fillBand(...)`](#fillband) | 在两条等长像素边界之间填充条带。 |
| [`fillPolygon(...)`](#fillpolygon) | 以首个顶点为扇心填充多边形。 |
| [`fillWedge(...)`](#fillwedge) | 填充由 `Wedge` 描述的环形扇形。 |
| [`fillBandGradient(...)`](#fillbandgradient) | 填充颜色沿条带采样方向随色图变化的区域。 |
| [`fillRect(...)`](#fillrect) | 填充轴对齐矩形。 |
| [`fillRoundedRect(...)`](#fillroundedrect) | 填充圆角矩形；半径为零时退化为普通矩形填充。 |
| [`fillPerCornerRect(...)`](#fillpercornerrect) | 填充四角半径各自独立的矩形——用于堆叠柱的端帽。 |
| [`fillRectGradient(...)`](#fillrectgradient) | 填充纵向或横向渐变的矩形。 |
| [`fillSoftRect(...)`](#fillsoftrect) | 填充边缘在 `feather` 个像素内淡出的圆角矩形——软阴影原语。 |
| [`fillCircle(...)`](#fillcircle) | 填充圆。 |
| [`line(...)`](#line) | 绘制一条抗锯齿的圆头线段。 |
| [`polyline(...)`](#polyline) | 以圆头线段依次连接 `points`，任意夹角下接头无缺口。 |
| [`dashedPolyline(...)`](#dashedpolyline) | 以虚线描边连接 `points`，开/关花纹跨线段边界连续推进。 |
| [`styledPolyline(...)`](#styledpolyline) | 按给定线型描边 `points`；`NoLine` 线型不绘制。 |
| [`strokeRect(...)`](#strokerect) | 描边矩形轮廓。 |
| [`strokeRoundedRect(...)`](#strokeroundedrect) | 描边圆角矩形轮廓。 |
| [`strokeCircle(...)`](#strokecircle) | 描边圆轮廓。 |
| [`arc(...)`](#arc) | 按半径 `radius` 选择采样密度并描边圆弧。 |
| [`marker(...)`](#marker) | 在数据点上居中绘制一个标记字形。 |
| [`text(...)`](#text) | 以 `position` 为左上角、按 `TextOptions` 绘制文本。 |
| [`textAnchored(...)`](#textanchored) | 按 `TextOptions` 的两个对齐方式把文本锚定在 `position` 绘制。 |
| [`textCentered(...)`](#textcentered) | 在矩形内居中绘制文本。 |
| [`textRotated(...)`](#textrotated) | 绘制以 `center` 为中心、旋转 `angleDegrees` 度的文本。 |
| [`textStacked(...)`](#textstacked) | 把文本逐字符竖排绘制，水平居中于 `position.x`、自 `position.y` 起向下。 |
| [`textWidth(...)`](#textwidth) | 返回 `content` 在字号 `size` 下的渲染宽度。 |
| [`textHeight(...)`](#textheight) | 返回字号 `size` 下的行高。 |
| [`stackedTextHeight(...)`](#stackedtextheight) | 返回一次 `textStacked` 调用将占据的高度。 |
| [`pushClip(...)`](#pushclip) | 把绘制范围收窄为 `rect` 与现有裁剪区的交集。 |
| [`popClip()`](#popclip) | 恢复到匹配的 `pushClip` 之前的裁剪区。 |
| [`isClosed()`](#isclosed) | 画布是否已关闭。 |
| [`close()`](#close) | 释放所有缓存的填充纹理。 |

## 构造函数

### init

在给定渲染器上创建画布。通过 `renderer.driverName()` 是否为 `"headless"` 判定画布有无渲染设备。一般随 [PlotWindow](../PlotWindow.md) 一起创建并由其关闭；仅当自行驱动渲染循环时才直接构造。

```cangjie
public init(renderer: Renderer)
```

**参数**

- `renderer`: `Renderer` — 承接所有绘制原语的底层渲染器；传入 `Renderer.headless()` 得到无渲染设备的画布。

## 方法

### renderer

返回底层渲染器。仅当需要 Canvas 尚未封装的渲染原语时使用。

```cangjie
public func renderer(): Renderer
```

**返回值** `Renderer` — 构造时传入的渲染器。

### isHeadless

画布是否没有渲染设备（headless），此时填充会被跳过。供自行驱动渲染循环的调用方区分 headless 画布与真实画布；图表类型自身不需要它——每个绘制入口在 headless 下本就是空操作。

```cangjie
public func isHeadless(): Bool
```

**返回值** `Bool` — 在 `Renderer.headless()` 上构造时为 `true`。

### fillBand

在两条等长像素边界之间填充条带。每个采样位置以 `upper[i]` 和 `lower[i]` 组成条带截面：面积图（[AreaSeries](../series/AreaSeries.md)）传入系列与基线，小提琴图（[ViolinSeries](../series/ViolinSeries.md)）传入两条镜像密度曲线，置信带传入上下包络。边界的 x 坐标无需单调，但相邻截面不能交叉。

`upperAlpha` 和 `lowerAlpha` 控制每个截面两端的透明度，面积图可据此向基线渐隐。少于两个采样点时不绘制内容；无窗口渲染时在参数校验后返回。

```cangjie
public func fillBand(upper: ArrayList<Point>, lower: ArrayList<Point>, color: Color, upperAlpha!: Float32 = 1.0, lowerAlpha!: Float32 = 1.0): Unit
```

**参数**

- `upper`: `ArrayList<Point>` — 上边界的像素坐标序列。
- `lower`: `ArrayList<Point>` — 下边界的像素坐标序列；长度必须与 `upper` 相同。
- `color`: `Color` — 填充色。
- `upperAlpha!`: `Float32` — 上边界处的不透明度；默认 `1.0`。
- `lowerAlpha!`: `Float32` — 下边界处的不透明度；默认 `1.0`。

**异常**

- `PlotException` — 两条边界长度不同（headless 下同样抛出）。

### fillPolygon

以首个顶点为扇心填充多边形。支持凸多边形，以及相对于 `points[0]` 为星形（star-shaped）的凹多边形，可用于扇形、雷达多边形和闭合面积。一般凹多边形需要完整的三角剖分，本方法不支持；可用 `fillBand` 表达能够拆分为连续截面的区域。

委托给渲染器的 `fillConvexPolygon`：边缘做解析式羽化抗锯齿、逐顶点着色、不涉及纹理，因此不占用填充色缓存。

```cangjie
public func fillPolygon(points: ArrayList<Point>, color: Color): Unit
```

**参数**

- `points`: `ArrayList<Point>` — 多边形顶点的像素坐标序列。
- `color`: `Color` — 填充色。

### fillWedge

填充环形扇形：从 `startAngle` 到 `endAngle`、介于内外半径之间的扇形段。角度为弧度制，自十二点钟方向顺时针计。`innerRadius` 为零得到实心饼图切片，更大则得到环形图段，负值按零处理；`outerRadius` 不为正时不绘制任何内容。

`smoothEdge` 默认为 `true`，使用填充色沿扇形边界绘制宽度为 [WEDGE_EDGE_WIDTH](constants.md#wedge_edge_width) 的羽化描边，以减轻硬边三角形条带产生的锯齿。描边以边界为中心，因此几何范围会向两侧各扩展半个线宽。填充色含透明度时不执行描边，避免边缘重复叠加 alpha 后变暗。

```cangjie
public func fillWedge(wedge: Wedge, color: Color, smoothEdge!: Bool = true): Unit
```

**参数**

- `wedge`: [`Wedge`](Wedge.md) — 圆心、内外半径与起止角；内半径为负时按零处理，外半径不为正时不绘制。
- `color`: `Color` — 填充色。
- `smoothEdge!`: `Bool` — 是否沿边界重描以平滑外缘；默认 `true`；填充色不完全不透明（alpha 不为 255）时自动跳过。

### fillBandGradient

使用 [Colormap](../core/Colormap.md) 填充渐变条带。取样参数从第一个采样点的 `fromT` 线性推进到最后一个采样点的 `toT`，超出 `[0, 1]` 的部分会被截断。方法构建包含 256 个色阶的查找纹理，并在纹素中心取样，以避免相邻色阶串色。

查找纹理以色图在 0、0.5 和 1 三处的采样值作为缓存键；采样一致的色图共享纹理。少于两个采样点时不绘制内容；无窗口渲染时在参数校验后返回。

```cangjie
public func fillBandGradient(upper: ArrayList<Point>, lower: ArrayList<Point>, map: Colormap, options!: BandGradientOptions = BandGradientOptions()): Unit
```

**参数**

- `upper`: `ArrayList<Point>` — 上边界的像素坐标序列。
- `lower`: `ArrayList<Point>` — 下边界的像素坐标序列；长度必须与 `upper` 相同。
- `map`: `Colormap` — 沿条带取色的色图。
- `options!`: [`BandGradientOptions`](BandGradientOptions.md) — 色图取样区间与上下边界透明度；默认使用完整色图和完全不透明的边界。

**异常**

- `PlotException` — 两条边界长度不同（headless 下同样抛出）。

### fillRect

填充轴对齐矩形。

```cangjie
public func fillRect(rect: Rect, color: Color): Unit
```

**参数**

- `rect`: `Rect` — 要填充的矩形（像素坐标）。
- `color`: `Color` — 填充色。

### fillRoundedRect

填充圆角矩形；半径为零时退化为普通矩形填充。

```cangjie
public func fillRoundedRect(rect: Rect, radius: Float32, color: Color): Unit
```

**参数**

- `rect`: `Rect` — 要填充的矩形。
- `radius`: `Float32` — 圆角半径（像素）。
- `color`: `Color` — 填充色。

### fillPerCornerRect

填充四角半径各自独立的矩形——用于堆叠柱的端帽。

```cangjie
public func fillPerCornerRect(rect: Rect, color: Color, radii: CornerRadii): Unit
```

**参数**

- `rect`: `Rect` — 要填充的矩形。
- `color`: `Color` — 填充色。
- `radii`: [`CornerRadii`](CornerRadii.md) — 左上、右上、右下与左下四个圆角半径（像素）。

### fillRectGradient

填充纵向或横向渐变的矩形。颜色自 `from` 渐变到 `to`，圆角由 `radius` 控制。

```cangjie
public func fillRectGradient(rect: Rect, radius: Float32, from: Color, to: Color, vertical!: Bool = true): Unit
```

**参数**

- `rect`: `Rect` — 要填充的矩形。
- `radius`: `Float32` — 圆角半径（像素）。
- `from`: `Color` — 渐变起点颜色。
- `to`: `Color` — 渐变终点颜色。
- `vertical!`: `Bool` — `true` 为纵向渐变，`false` 为横向；默认 `true`。

### fillSoftRect

填充边缘在 `feather` 个像素内淡出的圆角矩形——软阴影原语。

```cangjie
public func fillSoftRect(rect: Rect, radius: Float32, color: Color, feather!: Float32): Unit
```

**参数**

- `rect`: `Rect` — 要填充的矩形。
- `radius`: `Float32` — 圆角半径（像素）。
- `color`: `Color` — 填充色。
- `feather!`: `Float32` — 边缘淡出的宽度（像素）。

### fillCircle

填充圆。

```cangjie
public func fillCircle(centerX: Float32, centerY: Float32, radius: Float32, color: Color): Unit
```

**参数**

- `centerX`: `Float32` — 圆心 x（像素坐标）。
- `centerY`: `Float32` — 圆心 y（像素坐标）。
- `radius`: `Float32` — 半径（像素）。
- `color`: `Color` — 填充色。

### line

绘制一条抗锯齿的圆头线段。

```cangjie
public func line(x1: Float32, y1: Float32, x2: Float32, y2: Float32, pen: Pen): Unit
```

**参数**

- `x1`: `Float32` — 起点 x（像素坐标）。
- `y1`: `Float32` — 起点 y（像素坐标）。
- `x2`: `Float32` — 终点 x（像素坐标）。
- `y2`: `Float32` — 终点 y（像素坐标）。
- `pen`: `Pen` — 笔画（宽度与颜色）。

### polyline

以圆头线段依次连接 `points`，任意夹角下接头无缺口。少于两个点时不绘制任何内容。

```cangjie
public func polyline(points: ArrayList<Point>, pen: Pen): Unit
```

**参数**

- `points`: `ArrayList<Point>` — 折线顶点的像素坐标序列。
- `pen`: `Pen` — 笔画（宽度与颜色）。

### dashedPolyline

以虚线描边连接 `points`，开/关花纹跨线段边界连续推进。花纹节奏不会在每个顶点重启——多段短线段的折线与一条长路径的虚线效果一致。`dash` 或 `gap` 不为正时整体退化为实线 `polyline`；零长线段被跳过。

```cangjie
public func dashedPolyline(points: ArrayList<Point>, pen: Pen, dash: Float32, gap: Float32): Unit
```

**参数**

- `points`: `ArrayList<Point>` — 折线顶点的像素坐标序列。
- `pen`: `Pen` — 笔画（宽度与颜色）。
- `dash`: `Float32` — 每段划线的长度（像素）；不为正时退化为实线。
- `gap`: `Float32` — 划线之间的间隔（像素）；不为正时退化为实线。

### styledPolyline

按给定线型描边 `points`；`NoLine` 线型不绘制。虚线类线型经 [LineStyle.dashPattern](LineStyle.md#dashpattern) 以 `pen.width` 换算出花纹后走 `dashedPolyline`，连续线型走 `polyline`。

```cangjie
public func styledPolyline(points: ArrayList<Point>, pen: Pen, style: LineStyle): Unit
```

**参数**

- `points`: `ArrayList<Point>` — 折线顶点的像素坐标序列。
- `pen`: `Pen` — 笔画（宽度与颜色）。
- `style`: `LineStyle` — 线型；虚线花纹按 `pen.width` 的倍数换算。

### strokeRect

描边矩形轮廓。

```cangjie
public func strokeRect(rect: Rect, pen: Pen): Unit
```

**参数**

- `rect`: `Rect` — 要描边的矩形。
- `pen`: `Pen` — 笔画（宽度与颜色）。

### strokeRoundedRect

描边圆角矩形轮廓。

```cangjie
public func strokeRoundedRect(rect: Rect, radius: Float32, pen: Pen): Unit
```

**参数**

- `rect`: `Rect` — 要描边的矩形。
- `radius`: `Float32` — 圆角半径（像素）。
- `pen`: `Pen` — 笔画（宽度与颜色）。

### strokeCircle

描边圆轮廓。

```cangjie
public func strokeCircle(centerX: Float32, centerY: Float32, radius: Float32, pen: Pen): Unit
```

**参数**

- `centerX`: `Float32` — 圆心 x（像素坐标）。
- `centerY`: `Float32` — 圆心 y（像素坐标）。
- `radius`: `Float32` — 半径（像素）。
- `pen`: `Pen` — 笔画（宽度与颜色）。

### arc

描边圆弧，并根据 `radius` 选择采样密度。角度约定与 `fillWedge` 相同：使用弧度，自十二点钟方向顺时针增加。

```cangjie
public func arc(center: Point, radius: Float32, startAngle: Float64, endAngle: Float64, pen: Pen): Unit
```

**参数**

- `center`: `Point` — 圆心（像素坐标）。
- `radius`: `Float32` — 半径（像素）。
- `startAngle`: `Float64` — 起始角（弧度，自十二点钟方向顺时针）。
- `endAngle`: `Float64` — 终止角（弧度，同一约定）。
- `pen`: `Pen` — 笔画（宽度与颜色）。

### marker

在数据点上居中绘制一个标记字形。`size` 为外接圆半径，不同形状因此保持相近的视觉分量。实心形状以 `color` 填充并把 `edge` 作为轮廓描边；描边形状（`Cross`、`Plus`、`Ring`）没有内部，直接以 `edge` 给定的笔画绘制，省略时使用颜色为 `color`、宽度为 `max(1.2, size × 0.45)` 的默认笔画。[MarkerStyle](MarkerStyle.md) 为 `NoMarker` 或 `size` 不为正时不绘制任何内容。

```cangjie
public func marker(style: MarkerStyle, center: Point, size: Float32, color: Color, edge!: ?Pen = None): Unit
```

**参数**

- `style`: `MarkerStyle` — 标记形状。
- `center`: `Point` — 字形中心（像素坐标）。
- `size`: `Float32` — 外接圆半径（像素）；不为正时不绘制。
- `color`: `Color` — 实心形状的填充色，也是描边形状省略 `edge` 时的笔画颜色。
- `edge!`: `?Pen` — 实心形状的轮廓笔画，描边形状直接以它绘制；默认 `None`（实心形状不描边）。

### text

以 `position` 为左上角绘制文本。字号和字体样式集中在 [TextOptions](TextOptions.md) 中。

```cangjie
public func text(content: String, position: Point, color: Color, options!: TextOptions = TextOptions()): Unit
```

**参数**

- `content`: `String` — 要绘制的文本。
- `position`: `Point` — 左上角（像素坐标）。
- `color`: `Color` — 文本颜色。
- `options!`: [`TextOptions`](TextOptions.md) — 字号、对齐与字体样式；本方法只使用字号和字体样式，默认 `TextOptions()`。

### textAnchored

按两个对齐方式把文本锚定在 `position` 绘制。先测量文本宽高，再按 [TextOptions](TextOptions.md) 中的 [HAlign](HAlign.md)/[VAlign](VAlign.md) 把锚点对到文本的相应边缘或中心。`content` 为空时不绘制任何内容。

```cangjie
public func textAnchored(content: String, position: Point, color: Color, options!: TextOptions = TextOptions()): Unit
```

**参数**

- `content`: `String` — 要绘制的文本；为空时不绘制。
- `position`: `Point` — 锚点（像素坐标）。
- `color`: `Color` — 文本颜色。
- `options!`: [`TextOptions`](TextOptions.md) — 字号、水平/垂直对齐与字体样式；默认 `TextOptions()`。

### textCentered

在矩形内居中绘制文本。

```cangjie
public func textCentered(content: String, rect: Rect, color: Color, options!: TextOptions = TextOptions()): Unit
```

**参数**

- `content`: `String` — 要绘制的文本。
- `rect`: `Rect` — 文本在其中居中的矩形（像素坐标）。
- `color`: `Color` — 文本颜色。
- `options!`: [`TextOptions`](TextOptions.md) — 字号、对齐与字体样式；本方法只使用字号和字体样式，默认 `TextOptions()`。

### textRotated

绘制以 `center` 为中心、旋转 `angleDegrees` 度的文本。顺时针为正，-90 度自下而上——这是旋转轴标题背后的原语。渲染器把字符串一次性栅格化进缓存纹理，再经旋转纹理管线绘制，静态旋转标签只花费一次栅格化而非每帧一次。headless 或空文本时为空操作。

```cangjie
public func textRotated(content: String, center: Point, angleDegrees: Float64, color: Color, options!: TextOptions = TextOptions()): Unit
```

**参数**

- `content`: `String` — 要绘制的文本；为空时不绘制。
- `center`: `Point` — 旋转中心（像素坐标）。
- `angleDegrees`: `Float64` — 旋转角（度，顺时针为正；-90 自下而上）。
- `color`: `Color` — 文本颜色。
- `options!`: [`TextOptions`](TextOptions.md) — 字号、对齐与字体样式；本方法只使用字号和字体样式，默认 `TextOptions()`。

### textStacked

把文本逐字符竖排绘制，水平居中于 `position.x`、自 `position.y` 起向下。[Axes](../axes/Axes.md) 在 `LabelOrientation.Stacked` 下用它排列中日韩文字；默认的 `Vertical` 方向则调用 [`textRotated`](#textrotated) 把整行标题旋转 -90 度，`Horizontal` 把标题横排在坐标轴上方。

按 rune 而非字节逐字符排布，多字节字符不会被拆开；空格前进半行，其余字符前进 0.92 倍行高。`content` 为空时不绘制任何内容。

```cangjie
public func textStacked(content: String, position: Point, color: Color, options!: TextOptions = TextOptions()): Unit
```

**参数**

- `content`: `String` — 要竖排的文本；为空时不绘制。
- `position`: `Point` — 每个字符水平居中的 x 与首个字符顶部 y（像素坐标）。
- `color`: `Color` — 文本颜色。
- `options!`: [`TextOptions`](TextOptions.md) — 字号、对齐与字体样式；本方法只使用字号和字体样式，默认 `TextOptions()`。

### textWidth

返回 `content` 在字号 `size` 下的渲染宽度。

```cangjie
public func textWidth(content: String, size!: Float32 = 13.0, style!: FontStyle = FontStyle.regular): Float32
```

**参数**

- `content`: `String` — 要测量的文本。
- `size!`: `Float32` — 字号；默认 `13.0`。
- `style!`: `FontStyle` — 字体样式；默认 `FontStyle.regular`。

**返回值** `Float32` — 渲染宽度（像素）。

### textHeight

返回字号 `size` 下的行高。

```cangjie
public func textHeight(size!: Float32 = 13.0, style!: FontStyle = FontStyle.regular): Float32
```

**参数**

- `size!`: `Float32` — 字号；默认 `13.0`。
- `style!`: `FontStyle` — 字体样式；默认 `FontStyle.regular`。

**返回值** `Float32` — 行高（像素）。

### stackedTextHeight

返回一次 `textStacked` 调用将占据的高度。按每个字符一行估算：rune 数 × 行高 × 0.92（`textStacked` 中空格实际只前进半行，含空格的文本此估计略偏大）。空字符串返回 `0.0`。

```cangjie
public func stackedTextHeight(content: String, size!: Float32 = 13.0): Float32
```

**参数**

- `content`: `String` — 要竖排的文本。
- `size!`: `Float32` — 字号；默认 `13.0`。

**返回值** `Float32` — 竖排占据的高度（像素）。

### pushClip

把绘制范围收窄为 `rect` 与现有裁剪区的交集。与 `popClip` 配对使用。

```cangjie
public func pushClip(rect: Rect): Unit
```

**参数**

- `rect`: `Rect` — 新的裁剪矩形（像素坐标），与当前生效的裁剪区取交集。

### popClip

恢复到匹配的 `pushClip` 之前的裁剪区。

```cangjie
public func popClip(): Unit
```

### isClosed

画布是否已关闭。

```cangjie
public func isClosed(): Bool
```

**返回值** `Bool` — `close` 调用过后为 `true`。

### close

释放所有缓存的填充纹理。幂等：重复调用是空操作，不会重复释放。

```cangjie
public func close(): Unit
```

## 另请参阅

- [`LineStyle`](LineStyle.md) — 折线的线型
- [`MarkerStyle`](MarkerStyle.md) — 标记字形
- [`Wedge`](Wedge.md)、[`BandGradientOptions`](BandGradientOptions.md)、[`CornerRadii`](CornerRadii.md)、[`TextOptions`](TextOptions.md) — 组合参数对象
- [`WEDGE_EDGE_WIDTH`](constants.md#wedge_edge_width) — 扇形边界重描的笔宽
- [`PlotWindow`](../PlotWindow.md) — 拥有并自动关闭画布的窗口
