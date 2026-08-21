package plot.image

import plot.core.PlotException
import std.fs.File

/** BITMAPFILEHEADER is a fixed 14 bytes; the DIB header starts immediately after it. */
const BMP_FILE_HEADER_SIZE: Int64 = 14

/** Offset of the pixel-data pointer within BITMAPFILEHEADER. */
const BMP_DATA_OFFSET_FIELD: Int64 = 10

/** Size of BITMAPINFOHEADER, the smallest DIB header this decoder accepts. */
const BMP_INFO_HEADER_SIZE: Int64 = 40

/** BI_RGB: uncompressed, channel layout implied by the bit count. */
const BMP_COMPRESSION_RGB: Int64 = 0

/** BI_BITFIELDS: uncompressed, channel layout declared by explicit masks. */
const BMP_COMPRESSION_BITFIELDS: Int64 = 3
const BMP_WIDTH_FIELD: Int64 = 18
const BMP_HEIGHT_FIELD: Int64 = 22
const BMP_DEPTH_FIELD: Int64 = 28
const BMP_COMPRESSION_FIELD: Int64 = 30
const BMP_DEPTH_RGB: Int64 = 24
const BMP_DEPTH_RGBA: Int64 = 32
const BMP_BITS_PER_BYTE: Int64 = 8
const BMP_ROW_ALIGNMENT_BITS: Int64 = 32
const BMP_ROW_ALIGNMENT_ROUNDING: Int64 = 31
const BMP_ROW_ALIGNMENT_BYTES: Int64 = 4
const BMP_SOURCE_BLUE_OFFSET: Int64 = 0
const BMP_SOURCE_GREEN_OFFSET: Int64 = 1
const BMP_SOURCE_RED_OFFSET: Int64 = 2
const BMP_SOURCE_ALPHA_OFFSET: Int64 = 3
const BMP_RGBA_BYTES_PER_PIXEL: Int64 = 4
const RGBA_RED_OFFSET: Int64 = 0
const RGBA_GREEN_OFFSET: Int64 = 1
const RGBA_BLUE_OFFSET: Int64 = 2
const RGBA_ALPHA_OFFSET: Int64 = 3
const BMP_OPAQUE_ALPHA: UInt8 = 255
const BMP_UINT32_SIGN_BIT: Int64 = 2147483648
const BMP_UINT32_MODULUS: Int64 = 4294967296

/**
 * A decoder for the BMP files the `sdl` renderer captures.
 *
 * Only the uncompressed 24bpp and 32bpp shapes are handled — that is what `renderer.captureBmp` ever
 * produces, and it is the whole of what the PNG export path needs to read back.
 */
public class Bmp {
    /**
     * Decodes a BMP file's bytes into RGBA.
     *
     * Handles 24bpp and 32bpp under BI_RGB and BI_BITFIELDS, bottom-up and top-down row order, and
     * DIB headers at least as large as BITMAPINFOHEADER. Throws `PlotException` on anything else.
     */
    public static func decode(bytes: Array<UInt8>): ImageBuffer {
        if (bytes.size < BMP_FILE_HEADER_SIZE + BMP_INFO_HEADER_SIZE) {
            throw PlotException("Not a BMP: ${bytes.size} bytes is too short to hold the headers.")
        }
        if (bytes[0] != b'B' || bytes[1] != b'M') {
            throw PlotException("Not a BMP: the 'BM' signature is missing.")
        }
        let dataOffset = readUInt32Le(bytes, BMP_DATA_OFFSET_FIELD)
        let headerSize = readUInt32Le(bytes, BMP_FILE_HEADER_SIZE)
        // BITMAPV4/V5 only append fields to BITMAPINFOHEADER, so every field read below sits at the
        // same offset whatever the declared size; the size itself is only a floor to validate here,
        // since it is the file header's own data offset that locates the pixels.
        if (headerSize < BMP_INFO_HEADER_SIZE) {
            throw PlotException("Unsupported BMP DIB header of ${headerSize} bytes; need at least 40.")
        }
        let width = readInt32Le(bytes, BMP_WIDTH_FIELD)
        let rawHeight = readInt32Le(bytes, BMP_HEIGHT_FIELD)
        let bitCount = readUInt16Le(bytes, BMP_DEPTH_FIELD)
        let compression = readUInt32Le(bytes, BMP_COMPRESSION_FIELD)
        if (compression != BMP_COMPRESSION_RGB && compression != BMP_COMPRESSION_BITFIELDS) {
            throw PlotException("Unsupported BMP compression ${compression}; only BI_RGB and BI_BITFIELDS are read.")
        }
        if (bitCount != BMP_DEPTH_RGB && bitCount != BMP_DEPTH_RGBA) {
            throw PlotException("Unsupported BMP depth of ${bitCount} bits; only 24 and 32 are read.")
        }
        // A negative height is BMP's flag for top-down row order instead of its usual bottom-up.
        let topDown = rawHeight < 0
        let height = if (topDown) {
            -rawHeight
        } else {
            rawHeight
        }
        // Bound the sides before any area arithmetic: `rowSize * height` on a corrupt header would
        // otherwise overflow Int64 and trap rather than surface as a PlotException.
        if (width <= 0 || height <= 0 || width > MAX_IMAGE_SIDE || height > MAX_IMAGE_SIDE) {
            throw PlotException("Invalid BMP dimensions ${width}x${rawHeight}.")
        }
        let sourceBytesPerPixel = bitCount / BMP_BITS_PER_BYTE
        // Every BMP row is padded out to the next 4-byte boundary.
        let rowSize = ((bitCount * width + BMP_ROW_ALIGNMENT_ROUNDING) / BMP_ROW_ALIGNMENT_BITS) *
            BMP_ROW_ALIGNMENT_BYTES
        if (dataOffset < BMP_FILE_HEADER_SIZE || dataOffset + rowSize * height > bytes.size) {
            throw PlotException(
                "Truncated BMP: ${rowSize * height} pixel bytes claimed from offset ${dataOffset}, " +
                    "but the file is only ${bytes.size} bytes.")
        }
        return buildImage(bytes, BmpDimensions(width, height, topDown),
            BmpStorage(rowSize, sourceBytesPerPixel, dataOffset))
    }

