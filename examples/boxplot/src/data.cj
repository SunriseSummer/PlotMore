/* Deterministic sample-data helpers used only by this example. */
package plot_example_boxplot

import std.collection.ArrayList
import std.random.Random

class Data {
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
