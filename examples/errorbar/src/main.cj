/*
 * Standalone PlotMore example: errorbar.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_errorbar

import plot.{Figure, PlotWindow, WindowOptions}
import plot.canvas.{LineStyle, MarkerStyle}
import plot.series.ErrorBarSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — errorbar", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Points with asymmetric uncertainty in both axes. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Reaction rate against temperature")
    figure.subtitle = "Error bars are one standard error; the interval is asymmetric by construction"
    axes.xLabel = "temperature (°C)"
    axes.yLabel = "rate (1/s)"

    let temperature = [20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0]
    let rate = [0.11, 0.19, 0.34, 0.55, 0.92, 1.42, 2.10]
    let below = [0.02, 0.03, 0.04, 0.06, 0.09, 0.13, 0.20]
    let above = [0.03, 0.05, 0.07, 0.11, 0.16, 0.24, 0.38]

    let measured = ErrorBarSeries(temperature, rate, label: "measured")
    measured.setYErrorRange(below, above)
    measured.setXError([1.5, 1.5, 1.5, 1.5, 1.5, 1.5, 1.5])
    measured.marker = MarkerStyle.Circle
    measured.connect = true
    measured.lineStyle = LineStyle.Dashed
    axes.add(measured)

    figure
}
