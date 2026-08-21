[plot](../../index.md) › [plot.canvas](index.md) › 常量与变量

# 常量与变量 — plot.canvas

### WEDGE_EDGE_WIDTH

[Canvas.fillWedge](Canvas.md#fillwedge) 沿不透明扇形边界重描的羽化抗锯齿笔画宽度（像素）。笔画居中于边界上，扇形因此每侧外扩其宽度的一半；在扇形之间留缝的调用方（[PieAxes.sliceGap](../axes/PieAxes.md#slicegap)）须为每道缝预算一个完整宽度。

```cangjie
public const WEDGE_EDGE_WIDTH: Float32 = 1.2
```

`Canvas.fillWedge` 在 `smoothEdge` 开启时，使用该宽度的羽化描边减轻扇形边缘锯齿。半透明填充会跳过描边，避免边缘颜色重复叠加。
