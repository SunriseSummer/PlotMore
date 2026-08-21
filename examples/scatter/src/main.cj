/*
 * Standalone PlotMore example: scatter.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_scatter

import plot.{Figure, PlotWindow, WindowOptions}
import plot.canvas.{LineStyle, MarkerStyle}
import plot.series.{LineSeries, ScatterSeries, Stats}

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — scatter", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * A scatter with a least-squares trend line.
 *
 * `Stats.linearFit` returns `None` when the fit is undetermined, so the trend line is added only if
 * there is one to draw — the alternative is a NaN line across the panel.
 */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Height against weight")
    figure.subtitle = "120 samples with an ordinary least-squares fit"
    axes.xLabel = "height (cm)"
    axes.yLabel = "weight (kg)"

    let source = Data.random(20260717)
    let heights = Data.normal(source, 172.0, 9.0, 120)
    let weights = Data.map(heights) {h => (h - 100.0) * 0.92 + source.nextGaussianFloat64() * 5.0}

    let points = ScatterSeries(heights, weights, label: "subjects")
    points.marker = MarkerStyle.Circle
    points.size = Some(4.0)
    points.opacity = 0.75
    axes.add(points)

    match (Stats.linearFit(heights, weights)) {
        case Some((slope, intercept)) =>
            let span = Data.linspace(150.0, 195.0, 2)
            let trend = LineSeries(span, Data.map(span) {x => slope * x + intercept}, label: "least-squares fit")
            trend.style = LineStyle.Dashed
            axes.add(trend)
        case None => () // Undetermined fit: better no line than a NaN one.
    }

    figure
}
