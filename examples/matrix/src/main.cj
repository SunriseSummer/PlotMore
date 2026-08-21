/*
 * Standalone PlotMore example: matrix.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_matrix

import std.collection.ArrayList
import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.ColorBar
import plot.core.{Bounds, CategoryScale, Colormap}
import plot.series.HeatmapSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — matrix", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * A labelled correlation matrix.
 *
 * `originTop` puts row 0 at the top, matching how a matrix is written; a diverging colormap centres
 * the scale on zero so positive and negative correlations read as opposites rather than as
 * "more" and "less".
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Feature correlation")
    figure.subtitle = "A diverging map centred on zero: sign is the message"
    axes.showGrid = false
    axes.showTicks = false

    let names = ["temp", "humidity", "pressure", "wind", "rainfall", "yield"]
    axes.setXScale(CategoryScale(names))
    axes.setYScale(CategoryScale(reversedNames(names)))

    let matrix = HeatmapSeries(correlationValues(), rows: 6, columns: 6)
    matrix.map = Some(Colormap.coolWarm())
    // Pin the range symmetrically so the map's neutral midpoint lands exactly on zero.
    matrix.valueRange = Some(Bounds(-1.0, 1.0))
    matrix.originTop = true
    matrix.showValues = true
    matrix.valueDecimals = Some(2)
    matrix.cellGap = 1.5
    matrix.cornerRadius = 3.0
    axes.add(matrix)

    let bar = ColorBar(Bounds(-1.0, 1.0), Colormap.coolWarm())
    bar.label = "r"
    axes.setColorBar(bar)

    figure
}

/** Row-major values kept separate so the chart construction remains readable. */
func correlationValues(): Array<Float64> {
    [
        1.00,
        -0.42,
        0.18,
        0.05,
        -0.61,
        0.72,
        -0.42,
        1.00,
        -0.23,
        -0.11,
        0.68,
        -0.35,
        0.18,
        -0.23,
        1.00,
        -0.55,
        -0.12,
        0.09,
        0.05,
        -0.11,
        -0.55,
        1.00,
        0.21,
        -0.04,
        -0.61,
        0.68,
        -0.12,
        0.21,
        1.00,
        -0.48,
        0.72,
        -0.35,
        0.09,
        -0.04,
        -0.48,
        1.00
    ]
}

func reversedNames(names: Array<String>): Array<String> {
    let result = ArrayList<String>()
    var i = names.size - 1
    while (i >= 0) {
        result.add(names[i])
        i -= 1
    }
    result.toArray()
}
