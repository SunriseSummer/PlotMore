/*
 * Standalone PlotMore example: bubble.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_bubble

import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.ColorBar
import plot.core.Colormap
import plot.series.ScatterSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — bubble", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * A bubble chart: four dimensions on one panel.
 *
 * Marker size maps to *area* rather than radius, so a value twice as large looks twice as big
 * rather than four times. The colour bar is not decoration — without it the colour axis is unread.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Countries by income, life expectancy and population")
    figure.subtitle = "Marker area is population; colour is region index"
    axes.xLabel = "GDP per capita (thousand USD)"
    axes.yLabel = "life expectancy (years)"

    let source = Data.random(4242)
    let count = 60
    let income = Data.normal(source, 28.0, 14.0, count)
    let lifespan = Data.map(income) { g =>
        58.0 + 22.0 * (1.0 - 1.0 / (1.0 + g / 12.0)) + source.nextGaussianFloat64() * 1.6
    }
    let population = Data.map(income) { _ => 1.0 + source.nextFloat64() * 90.0 }
    let region = Data.map(income) { g => g * 0.8 + source.nextGaussianFloat64() * 6.0 }

    let bubbles = ScatterSeries(income, lifespan, label: "countries")
    bubbles.sizeBy(population, minSize: 3.0, maxSize: 17.0)
    bubbles.colorBy(region, Colormap.viridis())
    bubbles.opacity = 0.85
    axes.add(bubbles)

    match (bubbles.colorValueBounds()) {
        case Some(range) =>
            let bar = ColorBar(range, Colormap.viridis())
            bar.label = "index"
            axes.setColorBar(bar)
        case None => ()
    }

    figure
}
