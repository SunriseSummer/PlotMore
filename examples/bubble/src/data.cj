/* Deterministic sample-data helpers used only by this example. */
package plot_example_bubble

import std.collection.ArrayList
import std.random.Random

class Data {
    static func map(values: Array<Float64>, f: (Float64) -> Float64): Array<Float64> {
        let result = ArrayList<Float64>()
        for (value in values) {
            result.add(f(value))
        }
        result.toArray()
    }

    static func random(seed: UInt64): Random {
        Random(seed)
    }

    static func normal(source: Random, mean: Float64, deviation: Float64, count: Int64): Array<Float64> {
        let result = ArrayList<Float64>()
        for (_ in 0..count) {
            result.add(mean + source.nextGaussianFloat64() * deviation)
        }
        result.toArray()
    }
}
