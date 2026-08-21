/* Deterministic sample-data helpers used only by this example. */
package plot_example_line

import std.collection.ArrayList
import std.math.{exp, sin}

class Data {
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

    static func map(values: Array<Float64>, f: (Float64) -> Float64): Array<Float64> {
        let result = ArrayList<Float64>()
        for (value in values) {
            result.add(f(value))
        }
        result.toArray()
    }

    static func damped(times: Array<Float64>, frequency: Float64, decay: Float64): Array<Float64> {
        map(times) {t => exp(-decay * t) * sin(frequency * t)}
    }
}
