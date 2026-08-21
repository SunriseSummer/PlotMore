[plot](../../index.md) › [plot.canvas](index.md) › BandGradientOptions

# BandGradientOptions

`plot.canvas` 中的 public struct

色图条带的取样区间与上下边界透明度。字段只读，默认值表示使用完整色图并使两条边界完全不透明。

## 声明

```cangjie
public struct BandGradientOptions
```

## 示例

```cangjie verify
package demo

import plot.canvas.BandGradientOptions

main(): Unit {
    let options = BandGradientOptions(fromT: 0.2, toT: 0.8, lowerAlpha: 0.15)
    println(options.fromT) // 输出: 0.200000
}
```

## 构造函数

```cangjie
public init(fromT!: Float64 = 0.0, toT!: Float64 = 1.0, upperAlpha!: Float32 = 1.0, lowerAlpha!: Float32 = 1.0)
```

**参数**

- `fromT!`: `Float64` — 第一个采样点的色图位置；绘制时超出 `[0, 1]` 的部分截断，默认 `0.0`。
- `toT!`: `Float64` — 最后一个采样点的色图位置；绘制时超出 `[0, 1]` 的部分截断，默认 `1.0`。
- `upperAlpha!`: `Float32` — 上边界处的不透明度，默认 `1.0`。
- `lowerAlpha!`: `Float32` — 下边界处的不透明度，默认 `1.0`。

## 字段

```cangjie
public let fromT: Float64
public let toT: Float64
public let upperAlpha: Float32
public let lowerAlpha: Float32
```

## 另请参阅

- [`Canvas.fillBandGradient`](Canvas.md#fillbandgradient) — 使用这些选项填充色图条带
