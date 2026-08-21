package plot.series

import std.collection.ArrayList
import sdl.{Pen, Point}
import plot.canvas.{Canvas, LineStyle, MarkerStyle}
import plot.core.{Bounds, Colors, PlotException, Projection, Theme, isFinite, requirePositiveF32, requireUnitInterval}

/** Where a step series changes level between two samples. */
public enum StepWhere {
    /** The level changes at the left sample: the value holds until the next x. */
    | Post

    /** The level changes at the right sample: the value is reached at its own x. */
    | Pre

    /** The level changes midway between samples. */
    | Mid
}

/**
 * A piecewise-constant line — the honest rendering for quantities that hold a value between
 * samples rather than sliding between them: a counter, a discrete state, a rate held over an
 * interval.
 *
 * ```
 * let series = StepSeries(times, states, label: "mode")
 * series.changeAt = StepWhere.Post
 * ```
 */
public class StepSeries <: Series {
    private let xs: Array<Float64>
    private let ys: Array<Float64>
    private var markerValue: MarkerStyle = MarkerStyle.NoMarker
    private var widthValue: ?Float32 = None
    private var fillOpacityValue: Float64 = 0.18

    /** Where the level changes between samples. */
    public var changeAt: StepWhere = StepWhere.Post

    /** How the line is stroked. */
    public var style: LineStyle = LineStyle.Solid

    /** The glyph at each sample. */
    public mut prop marker: MarkerStyle {
        get() {
            markerValue
        }
        set(value) {
            markerValue = value
        }
    }

    /** Line width; `None` follows `theme.lineWidth`. */
    public mut prop width: ?Float32 {
        get() {
            widthValue
        }
        set(value) {
            widthValue = match (value) {
                case Some(lineWidth) => Some(requirePositiveF32("Step width", lineWidth))
                case None => None
            }
        }
    }

    /** Fills between the steps and this baseline when set. */
    public var fillTo: ?Float64 = None

    /** Fill opacity at the step edge. */
    public mut prop fillOpacity: Float64 {
        get() {
            fillOpacityValue
        }
        set(value) {
            fillOpacityValue = requireUnitInterval("Step fillOpacity", value)
        }
    }

    /**
     * Throws `PlotException` when `xs` and `ys` differ in length.
     */
    public init(xs: Array<Float64>, ys: Array<Float64>, label!: String = "") {
        super()
        requireSameLength(xs, ys, "StepSeries")
        this.xs = xs
        this.ys = ys
        this.label = label
    }

    /** The x coordinates. */
    public func xValues(): Array<Float64> {
        xs
    }

    /** The y coordinates. */
    public func yValues(): Array<Float64> {
        ys
    }

    public func dataBounds(): ?(Bounds, Bounds) {
        pairedBoundsIncludingBaseline(xs, ys, fillTo)
    }

    public func draw(canvas: Canvas, projection: Projection, theme: Theme): Unit {
        let color = resolveColor(theme)
        let runs = plottableRuns(xs, ys, projection)
        for (run in runs) {
            let path = stepPath(run)
            match (fillTo) {
                case Some(baseline) =>
                    let baseY = projection.pixelY(baseline)
                    let lower = ArrayList<Point>()
                    for (point in path) {
                        lower.add(Point(point.x, baseY))
                    }
                    canvas.fillBand(path, lower, Colors.fade(color, fillOpacity))
                case None => ()
            }
            canvas.styledPolyline(path, Pen(width: width ?? theme.lineWidth, color: color), style)
            if (!marker.isHidden()) {
                for (point in run) {
                    canvas.marker(marker, point, theme.markerSize, color)
                }
            }
        }
    }

    /** Builds a step-line and optional fill swatch, or no entry when this series has no label. */
    public override func legend(theme: Theme): Array<LegendEntry> {
        if (label.isEmpty()) {
            return []
        }
        let color = resolveColor(theme)
        let lineWidth = width ?? theme.lineWidth
        [
            LegendEntry(label, color) {
                canvas, rect, _ =>
                    // A miniature step, so the legend says "piecewise constant" rather than "line".
                    let path = ArrayList<Point>(
                        [
                            Point(rect.x, rect.bottom() - 1.0),
                            Point(rect.centerX(), rect.bottom() - 1.0),
                            Point(rect.centerX(), rect.y + 1.0),
                            Point(rect.right(), rect.y + 1.0)
                        ]
                    )
                    canvas.polyline(path, Pen(width: lineWidth, color: color))
            }
        ]
    }

