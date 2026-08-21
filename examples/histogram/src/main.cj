/*
 * Standalone PlotMore example: histogram.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_histogram

import plot.{Figure, PlotWindow, WindowOptions}
import plot.core.Bounds
import plot.series.{HistogramNorm, HistogramSeries, LineSeries, Stats}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — histogram", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * A histogram with a kernel density estimate over it.
 *
 * Both are normalised to density so they share a y axis — a count histogram and a density curve
 * have different units and overlaying them without normalising is simply wrong.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Measurement distribution")
    figure.subtitle = "Histogram normalised to density, with a Gaussian kernel estimate"
    axes.xLabel = "value"
    axes.yLabel = "density"

    let source = Data.random(31337)
    let samples = Data.normal(source, 100.0, 15.0, 1200)

    let hist = HistogramSeries(samples, bins: 32, label: "samples")
    hist.norm = HistogramNorm.Density
    hist.fillOpacity = 0.75
    axes.add(hist)

    let range = match (Bounds.cover(samples)) {
        case Some(bounds) => bounds.expanded(0.05)
        case None => Bounds(0.0, 1.0)
    }
    let grid = Data.linspace(range.low, range.high, 200)
    let density = Stats.kernelDensity(samples, range, 200)
    let curve = LineSeries(grid, density, label: "kernel density")
    curve.width = Some(2.2)
    axes.add(curve)

    figure
}
