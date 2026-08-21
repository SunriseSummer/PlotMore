[plot](../../index.md) › [plot.canvas](index.md) › Wedge

# Wedge

`plot.canvas` 中的 public struct

一个环形扇形的几何参数。角度使用弧度制，从十二点方向起顺时针增加；字段只读，需要另一段几何时构造新值。

## 声明

```cangjie
public struct Wedge
```

## 示例

```cangjie verify
package demo

import plot.canvas.Wedge
import plot.core.Point

main(): Unit {
    let wedge = Wedge(Point(120.0, 90.0), 36.0, 72.0, 0.0, 1.5707963267948966)
    println(wedge.outerRadius) // 输出: 72.000000
}
```

## 构造函数

```cangjie
public init(center: Point, innerRadius: Float32, outerRadius: Float32, startAngle: Float64, endAngle: Float64)
```

**参数**

- `center`: `Point` — 扇形圆心（逻辑像素）。
- `innerRadius`: `Float32` — 内半径；`Canvas.fillWedge` 会把负值按零处理。
- `outerRadius`: `Float32` — 外半径；不为正时 `Canvas.fillWedge` 不绘制。
- `startAngle`: `Float64` — 起始角，弧度，从十二点方向顺时针。
- `endAngle`: `Float64` — 终止角，使用相同角度约定。

## 字段

```cangjie
public let center: Point
public let innerRadius: Float32
public let outerRadius: Float32
public let startAngle: Float64
public let endAngle: Float64
```

## 另请参阅

- [`Canvas.fillWedge`](Canvas.md#fillwedge) — 填充此结构描述的扇形
