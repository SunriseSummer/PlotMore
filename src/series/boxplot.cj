package plot.series

import std.collection.ArrayList
import sdl.{Pen, Point, Rect}
import plot.canvas.{Canvas, MarkerStyle}
import plot.core.{Bounds, Colors, NumberFormat, PlotException, Projection, Theme}
import plot.core.{absF32, clampUnitF64, isFinite, maxF32, maxF64, minF32, minF64, requireUnitInterval}

const BOX_RADIUS: Float32 = 2.0
const BOX_STROKE_WIDTH: Float32 = 1.4
const MEDIAN_STROKE_WIDTH: Float32 = 2.2
const MEDIAN_DARKEN_AMOUNT: Float64 = 0.25
const MEAN_MARKER_SIZE: Float32 = 4.0
const OUTLIER_MARKER_SIZE: Float32 = 2.6
const OUTLIER_ALPHA: Float64 = 0.85
const LEGEND_FILL_ALPHA: Float64 = 0.45
const LEGEND_STROKE_WIDTH: Float32 = 1.2
const LEGEND_MEDIAN_WIDTH: Float32 = 1.6
const WHISKER_CAP_INSET: Float32 = 0.25

/**
 * Tukey box plots, one box per group, at integer category positions.
 *
 * Each box spans the interquartile range with the median marked; whiskers reach the furthest
 * observation within 1.5 IQR of the quartiles, and anything beyond is drawn as an outlier point.
 * The whiskers land on real observations rather than on the fences, so every whisker end is a
 * datum.
 *
 * ```
 * axes.setXScale(CategoryScale(["control", "treated"]))
 * axes.add(BoxPlotSeries([controlSamples, treatedSamples]))
 * ```
 */
public class BoxPlotSeries <: Series {
    private let groups: Array<Array<Float64>>
    private let summaries: ArrayList<BoxStats> = ArrayList<BoxStats>()
    private var bandFractionValue: Float64 = 0.5
    private var fillOpacityValue: Float64 = 0.45

    /** Fraction of the category band the box occupies, `0..1`. */
    public mut prop bandFraction: Float64 {
        get() {
            bandFractionValue
        }
        set(value) {
            bandFractionValue = requireUnitInterval("Box plot bandFraction", value)
        }
    }

    private var whiskerRangeValue: Float64 = 1.5

    /**
     * Multiplier on the IQR that sets the whisker fences. Tukey's 1.5 by convention.
     *
     * A property rather than a field because the summaries are computed up front — once per group,
     * not once per frame — so changing the fences has to recompute them. Setting it back to the
     * value it already holds still recomputes; that costs one pass and keeps the setter honest.
     * Throws `PlotException` when assigned a non-positive or non-finite multiplier.
     */
    public mut prop whiskerRange: Float64 {
        get() {
            whiskerRangeValue
        }
        /** Throws `PlotException` when `value` is non-positive or non-finite. */
        set(value) {
            if (!isFinite(value) || value <= 0.0) {
                throw PlotException("Box plot whiskerRange must be finite and positive; got ${value}.")
            }
            whiskerRangeValue = value
            summarise()
        }
    }

    /** Draws samples beyond the fences as individual points. */
    public var showOutliers: Bool = true

    /** The glyph for outliers. */
    public var outlierMarker: MarkerStyle = MarkerStyle.Circle

    /** Marks each group's mean with a diamond, alongside the median line. */
    public var showMean: Bool = false

    /** Box fill opacity, `0..1`. */
    public mut prop fillOpacity: Float64 {
        get() {
            fillOpacityValue
        }
        set(value) {
            fillOpacityValue = requireUnitInterval("Box plot fillOpacity", value)
        }
    }

    /** Colours each box from the palette by its index, rather than all from one colour. */
    public var colorByGroup: Bool = true

    /**
     * Throws `PlotException` when `groups` is empty or any group has no finite sample, since a box
     * cannot be summarised from nothing.
     */
    public init(groups: Array<Array<Float64>>, label!: String = "") {
        super()
        if (groups.size == 0) {
            throw PlotException("A box plot needs at least one group.")
        }
        this.groups = groups
        this.label = label
        for (i in 0..groups.size) {
            if (Stats.sortedFinite(groups[i]).size == 0) {
                throw PlotException("Box plot group ${i} has no finite samples.")
            }
        }
        summarise()
    }

    // Rebuilds every group's summary at the current whisker range.
    private func summarise(): Unit {
        summaries.clear()
        for (group in groups) {
            summaries.add(Stats.box(group, whiskerRange: whiskerRangeValue))
        }
    }

    /** The computed summary for each group. */
    public func stats(): ArrayList<BoxStats> {
        summaries
    }

    /** How many groups the series holds. */
    public func count(): Int64 {
        groups.size
    }

