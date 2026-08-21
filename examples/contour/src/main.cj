/*
 * Standalone PlotMore example: contour.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_contour

import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.ColorBar
import plot.core.{Bounds, Colormap}
import plot.series.{ContourSeries, HeatmapSeries}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — contour", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Contour lines traced by marching squares, over a shaded field. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Contour lines")
    figure.subtitle = "Marching squares over the same field, shaded underneath for context"
    axes.xLabel = "x"
    axes.yLabel = "y"
    axes.showGrid = false

    // The heatmap gives the field a background; the contours give it readable levels.
    let heat = HeatmapSeries.fromFunction(70, 70, Bounds(-3.0, 3.0), Bounds(-3.0, 3.0)) {
        x, y => Data.peakAt(x, y)
    }
    heat.map = Some(Colormap.viridis())
    heat.opacity = 0.55
    heat.cellGap = 0.0
    axes.add(heat)

    let contour = ContourSeries.fromFunction(90, 90, Bounds(-3.0, 3.0), Bounds(-3.0, 3.0)) {
        x, y => Data.peakAt(x, y)
    }
    contour.label = "level"
    contour.levelCount = 12
    contour.lineWidth = 1.2
    contour.map = Some(Colormap.viridis())
    axes.add(contour)

    let bar = ColorBar(heat.resolvedValueRange(), Colormap.viridis())
    bar.label = "value"
    axes.setColorBar(bar)

    figure
}
