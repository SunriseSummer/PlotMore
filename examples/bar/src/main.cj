/*
 * Standalone PlotMore example: bar.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_bar

import plot.{Figure, PlotWindow, WindowOptions}
import plot.core.CategoryScale
import plot.series.BarSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — bar", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** The simplest bar chart: one series over categories, with the values printed. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Quarterly revenue")
    axes.xLabel = "quarter"
    axes.yLabel = "revenue (M USD)"
    // A category scale gives each name a unit-wide band; the bars size themselves to it.
    axes.setXScale(CategoryScale(["Q1", "Q2", "Q3", "Q4"]))
    axes.showGridX = false

    let bars = BarSeries([12.4, 19.1, 7.8, 22.6])
    bars.showValues = true
    bars.valueDecimals = Some(1)
    axes.add(bars)

    figure
}
