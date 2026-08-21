/*
 * Standalone PlotMore example: mixed.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_mixed

import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.LegendPosition
import plot.canvas.{LineStyle, MarkerStyle}
import plot.core.CategoryScale
import plot.series.{AreaSeries, BarSeries, LineSeries}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — mixed", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Several chart types sharing one panel — the composition the Series abstraction is for. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Monthly revenue and trend")
    figure.subtitle = "Bars, a band and a line share one panel and one pair of scales"
    axes.setXScale(CategoryScale(Data.months()))
    axes.yLabel = "revenue (M USD)"
    axes.showGridX = false
    axes.legend.position = LegendPosition.TopLeft

    let actual = [8.2, 9.1, 11.4, 10.2, 12.8, 14.1, 13.2, 15.6, 17.2, 16.1, 18.9, 21.4]
    let bars = BarSeries(actual, label: "actual")
    bars.bandFraction = 0.55
    axes.add(bars)

    let index = Data.linspace(0.0, 11.0, 12)
    let target = Data.map(index) {i => 8.0 + i * 1.15}
    let lower = Data.map(index) {i => 8.0 + i * 1.15 - 1.6}
    let upper = Data.map(index) {i => 8.0 + i * 1.15 + 1.6}

    let band = AreaSeries.between(index, lower, upper, label: "target range")
    band.fillOpacity = 0.18
    band.fadeOpacity = 0.18
    axes.add(band)

    let trend = LineSeries(index, target, label: "target")
    trend.style = LineStyle.Dashed
    trend.marker = MarkerStyle.Circle
    trend.markerSize = Some(3.0)
    axes.add(trend)

    figure
}
