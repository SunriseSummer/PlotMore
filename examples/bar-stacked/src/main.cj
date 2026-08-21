/*
 * Standalone PlotMore example: bar-stacked.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_bar_stacked

import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.LegendPosition
import plot.core.CategoryScale
import plot.series.{BarGroup, BarSeries}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — bar-stacked", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * Stacked bars, including negative values.
 *
 * Positive and negative segments stack away from zero independently, so a mixed-sign column grows
 * both up and down rather than cancelling into an unreadable overlap.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Cash flow by quarter")
    figure.subtitle = "Positive and negative segments stack away from zero"
    axes.xLabel = "quarter"
    axes.yLabel = "flow (M USD)"
    axes.setXScale(CategoryScale(["Q1", "Q2", "Q3", "Q4"]))
    axes.showGridX = false
    axes.legend.position = LegendPosition.OutsideRight

    let stacked = BarGroup.stacked(
        [
            BarSeries([8.0, 11.0, 6.0, 14.0], label: "product"),
            BarSeries([4.0, 5.5, 3.2, 7.1], label: "services"),
            BarSeries([-3.1, -4.2, -5.8, -3.4], label: "operating cost"),
            BarSeries([-1.2, -1.5, -2.1, -1.8], label: "tax")
        ]
    )
    for (series in stacked) {
        axes.add(series)
    }

    figure
}
