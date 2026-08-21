# errorbar：非对称误差棒

同时表达 x/y 方向的不确定性、中心标记与连接线。这是一个完整、独立的仓颉可执行项目，只依赖仓库根目录的 PlotMore 库。

![errorbar](../gallery/errorbar.png)

## 演示要点

- 同时表达 x/y 方向的不确定性、中心标记与连接线。
- 核心 API：`ErrorBarSeries`、`setYErrorRange`、`setXError`。
- 窗口默认启用标准工具栏、悬停读数和光标状态，可直接缩放、平移与保存。

## 文件结构

| 文件 | 职责 |
|---|---|
| [main.cj](src/main.cj) | 窗口入口和本案例的完整构图逻辑。 |
| [main_test.cj](src/main_test.cj) | 无窗口构建 Figure，并核对预期的面板布局。 |

## 运行

在仓库根目录执行：

```powershell
cd examples/errorbar
cjpm run
```
