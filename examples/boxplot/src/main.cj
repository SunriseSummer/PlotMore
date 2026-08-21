/*
 * Standalone PlotMore example: boxplot.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_boxplot

import std.collection.ArrayList
import plot.{Figure, PlotWindow, WindowOptions}
import plot.core.CategoryScale
import plot.series.BoxPlotSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — boxplot", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Two distributions overlaid, which is what a low fill opacity is for. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Latency by deployment")
    figure.subtitle = "Whiskers reach the furthest sample within 1.5 IQR; the rest are drawn as outliers"
    axes.xLabel = "deployment"
    axes.yLabel = "latency (ms)"
    axes.setXScale(CategoryScale(["baseline", "cache", "pooling", "both"]))
    axes.showGridX = false

    let source = Data.random(777)
    let groups = [
        withOutliers(Data.normal(source, 120.0, 18.0, 90), [260.0, 240.0]),
        Data.normal(source, 92.0, 14.0, 90),
        withOutliers(Data.normal(source, 78.0, 11.0, 90), [150.0]),
        Data.normal(source, 61.0, 9.0, 90)
    ]

    let boxes = BoxPlotSeries(groups)
    boxes.showMean = true
    axes.add(boxes)

    figure
}

func withOutliers(samples: Array<Float64>, extra: Array<Float64>): Array<Float64> {
    concat(samples, extra)
}

func concat(a: Array<Float64>, b: Array<Float64>): Array<Float64> {
    let result = ArrayList<Float64>()
    for (value in a) {
        result.add(value)
    }
    for (value in b) {
        result.add(value)
    }
    result.toArray()
}
