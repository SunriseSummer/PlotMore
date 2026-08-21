[plot](../../index.md) › [plot.canvas](index.md) › TextOptions

# TextOptions

`plot.canvas` 中的 public struct

Canvas 文本原语共享的字号、水平/垂直对齐与字体样式。字段只读；`textAnchored` 使用全部字段，其余文本方法只读取适用于自身语义的字号和样式。

## 声明

```cangjie
public struct TextOptions
```

## 示例

```cangjie verify
package demo

import plot.canvas.{HAlign, TextOptions, VAlign}

main(): Unit {
    let options = TextOptions(size: 16.0, hAlign: HAlign.Center, vAlign: VAlign.Bottom)
    println(options.size) // 输出: 16.000000
}
```

## 构造函数

```cangjie
public init(size!: Float32 = 13.0, hAlign!: HAlign = HAlign.Left, vAlign!: VAlign = VAlign.Top, style!: FontStyle = FontStyle.regular)
```

**参数**

- `size!`: `Float32` — 字号，默认 `13.0`。
- `hAlign!`: [`HAlign`](HAlign.md) — 水平锚定方式，默认 `HAlign.Left`。
- `vAlign!`: [`VAlign`](VAlign.md) — 垂直锚定方式，默认 `VAlign.Top`。
- `style!`: `FontStyle` — 字体样式，默认 `FontStyle.regular`。

## 字段

```cangjie
public let size: Float32
public let hAlign: HAlign
public let vAlign: VAlign
public let style: FontStyle
```

## 另请参阅

- [`Canvas.text`](Canvas.md#text)、[`Canvas.textAnchored`](Canvas.md#textanchored)、[`Canvas.textRotated`](Canvas.md#textrotated) — 使用这些选项的文本方法
