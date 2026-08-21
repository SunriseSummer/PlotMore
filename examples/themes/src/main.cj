/*
 * Standalone PlotMore example: themes.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_themes

import std.math.sin
import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.Axes
import plot.core.{Palette, Theme}
import plot.series.LineSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — themes", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Every built-in theme on one figure, so the differences are visible side by side. */
func buildFigure(): Figure {
    // A figure carries one theme, so this shows the light presets together and names the dark one;
    // `dashboard` and the interactive example show dark in full.
    let figure = Figure("Built-in themes")
    figure.subtitle = "Theme.light() shown here; also lightPanel(), publication() and dark()"
    figure.setGrid(1, 3)
    figure.theme = Theme.lightPanel()

    let xs = Data.linspace(0.0, 10.0, 120)

    let first = figure.addAxes()
    first.title = "Palette.modern()"
    addPaletteDemo(first, xs, Palette.modern())

    let second = figure.addAxes()
    second.title = "Palette.colorblindSafe()"
    addPaletteDemo(second, xs, Palette.colorblindSafe())

    let third = figure.addAxes()
    third.title = "Palette.muted()"
    addPaletteDemo(third, xs, Palette.muted())

    figure
}

func addPaletteDemo(axes: Axes, xs: Array<Float64>, palette: Palette): Unit {
    for (i in 0..5) {
        let phase = Float64(i) * 0.6
        let series = LineSeries(xs, Data.map(xs) {x => sin(x + phase) + Float64(i) * 0.9})
        series.setColor(palette.at(i))
        axes.add(series)
    }
    axes.showTickLabels = false
}
