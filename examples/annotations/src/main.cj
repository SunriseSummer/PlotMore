/*
 * Standalone PlotMore example: annotations.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_annotations

import std.math.sin
import plot.{Figure, PlotWindow, WindowOptions}
import plot.axes.{Axes, HorizontalLine, HorizontalSpan, TextNote, VerticalLine, VerticalSpan}
import plot.core.Colors
import plot.series.LineSeries

main(): Int64 {
    let options = WindowOptions(title: "PlotMore — annotations", width: 1080, height: 700)
    let window = PlotWindow(buildFigure(), options: options)
    window.addStandardToolbar()
    window.enableHoverReadout()
    window.addCursorStatus()
    window.show()
    return 0
}

/** Reference lines, shaded spans and anchored notes — everything in `plot.axes` annotations. */
func buildFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Service latency with SLO")
    figure.subtitle = "Annotations live in data coordinates, so they track the data through zoom and pan"
    axes.xLabel = "time (minutes)"
    axes.yLabel = "p99 latency (ms)"

    let minutes = Data.linspace(0.0, 120.0, 241)
    let source = Data.random(5150)
    let latency = Data.map(minutes) {
        t =>
            // A deliberate incident window, so the annotations have something to point at.
            let spike = if (t > 62.0 && t < 78.0) {
                180.0 * sin((t - 62.0) / 16.0 * 3.14159)
            } else {
                0.0
            }
            95.0 + sin(t / 9.0) * 12.0 + source.nextGaussianFloat64() * 6.0 + spike
    }

    let series = LineSeries(minutes, latency, label: "p99")
    series.width = Some(1.8)
    axes.add(series)

    addServiceContext(axes)
    figure
}

/** Adds the SLO, healthy range, incident window, deploy marker and peak note as one narrative layer. */
func addServiceContext(axes: Axes): Unit {
    let slo = HorizontalLine(150.0)
    slo.label = "SLO 150 ms"
    slo.color = Some(Colors.hex("#DC2626"))
    axes.annotate(slo)

    let healthy = HorizontalSpan(0.0, 150.0)
    healthy.color = Some(Colors.hex("#10B981"))
    healthy.opacity = 0.07
    axes.annotate(healthy)

    // The band is left unlabelled on purpose: the deploy line already sits at its leading edge, and
    // a span labels at its centre, so two captions would land on top of each other.
    let incident = VerticalSpan(62.0, 78.0)
    incident.color = Some(Colors.hex("#F59E0B"))
    incident.opacity = 0.16
    axes.annotate(incident)

    let deploy = VerticalLine(62.0)
    deploy.label = "deploy v2.4"
    axes.annotate(deploy)

    let note = TextNote(70.0, 268.0, "p99 peaked at 268 ms")
    note.offsetX = 12.0
    note.offsetY = -6.0
    axes.annotate(note)
}
