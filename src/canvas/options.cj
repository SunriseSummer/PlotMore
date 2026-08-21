package plot.canvas

import sdl.{FontStyle, Point}

/** Geometry of one annular wedge, with angles measured clockwise from twelve o'clock. */
public struct Wedge {
    public let center: Point
    public let innerRadius: Float32
    public let outerRadius: Float32
    public let startAngle: Float64
    public let endAngle: Float64

    public init(center: Point, innerRadius: Float32, outerRadius: Float32, startAngle: Float64, endAngle: Float64) {
        this.center = center
        this.innerRadius = innerRadius
        this.outerRadius = outerRadius
        this.startAngle = startAngle
        this.endAngle = endAngle
    }
}

/** Sampling and opacity controls for a colormap-filled band. */
public struct BandGradientOptions {
    public let fromT: Float64
    public let toT: Float64
    public let upperAlpha: Float32
    public let lowerAlpha: Float32

    public init(fromT!: Float64 = 0.0, toT!: Float64 = 1.0, upperAlpha!: Float32 = 1.0, lowerAlpha!: Float32 = 1.0) {
        this.fromT = fromT
        this.toT = toT
        this.upperAlpha = upperAlpha
        this.lowerAlpha = lowerAlpha
    }
}

/** Independent radii for the four corners of a rectangle. */
public struct CornerRadii {
    public let topLeft: Float32
    public let topRight: Float32
    public let bottomRight: Float32
    public let bottomLeft: Float32

    public init(topLeft!: Float32 = 0.0, topRight!: Float32 = 0.0, bottomRight!: Float32 = 0.0,
        bottomLeft!: Float32 = 0.0) {
        this.topLeft = topLeft
        this.topRight = topRight
        this.bottomRight = bottomRight
        this.bottomLeft = bottomLeft
    }
}

/** Font metrics and alignment shared by the canvas text primitives. */
public struct TextOptions {
    public let size: Float32
    public let hAlign: HAlign
    public let vAlign: VAlign
    public let style: FontStyle

    public init(size!: Float32 = 13.0, hAlign!: HAlign = HAlign.Left, vAlign!: VAlign = VAlign.Top,
        style!: FontStyle = FontStyle.regular) {
        this.size = size
        this.hAlign = hAlign
        this.vAlign = vAlign
        this.style = style
    }
}