    /** Returns the original step-series sample nearest the pixel. */
    public override func hitTest(px: Float32, py: Float32, projection: Projection, theme: Theme): ?HitResult {
        nearestPoint(xs, ys, Point(px, py), projection, HitStyle(label, resolveColor(theme)))
    }

    // Expands samples into the corner points the chosen step convention implies.
    private func stepPath(run: ArrayList<Point>): ArrayList<Point> {
        if (run.size < 2) {
            return run
        }
        let path = ArrayList<Point>()
        path.add(run[0])
        for (i in 0..run.size - 1) {
            let from = run[i]
            let to = run[i + 1]
            match (changeAt) {
                case Post => path.add(Point(to.x, from.y))
                case Pre => path.add(Point(from.x, to.y))
                case Mid =>
                    let midX = (from.x + to.x) / 2.0
                    path.add(Point(midX, from.y))
                    path.add(Point(midX, to.y))
            }
            path.add(to)
        }
        path
    }
}

/**
 * Vertical stems from a baseline to each point, capped with a marker — the discrete-signal
 * counterpart to a line, where the samples are the data and the space between them is not.
 */
public class StemSeries <: Series {
    private let xs: Array<Float64>
    private let ys: Array<Float64>
    private var baselineValue: Float64 = 0.0
    private var stemWidthValue: Float32 = 1.4
    private var markerSizeValue: ?Float32 = None

    /** The value stems rise from. Throws `PlotException` when assigned a non-finite value. */
    public mut prop baseline: Float64 {
        get() {
            baselineValue
        }
        /** Throws `PlotException` when `value` is non-finite. */
        set(value) {
            if (!isFinite(value)) {
                throw PlotException("Stem baseline must be finite; got ${value}.")
            }
            baselineValue = value
        }
    }

    /** The glyph capping each stem. */
    public var marker: MarkerStyle = MarkerStyle.Circle

    /** Stem width in logical pixels. */
    public mut prop stemWidth: Float32 {
        get() {
            stemWidthValue
        }
        set(value) {
            stemWidthValue = requirePositiveF32("Stem stemWidth", value)
        }
    }

    /** Marker radius; `None` follows `theme.markerSize`. */
    public mut prop markerSize: ?Float32 {
        get() {
            markerSizeValue
        }
        set(value) {
            markerSizeValue = match (value) {
                case Some(size) => Some(requirePositiveF32("Stem markerSize", size))
                case None => None
            }
        }
    }

    /** Draws the baseline itself. */
    public var showBaseline: Bool = true

    /**
     * Throws `PlotException` when `xs` and `ys` differ in length.
     */
    public init(xs: Array<Float64>, ys: Array<Float64>, label!: String = "") {
        super()
        requireSameLength(xs, ys, "StemSeries")
        this.xs = xs
        this.ys = ys
        this.label = label
    }

    public func dataBounds(): ?(Bounds, Bounds) {
        pairedBoundsIncludingBaseline(xs, ys, Some(baseline))
    }

    public func draw(canvas: Canvas, projection: Projection, theme: Theme): Unit {
        let color = resolveColor(theme)
        let baseY = projection.pixelY(baseline)
        if (showBaseline) {
            canvas.line(projection.area.x, baseY, projection.area.right(), baseY, Pen(width: 1.0, color: theme.axis))
        }
        let pen = Pen(width: stemWidth, color: color)
        let size = markerSize ?? theme.markerSize
        for (i in 0..xs.size) {
            if (!projection.accepts(xs[i], ys[i])) {
                continue
            }
            let pixel = projection.pixel(xs[i], ys[i])
            canvas.line(pixel.x, baseY, pixel.x, pixel.y, pen)
            canvas.marker(marker, pixel, size, color)
        }
    }

    /** Builds a stem-and-marker swatch, or no entry when this series has no label. */
    public override func legend(theme: Theme): Array<LegendEntry> {
        if (label.isEmpty()) {
            return []
        }
        let color = resolveColor(theme)
        let glyph = marker
        let size = markerSize ?? theme.markerSize
        let pen = Pen(width: stemWidth, color: color)
        [
            LegendEntry(label, color) {
                canvas, rect, _ =>
                    canvas.line(rect.centerX(), rect.bottom(), rect.centerX(), rect.y + 2.0, pen)
                    canvas.marker(glyph, Point(rect.centerX(), rect.y + 2.0), size, color)
            }
        ]
    }

    /** Returns the finite stem sample nearest the pixel. */
    public override func hitTest(px: Float32, py: Float32, projection: Projection, theme: Theme): ?HitResult {
        nearestPoint(xs, ys, Point(px, py), projection, HitStyle(label, resolveColor(theme)))
    }
}