    /** Reads and decodes a BMP file. */
    public static func read(path: String): ImageBuffer {
        decode(File.readFrom(path))
    }

    private static func buildImage(bytes: Array<UInt8>, dimensions: BmpDimensions, storage: BmpStorage): ImageBuffer {
        let pixels = Array<UInt8>(dimensions.width * dimensions.height * BYTES_PER_PIXEL, repeat: 0)
        var sawOpaqueByte = false
        for (y in 0..dimensions.height) {
            // Bottom-up files store the last image row first.
            let sourceRow = if (dimensions.topDown) {
                y
            } else {
                dimensions.height - 1 - y
            }
            var source = storage.dataOffset + sourceRow * storage.rowSize
            var dest = y * dimensions.width * BYTES_PER_PIXEL
            for (_ in 0..dimensions.width) {
                // BMP channel order is B, G, R and then A, the reverse of the RGBA we hand back. Under
                // BI_BITFIELDS the masks could in principle say otherwise, but every 24/32bpp producer
                // in practice — the `sdl` capture included — writes the canonical BGR(A) layout.
                pixels[dest + RGBA_RED_OFFSET] = bytes[source + BMP_SOURCE_RED_OFFSET]
                pixels[dest + RGBA_GREEN_OFFSET] = bytes[source + BMP_SOURCE_GREEN_OFFSET]
                pixels[dest + RGBA_BLUE_OFFSET] = bytes[source + BMP_SOURCE_BLUE_OFFSET]
                let alpha = if (storage.sourceBytesPerPixel == BMP_RGBA_BYTES_PER_PIXEL) {
                    bytes[source + BMP_SOURCE_ALPHA_OFFSET]
                } else {
                    BMP_OPAQUE_ALPHA // 24bpp carries no alpha channel at all.
                }
                if (alpha != 0) {
                    sawOpaqueByte = true
                }
                pixels[dest + RGBA_ALPHA_OFFSET] = alpha
                source += storage.sourceBytesPerPixel
                dest += BYTES_PER_PIXEL
            }
        }
        // SDL writes 32bpp BMPs with an alpha channel it never fills in, so a captured plot arrives
        // with every alpha byte zero. Read literally that is a fully transparent image, and exporting
        // it would produce a PNG showing nothing at all. An entirely zero alpha channel is far more
        // plausibly "this file carries no alpha" than "this image is invisible", so force it opaque.
        if (!sawOpaqueByte) {
            for (pixel in 0..(dimensions.width * dimensions.height)) {
                pixels[pixel * BYTES_PER_PIXEL + RGBA_ALPHA_OFFSET] = BMP_OPAQUE_ALPHA
            }
        }
        return ImageBuffer(dimensions.width, dimensions.height, pixels)
    }
}

struct BmpDimensions {
    let width: Int64
    let height: Int64
    let topDown: Bool

    init(width: Int64, height: Int64, topDown: Bool) {
        this.width = width
        this.height = height
        this.topDown = topDown
    }
}

struct BmpStorage {
    let rowSize: Int64
    let sourceBytesPerPixel: Int64
    let dataOffset: Int64

    init(rowSize: Int64, sourceBytesPerPixel: Int64, dataOffset: Int64) {
        this.rowSize = rowSize
        this.sourceBytesPerPixel = sourceBytesPerPixel
        this.dataOffset = dataOffset
    }
}

/** Little-endian u16 at `offset`, widened to Int64. BMP is little-endian throughout, unlike PNG. */
func readUInt16Le(bytes: Array<UInt8>, offset: Int64): Int64 {
    Int64(bytes[offset]) | (Int64(bytes[offset + 1]) << BMP_BITS_PER_BYTE)
}

/** Little-endian u32 at `offset`, widened to Int64 so the full unsigned range stays positive. */
func readUInt32Le(bytes: Array<UInt8>, offset: Int64): Int64 {
    Int64(bytes[offset]) | (Int64(bytes[offset + 1]) << BMP_BITS_PER_BYTE) | (Int64(bytes[offset + 2]) << (BMP_BITS_PER_BYTE *
        2)) | (Int64(bytes[offset + 3]) << (BMP_BITS_PER_BYTE * 3))
}

/** Little-endian i32 at `offset`; BMP encodes a top-down image by making its height negative. */
func readInt32Le(bytes: Array<UInt8>, offset: Int64): Int64 {
    let value = readUInt32Le(bytes, offset)
    if (value >= BMP_UINT32_SIGN_BIT) {
        value - BMP_UINT32_MODULUS
    } else {
        value
    }
}
