[plot](../../index.md) › [plot.canvas](index.md) › CornerRadii

# CornerRadii

`plot.canvas` 中的 public struct

矩形四个角各自独立的圆角半径。字段顺序沿矩形顺时针为左上、右上、右下、左下；字段只读。

## 声明

```cangjie
public struct CornerRadii
```

## 示例

```cangjie verify
package demo

import plot.canvas.CornerRadii

main(): Unit {
    let cap = CornerRadii(topLeft: 4.0, topRight: 4.0)
    println(cap.bottomLeft) // 输出: 0.000000
}
```

## 构造函数

```cangjie
public init(topLeft!: Float32 = 0.0, topRight!: Float32 = 0.0, bottomRight!: Float32 = 0.0, bottomLeft!: Float32 = 0.0)
```

**参数**

- `topLeft!`: `Float32` — 左上角半径，默认 `0.0`。
- `topRight!`: `Float32` — 右上角半径，默认 `0.0`。
- `bottomRight!`: `Float32` — 右下角半径，默认 `0.0`。
- `bottomLeft!`: `Float32` — 左下角半径，默认 `0.0`。

## 字段

```cangjie
public let topLeft: Float32
public let topRight: Float32
public let bottomRight: Float32
public let bottomLeft: Float32
```

## 另请参阅

- [`Canvas.fillPerCornerRect`](Canvas.md#fillpercornerrect) — 使用四角半径填充矩形
