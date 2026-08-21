/*
 * Standalone PlotMore example: subplots.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_subplots

import std.math.sin
import plot.{Figure, PlotWindow, WindowOptions}
import plot.core.CategoryScale
import plot.series.{BarSeries, HistogramSeries, LineSeries}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — subplots", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** A 2x2 grid: independent panels laid out by the figure. */
func buildFigure(): Figure {
    let figure = Figure("Sensor overview")
    figure.subtitle = "Four independent panels on one figure grid"
    figure.setGrid(2, 2)

    let source = Data.random(8080)
    let times = Data.linspace(0.0, 48.0, 145)

    let temperature = figure.addAxes()
    temperature.title = "Temperature"
    temperature.xLabel = "hour"
    temperature.yLabel = "°C"
    let tempSeries = LineSeries(times, Data.map(times) {
        t => 18.0 + sin(t / 24.0 * 6.283) * 6.0 + source.nextGaussianFloat64() * 0.4
    }, label: "outdoor")
    tempSeries.fillTo = Some(0.0)
    temperature.add(tempSeries)

    let humidity = figure.addAxes()
    humidity.title = "Humidity"
    humidity.xLabel = "hour"
    humidity.yLabel = "%"
    humidity.add(LineSeries(times, Data.map(times) {
        t => 58.0 - sin(t / 24.0 * 6.283) * 12.0 + source.nextGaussianFloat64() * 1.2
    }, label: "relative"))

    let wind = figure.addAxes()
    wind.title = "Wind by direction"
    wind.setXScale(CategoryScale(["N", "NE", "E", "SE", "S", "SW", "W", "NW"]))
    wind.yLabel = "m/s"
    wind.showGridX = false
    wind.add(BarSeries([3.1, 4.8, 6.2, 5.1, 2.9, 3.6, 7.4, 5.9]))

    let pressure = figure.addAxes()
    pressure.title = "Pressure distribution"
    pressure.xLabel = "hPa"
    pressure.yLabel = "count"
    pressure.add(HistogramSeries(Data.normal(source, 1013.0, 6.0, 500), bins: 24))

    figure
}
