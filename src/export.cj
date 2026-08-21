package plot

import std.env.getProcessId
import std.fs.{Path, exists, removeIfExists}
import std.sync.AtomicUInt64
import sdl.{Rect, Renderer, SdlWindow, Size, WindowSpec}
import plot.canvas.Canvas
import plot.core.PlotException
import plot.image.{Bmp, Png}

private let TEMPORARY_FILE_SEQUENCE = AtomicUInt64(0)

/**
 * Writing a figure to an image file.
 *
 * ## Why this takes the route it does
 *
 * `sdl` can read the render target back only as a BMP file (`Renderer.captureBmp`), and the Cangjie
 * toolchain here ships no zlib, so PNG cannot be delegated to a library. `savePng` therefore
 * captures a BMP to a temporary file, decodes it, and re-encodes it as PNG with the encoder in
 * `plot.image`. Temporary-file removal is attempted on every exit path; a cleanup failure is
 * propagated instead of being silently ignored.
 *
 * `saveBmp` skips the round trip when the extra fidelity of PNG is not wanted.
 *
 * ## Resolution
 *
 * Capturing between `beginScene` and `endScene` reads the renderer's *supersampled* target, which
 * is `Renderer.supersampleFactor()` times the requested size per axis. An export at 1200x800 lands
 * on disk at 2400x1600 by default — genuinely rendered at that resolution, not upscaled, because
 * text is rasterized at the supersampled size too. That is what makes the exports usable in a
 * document rather than only on screen.
 */
public class FigureExport {
    /**
     * Renders `figure` at the logical dimensions in `size` and writes it to `path` as a PNG.
     *
     * Reuses `renderer` — the caller's live window — so the export costs one extra frame and no new
     * GPU context. The frame is never presented, so nothing flickers on screen.
     *
     * Throws `PlotException` for an invalid size, invalid capture data, or plot-side render
     * validation; `SdlException` for renderer or BMP-capture failures; and `FSException` for PNG
     * I/O or temporary-file cleanup failures.
     */
    public static func savePng(figure: Figure, renderer: Renderer, canvas: Canvas, path: String, size: Size): Unit {
        let temporary = nextTemporaryBmpPath(path)
        try {
            captureFigure(figure, renderer, canvas, temporary, size)
            Png.write(Bmp.read(temporary), path)
        } finally {
            // The temporary is an implementation detail and must not survive a failure.
            removeTemporary(temporary)
        }
    }

    /**
     * Renders `figure` and writes it as a BMP — the format `sdl` captures natively, so no decode or
     * re-encode is involved. Larger files; useful when the encoder is not wanted in the path.
     *
     * Throws `PlotException` for an invalid size or plot-side render validation, and
     * `SdlException` for renderer or BMP-capture failures.
     */
    public static func saveBmp(figure: Figure, renderer: Renderer, canvas: Canvas, path: String, size: Size): Unit {
        captureFigure(figure, renderer, canvas, path, size)
    }

    /**
     * Renders `figure` to a PNG without an existing window, by opening a hidden one.
     *
     * For batch or headless-style figure generation. A window is still created because SDL needs a
     * renderer to rasterize text and geometry; it is hidden and closed before this returns.
     *
     * Throws `PlotException` for an invalid size, invalid capture data, or plot-side render
     * validation; `SdlException` for window, renderer, or BMP-capture failures; and `FSException`
     * for PNG I/O or temporary-file cleanup failures.
     */
    public static func renderToPng(figure: Figure, path: String, width!: Int64 = 1200, height!: Int64 = 800): Unit {
        if (width < 1 || height < 1) {
            throw PlotException("Export size must be positive; got ${width}x${height}.")
        }
        let window = SdlWindow(WindowSpec("plot export", Int32(width), Int32(height), resizable: false))
        try {
            window.hide()
            let canvas = Canvas(window.renderer)
            try {
                savePng(figure, window.renderer, canvas, path, Size(Float32(width), Float32(height)))
            } finally {
                canvas.close()
            }
        } finally {
            window.close()
        }
    }

    /*
     * One full render into the offscreen target, captured before the scene resolves.
     *
     * The capture sits between beginScene and endScene deliberately: that is when the render target
     * is the high-resolution one. It also means `present` is never called, so the export frame —
     * which has no toolbar or crosshair on it — never reaches the screen.
     *
     * Throws `PlotException` when either requested dimension is non-positive.
     */
    private static func captureFigure(figure: Figure, renderer: Renderer, canvas: Canvas, path: String, size: Size): Unit {
        if (size.w < 1.0 || size.h < 1.0) {
            throw PlotException("Export size must be positive; got ${size.w}x${size.h}.")
        }
        renderer.beginScene(size.w, size.h, figure.theme.background)
        try {
            figure.render(canvas, Rect(0.0, 0.0, size.w, size.h))
            renderer.captureBmp(path)
        } finally {
            // Every beginScene owes an endScene. A figure that throws mid-draw would otherwise
            // leave the render target bound to the offscreen supersample texture — the next
            // beginScene rebinds it, but a live window would be drawing into limbo until then.
            renderer.endScene()
        }
    }

    private static func removeTemporary(path: String): Unit {
        if (removeIfExists(Path(path))) {
            return
        }
        // Capture may fail before SDL creates the file, in which case there is nothing to remove.
    }
}

/*
 * Allocates a sibling of the target so capture and destination stay on one filesystem. The process
 * id separates concurrent exporters in different processes, while the atomic sequence separates
 * calls in this process. Checking for a stale file also covers process-id reuse after a crash.
 * Throws `PlotException` only if the allocator cannot produce a candidate path.
 */
func nextTemporaryBmpPath(path: String): String {
    while (true) {
        let counter = TEMPORARY_FILE_SEQUENCE.fetchAdd(1)
        let candidate = "${path}.capture.${getProcessId()}.${counter}.tmp.bmp"
        if (!exists(candidate)) {
            return candidate
        }
    }
    throw PlotException("Unable to allocate a temporary BMP path.")
}

/**
 * Appends `.png` when `path` names no extension, so a caller typing "figure" in a save dialog gets
 * a file the OS can open.
 */
public func withPngExtension(path: String): String {
    let lower = path.toAsciiLower()
    if (lower.endsWith(".png")) {
        return path
    }
    if (lower.endsWith(".bmp")) {
        return path
    }
    "${path}.png"
}

/** True when `path` names a BMP, and so should skip the PNG encoder. */
public func isBmpPath(path: String): Bool {
    path.toAsciiLower().endsWith(".bmp")
}

/** The file name component of `path`, for status messages. */
public func fileNameOf(path: String): String {
    try {
        Path(path).fileName
    } catch (_: Exception) {
        path
    }
}