    public func dataBounds(): ?(Bounds, Bounds) {
        var low = summaries[0].lowerWhisker
        var high = summaries[0].upperWhisker
        for (summary in summaries) {
            low = minF64(low, summary.lowerWhisker)
            high = maxF64(high, summary.upperWhisker)
            for (outlier in summary.outliers) {
                low = minF64(low, outlier)
                high = maxF64(high, outlier)
            }
        }
        Some((Bounds(-0.5, Float64(groups.size) - 0.5), Bounds(low, high)))
    }

    public func draw(canvas: Canvas, projection: Projection, theme: Theme): Unit {
        let half = clampUnitF64(bandFraction) / 2.0
        for (i in 0..summaries.size) {
            let summary = summaries[i]
            let color = resolveGroupColor(i, theme, colorByGroup)
            let left = projection.pixelX(Float64(i) - half)
            let right = projection.pixelX(Float64(i) + half)
            let centerX = (left + right) / 2.0
            let pen = Pen(width: BOX_STROKE_WIDTH, color: color)

            let q1Y = projection.pixelY(summary.q1)
            let q3Y = projection.pixelY(summary.q3)
            let boxRect = Rect(left, minF32(q1Y, q3Y), right - left, absF32(q3Y - q1Y))

            drawWhisker(canvas,
                WhiskerGeometry(centerX, projection.pixelY(summary.upperWhisker), minF32(q1Y, q3Y), left, right), pen)
            drawWhisker(canvas,
                WhiskerGeometry(centerX, projection.pixelY(summary.lowerWhisker), maxF32(q1Y, q3Y), left, right), pen)

            canvas.fillRoundedRect(boxRect, BOX_RADIUS, Colors.fade(color, fillOpacity))
            canvas.strokeRoundedRect(boxRect, BOX_RADIUS, pen)

            let medianY = projection.pixelY(summary.median)
            canvas.line(left, medianY, right, medianY,
                Pen(width: MEDIAN_STROKE_WIDTH, color: Colors.darken(color, MEDIAN_DARKEN_AMOUNT)))

            if (showMean) {
                canvas.marker(MarkerStyle.Diamond, Point(centerX, projection.pixelY(summary.mean)), MEAN_MARKER_SIZE,
                    theme.panel, edge: Some(pen))
            }
            if (showOutliers) {
                for (outlier in summary.outliers) {
                    canvas.marker(outlierMarker, Point(centerX, projection.pixelY(outlier)), OUTLIER_MARKER_SIZE,
                        Colors.fade(color, OUTLIER_ALPHA))
                }
            }
        }
    }

    /** Builds a box-and-median swatch, or no entry when this series has no label. */
    public override func legend(theme: Theme): Array<LegendEntry> {
        if (label.isEmpty()) {
            return []
        }
        let color = resolveColor(theme)
        [
            LegendEntry(label, color) {
                canvas, rect, _ =>
                    canvas.fillRoundedRect(rect, BOX_RADIUS, Colors.fade(color, LEGEND_FILL_ALPHA))
                    canvas.strokeRoundedRect(rect, BOX_RADIUS, Pen(width: LEGEND_STROKE_WIDTH, color: color))
                    canvas.line(rect.x, rect.centerY(), rect.right(), rect.centerY(),
                        Pen(width: LEGEND_MEDIAN_WIDTH, color: color))
            }
        ]
    }

    /** Returns the box whose category band contains the horizontal pixel position. */
    public override func hitTest(px: Float32, _: Float32, projection: Projection, theme: Theme): ?HitResult {
        // A box spans its whole category band vertically, so only the horizontal position selects it.
        let half = clampUnitF64(bandFraction) / 2.0
        for (i in 0..summaries.size) {
            let left = projection.pixelX(Float64(i) - half)
            let right = projection.pixelX(Float64(i) + half)
            if (px < left || px > right) {
                continue
            }
            let summary = summaries[i]
            let text = "median ${NumberFormat.compact(summary.median)}  IQR ${NumberFormat.compact(summary.iqr())}"
            return Some(
                HitResult(label, Float64(i), summary.median, (left + right) / 2.0, projection.pixelY(summary.median),
                    0.0, resolveGroupColor(i, theme, colorByGroup), text))
        }
        None
    }

    // The stem from the box edge out to the whisker end, plus the cap that terminates it.
    private func drawWhisker(canvas: Canvas, geometry: WhiskerGeometry, pen: Pen): Unit {
        canvas.line(geometry.centerX, geometry.boxEdgeY, geometry.centerX, geometry.endY, pen)
        let capInset = (geometry.right - geometry.left) * WHISKER_CAP_INSET
        canvas.line(geometry.left + capInset, geometry.endY, geometry.right - capInset, geometry.endY, pen)
    }
}

struct WhiskerGeometry {
    let centerX: Float32
    let endY: Float32
    let boxEdgeY: Float32
    let left: Float32
    let right: Float32

    init(centerX: Float32, endY: Float32, boxEdgeY: Float32, left: Float32, right: Float32) {
        this.centerX = centerX
        this.endY = endY
        this.boxEdgeY = boxEdgeY
        this.left = left
        this.right = right
    }
}
