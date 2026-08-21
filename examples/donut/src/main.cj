/*
 * Standalone PlotMore example: donut.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_donut

import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.{LegendPosition, PieAxes, PieLabelMode, PieSlice}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — donut", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * A donut, with the total in the hole.
 *
 * That hole is the donut's real advantage over a pie: it is the one place on the chart where an
 * absolute number can sit and be read directly, rather than inferred from an angle.
 */
func buildFigure(): Figure {
    let figure = Figure("Storage by category")

    let donut = PieAxes(
        [
            PieSlice(412.0, label: "Media"),
            PieSlice(268.0, label: "Backups"),
            PieSlice(154.0, label: "Documents"),
            PieSlice(96.0, label: "Applications"),
            PieSlice(48.0, label: "System")
        ]
    )
    donut.innerRadius = 0.58
    donut.labelMode = PieLabelMode.NoLabel
    donut.donutLabel = "978 GB"
    donut.donutSublabel = "of 2 TB used"
    donut.legend.position = LegendPosition.OutsideRight
    figure.addPanel(donut)

    figure
}
