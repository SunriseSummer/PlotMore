/* Deterministic sample-data helpers used only by this example. */
package plot_example_mixed

import std.collection.ArrayList

class Data {
    /** Twelve month abbreviations, for category axes. */
    static func months(): Array<String> {
        ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    }

    /** `count` evenly spaced values from `from` to `to`, both ends included. */
    static func linspace(from: Float64, to: Float64, count: Int64): Array<Float64> {
        if (count < 2) {
            return [from]
        }
        let result = ArrayList<Float64>()
        for (i in 0..count) {
            result.add(from + (to - from) * Float64(i) / Float64(count - 1))
        }
        result.toArray()
    }

    /** `f` applied to every element. */
    static func map(values: Array<Float64>, f: (Float64) -> Float64): Array<Float64> {
        let result = ArrayList<Float64>()
        for (value in values) {
            result.add(f(value))
        }
        result.toArray()
    }
}
