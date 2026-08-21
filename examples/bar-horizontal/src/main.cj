/*
 * Standalone PlotMore example: bar-horizontal.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_bar_horizontal

import plot.{Figure, PlotWindow, WindowOptions}
import plot.core.CategoryScale
import plot.series.{BarOrientation, BarSeries}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — bar-horizontal", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * Horizontal bars.
 *
 * The right choice when category names are long: they get the full panel width to read across,
 * instead of being crushed under a vertical axis.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Time spent per stage")
    axes.xLabel = "duration (ms)"
    // The category axis is y for horizontal bars, so the scales swap.
    axes.setYScale(CategoryScale(["parse", "type check", "optimise", "codegen", "link", "package"]))
    axes.showGridY = false

    let bars = BarSeries([142.0, 388.0, 265.0, 431.0, 96.0, 58.0])
    bars.orientation = BarOrientation.Horizontal
    bars.showValues = true
    bars.valueDecimals = Some(0)
    axes.add(bars)

    figure
}
