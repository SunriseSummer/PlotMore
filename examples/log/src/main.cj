/*
 * Standalone PlotMore example: log.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_log

import std.math.{log, pow}
import plot.{Figure, PlotWindow, WindowOptions}
import plot.canvas.LineStyle
import plot.core.{Bounds, LogScale}
import plot.series.LineSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — log", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * A logarithmic y axis across six decades.
 *
 * A log scale cannot express zero or a negative value. Rather than dropping such points silently,
 * the scale reports what it accepts and the series breaks its line there — visible as a gap.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Algorithmic complexity")
    figure.subtitle = "A log axis makes ratios comparable across six decades"
    axes.xLabel = "input size n"
    axes.yLabel = "operations"
    axes.setYScale(LogScale(Bounds(1.0, 1.0e6)))

    let sizes = Data.linspace(1.0, 1000.0, 200)
    axes.add(LineSeries(sizes, Data.map(sizes) {n => n}, label: "O(n)"))
    let logLinear = LineSeries(sizes, Data.map(sizes) {n => n * logOf(n)}, label: "O(n log n)")
    logLinear.style = LineStyle.Dashed
    axes.add(logLinear)
    let quadratic = LineSeries(sizes, Data.map(sizes) {n => n * n}, label: "O(n²)")
    quadratic.style = LineStyle.DashDot
    axes.add(quadratic)
    let root = LineSeries(sizes, Data.map(sizes) {n => pow(n, 0.5)}, label: "O(√n)")
    root.style = LineStyle.Dotted
    axes.add(root)

    figure
}

// std.math has no natural-log-of-n helper that reads well inline; n >= 1 here by construction.
func logOf(n: Float64): Float64 {
    if (n <= 1.0) {
        return 1.0
    }
    log(n)
}
