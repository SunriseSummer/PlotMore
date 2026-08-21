[plot](../../index.md) › plot.canvas

# plot.canvas

```cangjie
import plot.canvas.{Canvas, LineStyle, MarkerStyle, TextOptions, Wedge}
```

本包提供 [`Canvas`](Canvas.md) 绘制接口，以及线型、标记和文本对齐类型。`Canvas` 将 `sdl` 渲染器的基础图元封装为条带、扇形、标记和锚定文本等图表原语。自定义系列和组件也通过该接口绘制。样式类型可由 [`plot.series`](../series/index.md) 直接复用。

## 类型

**类**

| 类型 | 说明 |
|---|---|
| [`Canvas`](Canvas.md) | Canvas 在 `Renderer` 之上提供图表需要的填充、折线、标记、扇形和文本绘制方法。 |

**结构体**

| 类型 | 说明 |
|---|---|
| [`Wedge`](Wedge.md) | 一个环形扇形的圆心、内外半径与起止角。 |
| [`BandGradientOptions`](BandGradientOptions.md) | 色图条带的取样区间与上下边界透明度。 |
| [`CornerRadii`](CornerRadii.md) | 矩形四个角各自独立的圆角半径。 |
| [`TextOptions`](TextOptions.md) | Canvas 文本原语共享的字号、对齐方式与字体样式。 |

**枚举**

| 类型 | 说明 |
|---|---|
| [`LineStyle`](LineStyle.md) | 数据线的线型：虚线花纹以线宽的倍数表示，线加粗后节奏不变。 |
| [`MarkerStyle`](MarkerStyle.md) | 数据点处的标记字形：形状居中于数据点、以外接圆半径定尺寸，同尺寸下视觉分量相近。 |
| [`HAlign`](HAlign.md) | 文本的水平锚定方式：锚点落在文本的左缘、水平中心或右缘。 |
| [`VAlign`](VAlign.md) | 文本的垂直锚定方式：锚点落在文本的顶缘、垂直中心或底缘。 |

## 常量与变量

| 常量 | 说明 |
|---|---|
| [`WEDGE_EDGE_WIDTH`](constants.md#wedge_edge_width) | [Canvas.fillWedge](Canvas.md#fillwedge) 沿不透明扇形边界重描的羽化抗锯齿笔画宽度（像素）。 |
