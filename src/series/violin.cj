package plot.series

import std.collection.ArrayList
import sdl.{Color, Pen, Point}
import plot.canvas.{Canvas, MarkerStyle}
import plot.core.{Bounds, Colors, PlotException, Projection, Theme, clampUnitF64, isFinite}
import plot.core.{requirePositiveInt64, requireUnitInterval}

const VIOLIN_EDGE_WIDTH: Float32 = 1.3
const LEGEND_RADIUS: Float32 = 4.0
const LEGEND_ALPHA: Float64 = 0.4
const INNER_BOX_WIDTH: Float32 = 5.0
const INNER_BOX_DARKEN: Float64 = 0.35
const INNER_WHISKER_WIDTH: Float32 = 1.2
const MEDIAN_MARKER_SIZE: Float32 = 2.8

/**
 * Violin plots: a kernel density estimate mirrored about each category position.
 *
 * A violin shows the *shape* of a distribution where a box plot shows only its quartiles — which is
 * the difference between seeing a bimodal sample and seeing a wide box. The cost is that the
 * density is an estimate: its smoothness is a choice of bandwidth, not a property of the data. Set
 * `bandwidth` explicitly when the shape carries the argument.
 *
 * ```
 * let violins = ViolinSeries([groupA, groupB, groupC])
 * violins.showBox = true
 * ```
 */
public class ViolinSeries <: Series {
    private let groups: Array<Array<Float64>>
    private let summaries = ArrayList<BoxStats>()
    private let ranges = ArrayList<Bounds>()
    private var bandFractionValue: Float64 = 0.8
    private var resolutionValue: Int64 = 96
    private var bandwidthValue: ?Float64 = None
    private var fillOpacityValue: Float64 = 0.4

    /** Fraction of the category band a full-width violin occupies, `0..1`. */
    public mut prop bandFraction: Float64 {
        get() {
            bandFractionValue
        }
        set(value) {
            bandFractionValue = requireUnitInterval("Violin bandFraction", value)
        }
    }

    /**
     * How many points sample each density curve. Higher is smoother and slower.
     * Throws `PlotException` when assigned a value below two.
     */
    public mut prop resolution: Int64 {
        get() {
            resolutionValue
        }
        /** Throws `PlotException` when `value` is below two. */
        set(value) {
            let positive = requirePositiveInt64("Violin resolution", value)
            if (positive < 2) {
                throw PlotException("Violin resolution must be at least 2; got ${value}.")
            }
            resolutionValue = positive
        }
    }

    /**
     * Kernel bandwidth; `None` uses Silverman's rule of thumb.
     * Throws `PlotException` when a concrete bandwidth is non-finite or non-positive.
     */
    public mut prop bandwidth: ?Float64 {
        get() {
            bandwidthValue
        }
        /** Throws `PlotException` when a concrete bandwidth is non-positive or non-finite. */
        set(value) {
            if (let Some(width) <- value) {
                if (!isFinite(width) || width <= 0.0) {
                    throw PlotException("Violin bandwidth must be finite and positive; got ${width}.")
                }
            }
            bandwidthValue = value
        }
    }

    /** Overlays a miniature box plot showing the quartiles inside each violin. */
    public var showBox: Bool = true

    /** Marks each median with a dot. */
    public var showMedian: Bool = true

    /** Fill opacity, `0..1`. */
    public mut prop fillOpacity: Float64 {
        get() {
            fillOpacityValue
        }
        set(value) {
            fillOpacityValue = requireUnitInterval("Violin fillOpacity", value)
        }
    }

    /** Outlines each violin. */
    public var showEdge: Bool = true

    /** Colours each violin from the palette by its index. */
    public var colorByGroup: Bool = true

    /**
     * Throws `PlotException` when `groups` is empty or any group has fewer than two finite samples,
     * which is too few to estimate a density from.
     */
    public init(groups: Array<Array<Float64>>, label!: String = "") {
        super()
        if (groups.size == 0) {
            throw PlotException("A violin plot needs at least one group.")
        }
        this.groups = groups
        this.label = label
        for (i in 0..groups.size) {
            let sorted = Stats.sortedFinite(groups[i])
            if (sorted.size < 2) {
                throw PlotException("Violin group ${i} needs at least two finite samples; got ${sorted.size}.")
            }
            summaries.add(Stats.box(groups[i]))
            // Extend the sampling range past the data so the density tails close instead of being
            // cut off flat at the extreme samples.
            let span = Bounds(sorted[0], sorted[sorted.size - 1]).nonDegenerate()
            ranges.add(span.expanded(0.12))
        }
    }

