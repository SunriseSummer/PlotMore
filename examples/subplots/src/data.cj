/* Deterministic sample-data helpers used only by this example. */
package plot_example_subplots

import std.collection.ArrayList
import std.random.Random

class Data {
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

    /** A seeded random source, so a run is reproducible. */
    static func random(seed: UInt64): Random {
        Random(seed)
    }

    /** `count` normal samples with the given mean and standard deviation. */
    static func normal(source: Random, mean: Float64, deviation: Float64, count: Int64): Array<Float64> {
        let result = ArrayList<Float64>()
        for (_ in 0..count) {
            result.add(mean + source.nextGaussianFloat64() * deviation)
        }
        result.toArray()
    }
}
