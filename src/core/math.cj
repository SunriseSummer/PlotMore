package plot.core

/* Shared numeric primitives keep the module's Float32 drawing and Float64 data paths consistent. */
protected func minF32(a: Float32, b: Float32): Float32 {
    if (a < b) {
        a
    } else {
        b
    }
}

protected func maxF32(a: Float32, b: Float32): Float32 {
    if (a > b) {
        a
    } else {
        b
    }
}

protected func minF64(a: Float64, b: Float64): Float64 {
    if (a < b) {
        a
    } else {
        b
    }
}

protected func maxF64(a: Float64, b: Float64): Float64 {
    if (a > b) {
        a
    } else {
        b
    }
}

protected func absF32(value: Float32): Float32 {
    if (value < 0.0) {
        -value
    } else {
        value
    }
}

protected func absF64(value: Float64): Float64 {
    if (value < 0.0) {
        -value
    } else {
        value
    }
}

protected func clampUnitF64(value: Float64): Float64 {
    if (value.isNaN()) {
        return value
    }
    maxF64(0.0, minF64(value, 1.0))
}

/* Returns a unit-interval value, or throws `PlotException` when it is non-finite or out of range. */
protected func requireUnitInterval(name: String, value: Float64): Float64 {
    if (!isFinite(value) || value < 0.0 || value > 1.0) {
        throw PlotException("${name} must be finite and within 0..1; got ${value}.")
    }
    value
}

/* Returns a positive finite value, or throws `PlotException` otherwise. */
protected func requirePositiveF32(name: String, value: Float32): Float32 {
    if (value.isNaN() || value.isInf() || value <= 0.0) {
        throw PlotException("${name} must be finite and positive; got ${value}.")
    }
    value
}

/* Returns a non-negative finite value, or throws `PlotException` otherwise. */
protected func requireNonNegativeF32(name: String, value: Float32): Float32 {
    if (value.isNaN() || value.isInf() || value < 0.0) {
        throw PlotException("${name} must be finite and non-negative; got ${value}.")
    }
    value
}

/* Returns a positive integer, or throws `PlotException` otherwise. */
protected func requirePositiveInt64(name: String, value: Int64): Int64 {
    if (value < 1) {
        throw PlotException("${name} must be positive; got ${value}.")
    }
    value
}
