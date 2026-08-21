/*
 * Standalone PlotMore example: interactive.
 *
 * The project contains only the plotting logic and deterministic sample data needed by this demonstration.
 */
package plot_example_interactive

import std.math.sin
import plot.{Figure, PlotWindow, WindowOptions}
import plot.canvas.LineStyle
import plot.series.LineSeries
import plot.ui.{InteractionMode, Placement, ToolButton, ToolIcon, Toolbar}

main(): Int64 {
    runInteractive()
    return 0
}

/**
 * Assembles the optional interaction components by hand.
 *
 * `PlotWindow.addStandardToolbar()` provides the common set in one call; this example exposes the
 * lower-level composition points and adds an axis-lock action of its own.
 */
func runInteractive(): Unit {
    let figure = buildInteractiveFigure()
    let window = PlotWindow(figure, options: WindowOptions(title: "plot — interactive", width: 1100, height: 720))
    configureExport(window)
    window.addComponent(buildToolbar(window))

    // The inspector snaps to data while the status line reports the raw cursor position.
    window.enableHoverReadout()
    window.addCursorStatus(placement: Placement.BottomRight)
    window.show()
}

/** Configures the image saved by the toolbar's save action. */
func configureExport(window: PlotWindow): Unit {
    window.exportWidth = 1600.0
    window.exportHeight = 1000.0
    window.exportFileName = "signal.png"
}

/** Builds a top-right toolbar from independent navigation and utility groups. */
func buildToolbar(window: PlotWindow): Toolbar {
    let toolbar = Toolbar(Placement.TopRight)
    toolbar.add(window.saveImageButton())
    addNavigationTools(toolbar, window)
    addUtilityTools(toolbar, window)
    toolbar
}

/** Adds mutually exclusive pan and box-zoom modes. */
func addNavigationTools(toolbar: Toolbar, window: PlotWindow): Unit {
    let pan = ToolButton(ToolIcon.Pan, tooltip: "Pan (drag)")
    let box = ToolButton(ToolIcon.BoxZoom, tooltip: "Zoom to region (drag)")
    pan.toggle = true
    pan.active = true
    box.toggle = true

    pan.action = {
        =>
            box.active = false
            pan.active = true
            window.interactions.mode = InteractionMode.PanZoom
            window.interactions.cancelDrag()
    }
    box.action = {
        =>
            pan.active = false
            box.active = true
            window.interactions.mode = InteractionMode.BoxZoom
            window.interactions.cancelDrag()
    }
    toolbar.add(pan)
    toolbar.add(box)
}

/** Adds reset, y-axis lock and theme controls. */
func addUtilityTools(toolbar: Toolbar, window: PlotWindow): Unit {
    toolbar.add(
        ToolButton(
            ToolIcon.Home,
            tooltip: "Reset view",
            action: {
                =>
                    window.resetAllViews()
                    window.showStatus("View reset")
            }
        )
    )

    let lockY = ToolButton(ToolIcon.Crosshair, tooltip: "Lock the y axis (zoom x only)")
    lockY.toggle = true
    lockY.action = {
        =>
            window.interactions.lockY = lockY.active
            window.showStatus(if (lockY.active) {
                "Y axis locked — zoom affects x only"
            } else {
                "Both axes unlocked"
            })
    }
    toolbar.add(lockY)

    let theme = ToolButton(ToolIcon.ThemeIcon, tooltip: "Light / dark")
    theme.toggle = true
    theme.action = {=> window.setDarkTheme(theme.active)}
    toolbar.add(theme)
}

/** Builds the multi-series signal inspected by the custom toolbar. */
func buildInteractiveFigure(): Figure {
    let (figure, axes) = Figure.single(title: "Interactive signal viewer")
    figure.subtitle = "Drag to pan · wheel to zoom · click a legend entry to toggle · save with the toolbar"
    axes.xLabel = "time (s)"
    axes.yLabel = "amplitude"

    let source = Data.random(1234)
    let times = Data.linspace(0.0, 60.0, 1500)

    let carrier = LineSeries(times, Data.map(times) {t => sin(t * 1.1) * 2.0}, label: "carrier")
    carrier.width = Some(1.6)
    axes.add(carrier)

    let modulated = LineSeries(times, Data.map(times) {t => sin(t * 1.1) * sin(t * 0.12) * 2.0}, label: "modulated")
    axes.add(modulated)

    let noisy = LineSeries(times, Data.map(times) {
        t => sin(t * 1.1) * sin(t * 0.12) * 2.0 + source.nextGaussianFloat64() * 0.18
    }, label: "measured")
    noisy.width = Some(0.9)
    noisy.opacity = 0.7
    axes.add(noisy)

    let envelope = LineSeries(times, Data.map(times) {t => sin(t * 0.12) * 2.0}, label: "envelope")
    envelope.style = LineStyle.Dashed
    axes.add(envelope)

    figure
}
