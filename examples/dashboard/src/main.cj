/*
 * Standalone PlotMore example: dashboard.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_dashboard

import std.collection.ArrayList
import std.math.sin
import std.random.Random
import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.{ColorBar, HorizontalLine, LegendPosition}
import plot.core.{Bounds, CategoryScale, Colormap, Colors, Theme}
import plot.series.{AreaSeries, BarGroup, BarSeries, LineSeries, ScatterSeries}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — dashboard", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Builds the report shell and delegates each panel to a focused assembler. */
func buildFigure(): Figure {
    let figure = Figure("Service report — week 27")
    figure.subtitle = "Generated with plot for Cangjie"
    figure.theme = Theme.dark()
    figure.setGrid(2, 2)

    let source = Data.random(20260714)
    let hours = Data.linspace(0.0, 168.0, 337)
    addTrafficPanel(figure, source, hours)
    addLatencyPanel(figure)
    addErrorBudgetPanel(figure, source, hours)
    addSaturationPanel(figure, source)
    figure
}

/** Adds the weekly request-rate trend. */
func addTrafficPanel(figure: Figure, source: Random, hours: Array<Float64>): Unit {
    let axes = figure.addAxes()
    axes.title = "Requests per second"
    axes.xLabel = "hour of week"
    axes.yLabel = "req/s"
    let rps = Data.map(hours) {
        h => 400.0 + 260.0 * sin(h / 24.0 * 6.283 - 1.6) + 90.0 * sin(h / 168.0 * 6.283) +
            source.nextGaussianFloat64() * 22.0
    }
    let series = LineSeries(hours, rps, label: "observed")
    series.width = Some(1.4)
    series.fillTo = Some(0.0)
    axes.add(series)
}

/** Adds grouped daily latency percentiles. */
func addLatencyPanel(figure: Figure): Unit {
    let axes = figure.addAxes()
    axes.title = "Latency percentiles"
    axes.setXScale(CategoryScale(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]))
    axes.yLabel = "ms"
    axes.showGridX = false
    let percentiles = BarGroup.grouped(
        [
            BarSeries([42.0, 44.0, 41.0, 46.0, 52.0, 38.0, 36.0], label: "p50"),
            BarSeries([88.0, 92.0, 86.0, 99.0, 121.0, 74.0, 69.0], label: "p95"),
            BarSeries([142.0, 151.0, 138.0, 168.0, 214.0, 118.0, 109.0], label: "p99")
        ]
    )
    for (series in percentiles) {
        axes.add(series)
    }
}

/** Adds cumulative error-budget consumption and its hard limit. */
func addErrorBudgetPanel(figure: Figure, source: Random, hours: Array<Float64>): Unit {
    let axes = figure.addAxes()
    axes.title = "Error budget burn"
    axes.xLabel = "hour of week"
    axes.yLabel = "% consumed"

    // Cangjie lambdas cannot capture a mutable accumulator, so the running total is explicit.
    let budget = ArrayList<Float64>()
    var burned = 0.0
    for (_ in 0..hours.size) {
        burned += source.nextFloat64() * 0.22
        budget.add(burned)
    }
    let burn = AreaSeries(hours, budget.toArray(), label: "consumed")
    burn.setColor(Colors.hex("#F59E0B"))
    axes.add(burn)

    // Annotations do not stretch the data range, so the limit must be visible in an explicit domain.
    axes.setYLimits(Bounds(0.0, 110.0))
    axes.legend.position = LegendPosition.TopLeft
    let limit = HorizontalLine(100.0)
    limit.label = "budget"
    limit.color = Some(Colors.hex("#EF4444"))
    axes.annotate(limit)
}

/** Adds the instance load cloud and its continuous colour legend. */
func addSaturationPanel(figure: Figure, source: Random): Unit {
    let axes = figure.addAxes()
    axes.title = "CPU by instance"
    axes.xLabel = "utilisation"
    axes.yLabel = "memory (GB)"
    axes.legend.position = LegendPosition.TopLeft

    let cpu = Data.map(Data.linspace(0.0, 1.0, 90)) {_ => source.nextFloat64() * 0.9 + 0.05}
    let memory = Data.map(cpu) {c => c * 12.0 + source.nextGaussianFloat64() * 1.5 + 2.0}
    let load = Data.map(cpu) {c => c * 100.0}
    let instances = ScatterSeries(cpu, memory, label: "instances")
    instances.colorBy(load, Colormap.plasma())
    instances.sizeBy(load, minSize: 3.0, maxSize: 10.0)
    axes.add(instances)

    match (instances.colorValueBounds()) {
        case Some(range) =>
            let bar = ColorBar(range, Colormap.plasma())
            bar.label = "load %"
            axes.setColorBar(bar)
        case None => ()
    }
}
