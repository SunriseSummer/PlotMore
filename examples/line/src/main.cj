/*
 * Standalone PlotMore example: line.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_line

import std.math.exp
import plot.{Figure, PlotWindow, WindowOptions}
import plot.canvas.LineStyle
import plot.series.LineSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — line", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * The starting point: a line, a gradient fill, and a legend.
 *
 * `fillTo` is what turns a line into an area chart — the fill fades toward the baseline, which
 * keeps a second series readable underneath it.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Damped oscillation")
    figure.subtitle = "Two modes of a decaying signal"
    axes.xLabel = "time (s)"
    axes.yLabel = "amplitude"

    let times = Data.linspace(0.0, 12.0, 300)

    let fast = LineSeries(times, Data.damped(times, 3.0, 0.18), label: "3.0 Hz mode")
    fast.fillTo = Some(0.0)
    axes.add(fast)

    let slow = LineSeries(times, Data.damped(times, 1.2, 0.10), label: "1.2 Hz mode")
    slow.style = LineStyle.Dashed
    axes.add(slow)

    let envelope = LineSeries(times, Data.map(times) {t => exp(-0.18 * t)}, label: "envelope")
    envelope.style = LineStyle.Dotted
    envelope.width = Some(1.4)
    axes.add(envelope)

    figure
}
