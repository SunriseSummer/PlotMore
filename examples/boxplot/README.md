# boxplot：箱线图

比较多组分布的四分位数、须、均值和离群点。这是一个完整、独立的仓颉可执行项目，只依赖仓库根目录的 PlotMore 库。

![boxplot](../gallery/boxplot.png)

## 演示要点

- 比较多组分布的四分位数、须、均值和离群点。
- 核心 API：`BoxPlotSeries`、`CategoryScale`、`showMean`。
- 窗口默认启用标准工具栏、悬停读数和光标状态，可直接缩放、平移与保存。

## 文件结构

| 文件 | 职责 |
|---|---|
| [main.cj](src/main.cj) | 窗口入口和本案例的完整构图逻辑。 |
| [main_test.cj](src/main_test.cj) | 无窗口构建 Figure，并核对预期的面板布局。 |
| [data.cj](src/data.cj) | 本示例所需的最小确定性数据生成器。 |

## 运行

在仓库根目录执行：

```powershell
cd examples/boxplot
cjpm run
```