    /** The per-group summaries used for the inner box overlay. */
    public func stats(): ArrayList<BoxStats> {
        summaries
    }

    /** How many groups the series holds. */
    public func count(): Int64 {
        groups.size
    }

    public func dataBounds(): ?(Bounds, Bounds) {
        var bounds = ranges[0]
        for (range in ranges) {
            bounds = bounds.union(range)
        }
        Some((Bounds(-0.5, Float64(groups.size) - 0.5), bounds))
    }

    public func draw(canvas: Canvas, projection: Projection, theme: Theme): Unit {
        let halfBand = clampUnitF64(bandFraction) / 2.0
        for (i in 0..groups.size) {
            let color = resolveGroupColor(i, theme, colorByGroup)
            let range = ranges[i]
            let densities = Stats.kernelDensity(groups[i], range, resolution, bandwidth: bandwidth)
            let peak = peakOf(densities)
            if (peak <= 0.0) {
                continue
            }
            let left = ArrayList<Point>()
            let right = ArrayList<Point>()
            for (s in 0..resolution) {
                // `sampleAt`, not the division spelled out: at a resolution of 1 that divides by
                // zero and puts the whole violin at a NaN pixel. It is also exactly how
                // `kernelDensity` places its own stations, so the two stay aligned by construction.
                let value = sampleAt(range, s, resolution)
                let py = projection.pixelY(value)
                // Normalise each violin to its own peak so groups are comparable in shape; the
                // widths then say nothing about relative sample size, which `showBox` compensates.
                let halfWidth = densities[s] / peak * halfBand
                left.add(Point(projection.pixelX(Float64(i) - halfWidth), py))
                right.add(Point(projection.pixelX(Float64(i) + halfWidth), py))
            }
            canvas.fillBand(left, right, Colors.fade(color, fillOpacity))
            if (showEdge) {
                let pen = Pen(width: VIOLIN_EDGE_WIDTH, color: color)
                canvas.polyline(left, pen)
                canvas.polyline(right, pen)
                canvas.line(left[0].x, left[0].y, right[0].x, right[0].y, pen)
                let last = resolution - 1
                canvas.line(left[last].x, left[last].y, right[last].x, right[last].y, pen)
            }
            drawInnerBox(canvas, projection, i, color, theme)
        }
    }

    /** Builds a density-fill swatch, or no entry when this series has no label. */
    public override func legend(theme: Theme): Array<LegendEntry> {
        if (label.isEmpty()) {
            return []
        }
        let color = resolveColor(theme)
        [LegendEntry(label, color) {
            canvas, rect, _ => canvas.fillRoundedRect(rect, LEGEND_RADIUS, Colors.fade(color, LEGEND_ALPHA))
        }]
    }

    private func drawInnerBox(canvas: Canvas, projection: Projection, index: Int64, color: Color, theme: Theme): Unit {
        let summary = summaries[index]
        let centerX = projection.pixelX(Float64(index))
        if (showBox) {
            let pen = Pen(width: INNER_BOX_WIDTH, color: Colors.darken(color, INNER_BOX_DARKEN))
            canvas.line(centerX, projection.pixelY(summary.q1), centerX, projection.pixelY(summary.q3), pen)
            let thin = Pen(width: INNER_WHISKER_WIDTH, color: Colors.darken(color, INNER_BOX_DARKEN))
            canvas.line(centerX, projection.pixelY(summary.lowerWhisker), centerX,
                projection.pixelY(summary.upperWhisker), thin)
        }
        if (showMedian) {
            canvas.marker(MarkerStyle.Circle, Point(centerX, projection.pixelY(summary.median)), MEDIAN_MARKER_SIZE,
                theme.panel)
        }
    }
}

func peakOf(values: Array<Float64>): Float64 {
    var peak = 0.0
    for (value in values) {
        if (value > peak) {
            peak = value
        }
    }
    peak
}
