/* Deterministic sample-data helpers used only by this example. */
package plot_example_contour

import std.math.exp

class Data {
    /** The analytic form behind `peaks`, for the contour example to sample directly. */
    static func peakAt(x: Float64, y: Float64): Float64 {
        let firstPeak = 3.0 * (1.0 - x) * (1.0 - x) * exp(-(x * x) - (y + 1.0) * (y + 1.0))
        let secondPeak = 10.0 * (x / 5.0 - x * x * x - y * y * y * y * y) * exp(-(x * x) - (y * y))
        let thirdPeak = 1.0 / 3.0 * exp(-(x + 1.0) * (x + 1.0) - (y * y))
        firstPeak - secondPeak - thirdPeak
    }
}
