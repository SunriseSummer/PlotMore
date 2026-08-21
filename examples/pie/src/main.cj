/*
 * Standalone PlotMore example: pie.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_pie

import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.{PieAxes, PieLabelMode, PieSlice}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — pie", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * A pie chart.
 *
 * Worth knowing: angle is a poor encoding for comparison, and a bar chart beats a pie for almost
 * any "which is bigger" question. A pie earns its place when the message is part-of-whole across a
 * handful of slices, which is the case shown here.
 */
func buildFigure(): Figure {
    let figure = Figure("Browser share")
    figure.subtitle = "A pie answers 'what fraction', not 'which is bigger'"

    let pie = PieAxes([
        PieSlice(64.2, label: "Chrome"),
        PieSlice(18.7, label: "Safari"),
        PieSlice(9.1, label: "Edge"),
        PieSlice(5.0, label: "Firefox"),
        PieSlice(3.0, label: "Other", explode: 0.08)
    ])
    pie.labelMode = PieLabelMode.Percent
    pie.percentDecimals = 1
    figure.addPanel(pie)

    figure
}
