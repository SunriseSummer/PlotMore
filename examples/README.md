# PlotMore 独立示例

`examples/` 包含 29 个可独立构建、运行和阅读的仓颉可执行项目。每个目录都有自己的
`cjpm.toml`、`README.md` 和 `src/`，只依赖仓库根目录的 PlotMore；示例之间没有源码依赖，
因此可以直接复制关注的项目作为新应用起点。

## 运行单个示例

从仓库根目录进入目标项目：

```powershell
cd examples/line
cjpm run
```

常规绘图示例默认启用标准工具栏、悬停读数和光标状态，可以缩放、平移、切换主题与保存图片。
[`interactive`](interactive/README.md) 项目则手工装配这些组件，用于展示扩展方式。

## 按主题选择

### 趋势、区间与离散信号

| 项目 | 演示重点 | 预览 |
|---|---|---|
| [line](line/README.md) | 折线、虚线和渐变面积填充 | [PNG](gallery/line.png) |
| [line-styles](line-styles/README.md) | 全部线型、标记和曲线平滑 | [PNG](gallery/line-styles.png) |
| [step](step/README.md) | 阶梯信号与火柴杆离散序列 | [PNG](gallery/step.png) |
| [area](area/README.md) | 单系列渐变面积图 | [PNG](gallery/area.png) |
| [area-stacked](area-stacked/README.md) | 随时间变化的组成与总量 | [PNG](gallery/area-stacked.png) |
| [band](band/README.md) | 均值曲线与置信区间带 | [PNG](gallery/band.png) |

### 比较、关系与误差

| 项目 | 演示重点 | 预览 |
|---|---|---|
| [scatter](scatter/README.md) | 散点与最小二乘趋势线 | [PNG](gallery/scatter.png) |
| [bubble](bubble/README.md) | 标记面积和颜色的多维编码 | [PNG](gallery/bubble.png) |
| [bar](bar/README.md) | 带数值标签的基础柱状图 | [PNG](gallery/bar.png) |
| [bar-grouped](bar-grouped/README.md) | 分类内并排比较多个系列 | [PNG](gallery/bar-grouped.png) |
| [bar-stacked](bar-stacked/README.md) | 含负值的正负独立堆叠 | [PNG](gallery/bar-stacked.png) |
| [bar-horizontal](bar-horizontal/README.md) | 适合长分类名称的水平条形 | [PNG](gallery/bar-horizontal.png) |
| [errorbar](errorbar/README.md) | x/y 方向的非对称误差 | [PNG](gallery/errorbar.png) |

### 分布

| 项目 | 演示重点 | 预览 |
|---|---|---|
| [histogram](histogram/README.md) | 密度直方图与核密度曲线 | [PNG](gallery/histogram.png) |
| [boxplot](boxplot/README.md) | 四分位数、须、均值和离群点 | [PNG](gallery/boxplot.png) |
| [violin](violin/README.md) | 分布密度与双峰结构 | [PNG](gallery/violin.png) |

### 构成、场与多指标

| 项目 | 演示重点 | 预览 |
|---|---|---|
| [pie](pie/README.md) | 少量分类的整体构成 | [PNG](gallery/pie.png) |
| [donut](donut/README.md) | 环孔总量与外置图例 | [PNG](gallery/donut.png) |
| [radar](radar/README.md) | 统一量程下的多指标轮廓 | [PNG](gallery/radar.png) |
| [heatmap](heatmap/README.md) | 二维标量场与连续颜色条 | [PNG](gallery/heatmap.png) |
| [matrix](matrix/README.md) | 带数值的发散色图相关矩阵 | [PNG](gallery/matrix.png) |
| [contour](contour/README.md) | 热力背景与等高线叠加 | [PNG](gallery/contour.png) |

### 组合、样式与交互

| 项目 | 演示重点 | 预览 |
|---|---|---|
| [log](log/README.md) | 跨六个数量级的对数轴 | [PNG](gallery/log.png) |
| [annotations](annotations/README.md) | 参考线、区间带与锚定文字 | [PNG](gallery/annotations.png) |
| [subplots](subplots/README.md) | 2×2 多面板 Figure | [PNG](gallery/subplots.png) |
| [mixed](mixed/README.md) | 柱形、区间和趋势线共用面板 | [PNG](gallery/mixed.png) |
| [themes](themes/README.md) | 内置主题与调色板对比 | [PNG](gallery/themes.png) |
| [dashboard](dashboard/README.md) | 深色综合服务报表 | [PNG](gallery/dashboard.png) |
| [interactive](interactive/README.md) | 手工装配工具栏与交互模式 | — |

## 批量构建

`examples/cjpm.toml` 是只负责批量验收的 workspace；它不会改变任何成员项目独立运行的能力。

```powershell
cd examples
cjpm build
cjpm test
```

如果只修改一个案例，优先在其目录运行 `cjpm build` 和 `cjpm run`；提交前再从
`examples/` 执行 workspace 构建，防止其他案例随主库 API 演进而失效。

## 目录约定

```text
examples/
├── cjpm.toml             # 29 个成员的批量构建 workspace
├── README.md             # 本索引
├── gallery/              # 已审核的画廊预览图
└── <example>/
    ├── cjpm.toml         # 独立 executable 项目
    ├── README.md         # 案例目标、核心 API 和运行方法
    └── src/
        ├── main.cj       # 窗口入口与完整构图逻辑
        ├── main_test.cj  # 无窗口执行构图并核对面板布局
        └── data.cj       # 仅在需要时存在；最小确定性数据辅助
```

每个项目只保留自身需要的辅助函数，不依赖隐藏的共享 examples 包。涉及随机样本的案例使用固定种子，
使重复运行、截图比较和问题复现保持稳定。
