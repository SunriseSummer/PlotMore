/*
 * Standalone PlotMore example: band.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_band

import std.collection.ArrayList
import std.math.sin
import plot.{Figure, PlotWindow, WindowOptions}
import plot.series.{AreaSeries, LineSeries}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — band", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * A confidence band around a mean curve.
 *
 * `AreaSeries.between` fills between two boundaries rather than to a baseline — the shape an
 * interval, an envelope, or a tolerance corridor actually has.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Model forecast with uncertainty")
    figure.subtitle = "The band is a 95% interval; it widens as the forecast extends"
    axes.xLabel = "horizon (days)"
    axes.yLabel = "predicted load"

    let days = Data.linspace(0.0, 30.0, 121)
    let mean = Data.map(days) {d => 100.0 + d * 1.8 + sin(d / 2.0) * 6.0}
    // Uncertainty grows with the horizon, which is the whole point of drawing it.
    let width = Data.map(days) {d => 4.0 + d * 0.55}

    let lower = ArrayList<Float64>()
    let upper = ArrayList<Float64>()
    for (i in 0..days.size) {
        lower.add(mean[i] - width[i])
        upper.add(mean[i] + width[i])
    }

    let band = AreaSeries.between(days, lower.toArray(), upper.toArray(), label: "95% interval")
    band.fillOpacity = 0.22
    band.fadeOpacity = 0.22
    axes.add(band)

    let curve = LineSeries(days, mean, label: "mean forecast")
    curve.width = Some(2.2)
    // Pin the curve to the band's colour so they read as one statement rather than two series.
    curve.setColor(figure.theme.palette.at(0))
    axes.add(curve)

    figure
}
