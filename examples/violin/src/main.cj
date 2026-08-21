/*
 * Standalone PlotMore example: violin.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_violin

import std.collection.ArrayList
import plot.{Figure, PlotWindow, WindowOptions}
import plot.core.CategoryScale
import plot.series.ViolinSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — violin", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * Violins, which show the *shape* a box plot hides.
 *
 * The bimodal group is the point: its box would look like a wide, unremarkable spread.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Response time by cohort")
    figure.subtitle = "A violin shows structure a box plot averages away — note the bimodal cohort"
    axes.xLabel = "cohort"
    axes.yLabel = "response (ms)"
    axes.setXScale(CategoryScale(["A", "B", "C (bimodal)"]))
    axes.showGridX = false

    let source = Data.random(99)
    let unimodalA = Data.normal(source, 100.0, 12.0, 200)
    let unimodalB = Data.normal(source, 118.0, 20.0, 200)
    // Two well-separated modes: the case that motivates a violin over a box.
    let bimodal = concat(Data.normal(source, 82.0, 8.0, 100), Data.normal(source, 132.0, 9.0, 100))

    let violins = ViolinSeries([unimodalA, unimodalB, bimodal])
    violins.showBox = true
    axes.add(violins)

    figure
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
