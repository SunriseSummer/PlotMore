/*
 * Standalone PlotMore example: area.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_area

import std.math.sin
import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.LabelOrientation
import plot.series.AreaSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — area", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** A single area with a gradient fade to the baseline — the modern default for a filled series. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Daily active users")
    axes.xLabel = "day"
    axes.yLabel = "users (thousands)"
    // The default y-title is rotated vertical on the left; this panel shows the dashboard-style
    // horizontal alternative, which sits above the axis instead.
    axes.yLabelOrientation = LabelOrientation.Horizontal

    let days = Data.linspace(0.0, 90.0, 91)
    let source = Data.random(2468)
    let users = Data.map(days) {d => 40.0 + d * 0.42 + sin(d / 6.0) * 5.0 + source.nextGaussianFloat64() * 1.6}

    let area = AreaSeries(days, users, label: "active users")
    axes.add(area)

    figure
}
