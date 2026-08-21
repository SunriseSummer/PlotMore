/*
 * Standalone PlotMore example: step.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_step

import std.math.{cos, exp, sin}
import plot.{Figure, PlotWindow, WindowOptions}
import plot.canvas.MarkerStyle
import plot.series.{StemSeries, StepSeries}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — step", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Step and stem plots — the honest renderings for signals that are not continuous. */
func buildFigure(): Figure {
    let figure = Figure("Discrete signals")
    figure.subtitle = "A step holds its value between samples; a stem says the gaps are not data"
    figure.setGrid(2, 1)

    let stepAxes = figure.addAxes()
    stepAxes.title = "Step: a state that holds until it changes"
    stepAxes.xLabel = "time (s)"
    stepAxes.yLabel = "level"
    let times = Data.linspace(0.0, 10.0, 16)
    let levels = Data.map(times) {t => Float64(Int64(sin(t * 0.7) * 3.0 + 3.0))}
    let steps = StepSeries(times, levels, label: "mode")
    steps.marker = MarkerStyle.Circle
    steps.fillTo = Some(0.0)
    stepAxes.add(steps)

    let stemAxes = figure.addAxes()
    stemAxes.title = "Stem: samples of a discrete sequence"
    stemAxes.xLabel = "n"
    stemAxes.yLabel = "amplitude"
    let n = Data.linspace(0.0, 24.0, 25)
    let impulse = Data.map(n) {k => exp(-k * 0.12) * cos(k * 0.9)}
    stemAxes.add(StemSeries(n, impulse, label: "h[n]"))

    figure
}
