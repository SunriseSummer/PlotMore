/*
 * Standalone PlotMore example: area-stacked.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_area_stacked

import std.math.sin
import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.LegendPosition
import plot.series.AreaStack

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — area-stacked", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * Stacked areas: composition over time.
 *
 * Each layer's baseline is the total of those below it, so the top edge is the overall total. That
 * relationship is between layers, which is why `AreaStack.build` computes it rather than each area
 * being told its own baseline.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Traffic by source")
    figure.subtitle = "Stacked areas: the top edge is the total"
    axes.xLabel = "week"
    axes.yLabel = "sessions (thousands)"
    axes.legend.position = LegendPosition.OutsideRight

    let weeks = Data.linspace(0.0, 52.0, 53)
    let source = Data.random(1357)
    let organic = Data.map(weeks) {w => 20.0 + w * 0.30 + sin(w / 8.0) * 3.0 + source.nextFloat64() * 1.5}
    let referral = Data.map(weeks) {w => 8.0 + sin(w / 5.0) * 2.0 + source.nextFloat64() * 1.0}
    let paid = Data.map(weeks) {w => 5.0 + w * 0.12 + source.nextFloat64() * 1.0}
    let social = Data.map(weeks) {w => 3.0 + sin(w / 3.0 + 1.0) * 1.5 + source.nextFloat64() * 0.8}

    let layers = AreaStack.build(weeks, [organic, referral, paid, social],
        labels: ["organic", "referral", "paid", "social"])
    for (layer in layers) {
        axes.add(layer)
    }

    figure
}
