/*
 * Standalone PlotMore example: heatmap.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_heatmap

import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.ColorBar
import plot.core.{Bounds, Colormap}
import plot.series.HeatmapSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — heatmap", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** A heatmap of a scalar field, with the colour bar that makes it readable. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Scalar field")
    figure.subtitle = "A heatmap without a colour bar is a picture, not a measurement"
    axes.xLabel = "x"
    axes.yLabel = "y"
    axes.showGrid = false

    let heat = HeatmapSeries.fromFunction(80, 110, Bounds(-3.0, 3.0), Bounds(-3.0, 3.0)) {
        x, y => Data.peakAt(x, y)
    }
    heat.map = Some(Colormap.magma())
    heat.cellGap = 0.0
    axes.add(heat)

    let bar = ColorBar(heat.resolvedValueRange(), Colormap.magma())
    bar.label = "value"
    axes.setColorBar(bar)

    figure
}
