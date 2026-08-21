/*
 * Standalone PlotMore example: line-styles.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_line_styles

import std.math.{cos, sin}
import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.LegendPosition
import plot.canvas.{LineStyle, MarkerStyle}
import plot.series.LineSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — line-styles", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Every stroke style, marker and the smoothing option, side by side. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Line styles and markers")
    figure.subtitle = "Each series is offset so the styles can be compared directly"
    axes.xLabel = "x"
    axes.yLabel = "series (offset)"
    axes.legend.position = LegendPosition.OutsideRight

    let xs = Data.linspace(0.0, 10.0, 60)
    let styles = [LineStyle.Solid, LineStyle.Dashed, LineStyle.Dotted, LineStyle.DashDot]
    let names = ["Solid", "Dashed", "Dotted", "DashDot"]
    for (i in 0..styles.size) {
        let offset = Float64(styles.size - i) * 1.2
        let series = LineSeries(xs, Data.map(xs) {x => sin(x) * 0.35 + offset}, label: names[i])
        series.style = styles[i]
        axes.add(series)
    }

    // A sparse series with markers and no line: the scatter-like form of a LineSeries.
    let sparse = Data.linspace(0.0, 10.0, 12)
    let marked = LineSeries(sparse, Data.map(sparse) {x => cos(x) * 0.35}, label: "markers only")
    marked.style = LineStyle.NoLine
    marked.marker = MarkerStyle.Circle
    axes.add(marked)

    // Smoothing invents values between samples, so it is off by default and shown here beside
    // the raw polyline it replaces.
    let coarse = Data.linspace(0.0, 10.0, 9)
    let raw = LineSeries(coarse, Data.map(coarse) {x => sin(x * 0.8) * 0.4 - 1.4}, label: "raw samples")
    raw.marker = MarkerStyle.Diamond
    axes.add(raw)

    let smoothed = LineSeries(coarse, Data.map(coarse) {x => sin(x * 0.8) * 0.4 - 2.6}, label: "smoothed")
    smoothed.smooth = true
    smoothed.marker = MarkerStyle.Diamond
    axes.add(smoothed)

    figure
}
