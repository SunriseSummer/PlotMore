# interactive：手工装配交互组件

展示如何不依赖 `addStandardToolbar()` 的快捷入口，逐个装配保存、平移、框选缩放、复位、轴锁定和主题切换按钮。这是一个完整、独立的仓颉可执行项目。

## 演示要点

- 用 `Toolbar`、`ToolButton` 和 `ToolIcon` 组织自定义工具栏。
- 在 `PanZoom` 与 `BoxZoom` 模式之间保持互斥状态。
- 组合悬停数据点读数、原始光标坐标状态条和自定义 y 轴锁定按钮。
- 数据由固定随机种子生成，重复运行具有一致的信号形态。

## 文件结构

| 文件 | 职责 |
|---|---|
| [main.cj](src/main.cj) | 窗口入口、交互组件装配与示例 Figure。 |
| [main_test.cj](src/main_test.cj) | 无窗口构建 Figure，并核对预期的面板布局。 |
| [data.cj](src/data.cj) | 本示例所需的最小确定性数据生成器。 |

## 运行

在仓库根目录执行：

```powershell
cd examples/interactive
cjpm run
```
