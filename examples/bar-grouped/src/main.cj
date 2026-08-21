/*
 * Standalone PlotMore example: bar-grouped.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_bar_grouped

import plot.{Figure, PlotWindow, WindowOptions}
import plot.core.CategoryScale
import plot.series.{BarGroup, BarSeries}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — bar-grouped", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Several series side by side within each category band. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Revenue by region")
    figure.subtitle = "Grouped bars compare series within a category"
    axes.xLabel = "quarter"
    axes.yLabel = "revenue (M USD)"
    axes.setXScale(CategoryScale(["Q1", "Q2", "Q3", "Q4"]))
    axes.showGridX = false

    // BarGroup assigns the slots: a bar cannot know its position from its own values alone.
    let grouped = BarGroup.grouped(
        [
            BarSeries([12.4, 19.1, 7.8, 22.6], label: "EMEA"),
            BarSeries([9.2, 14.8, 11.3, 18.1], label: "Americas"),
            BarSeries([5.7, 8.2, 9.9, 12.4], label: "APAC")
        ]
    )
    for (series in grouped) {
        axes.add(series)
    }

    figure
}
