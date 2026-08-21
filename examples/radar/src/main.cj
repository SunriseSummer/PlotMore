/*
 * Standalone PlotMore example: radar.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_radar

import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.{RadarAxes, RadarTrace}
import plot.canvas.MarkerStyle
import plot.core.Bounds

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — radar", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/**
 * A radar chart comparing profiles across commensurable axes.
 *
 * Every spoke shares one radial scale, so the variables have to be on the same footing — these are
 * all normalised scores. Plot raw units of different magnitudes here and the polygon's shape says
 * more about the units than about the data.
 */
func buildFigure(): Figure {
    let figure = Figure("Model comparison")
    figure.subtitle = "All axes are normalised scores, which is what makes one radial scale honest"

    let radar = RadarAxes(["accuracy", "speed", "memory", "robustness", "simplicity", "cost"])
    radar.valueRange = Some(Bounds(0.0, 1.0))
    radar.rings = 5

    let baseline = RadarTrace([0.62, 0.88, 0.80, 0.55, 0.90, 0.85], label: "baseline")
    baseline.marker = MarkerStyle.Circle
    radar.add(baseline)

    let tuned = RadarTrace([0.91, 0.54, 0.45, 0.82, 0.48, 0.40], label: "tuned")
    tuned.marker = MarkerStyle.Diamond
    radar.add(tuned)

    let hybrid = RadarTrace([0.78, 0.72, 0.62, 0.70, 0.66, 0.60], label: "hybrid")
    hybrid.marker = MarkerStyle.Square
    radar.add(hybrid)

    figure.addPanel(radar)
    figure
}
