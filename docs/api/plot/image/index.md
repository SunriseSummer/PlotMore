[plot](../../index.md) › plot.image

# plot.image

```cangjie
import plot.image.{ImageBuffer, Bmp, Png}
```

本包提供 RGBA 图像缓冲、BMP 解码和 PNG 编码。导出 PNG 时，[`FigureExport`](../FigureExport.md) 先通过 `sdl` 捕获 BMP，再由 [`Bmp`](Bmp.md) 解码并交给 [`Png`](Png.md) 编码。deflate 压缩及 CRC-32、Adler-32 校验属于内部实现。

## 类型

**类**

| 类型 | 说明 |
|---|---|
| [`ImageBuffer`](ImageBuffer.md) | 行主序的 8 位 RGBA 图像，每像素 4 字节。 |
| [`Bmp`](Bmp.md) | 读取 `sdl` 渲染器截屏所用的规范 BGR(A) BMP，并转换为 RGBA 图像。 |
| [`Png`](Png.md) | 最小化的 PNG 编码器：8 位 RGBA、无隔行扫描、单个 IDAT 块。 |
