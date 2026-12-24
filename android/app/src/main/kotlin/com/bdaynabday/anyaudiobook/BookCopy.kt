package com.bdaynabday.anyaudiobook

import android.content.ContentResolver
import android.net.Uri
import android.os.CancellationSignal
import android.provider.OpenableColumns
import android.system.ErrnoException
import android.system.OsConstants
import java.io.File
import java.io.IOException
import java.io.InputStream

/**
 * One chosen document on its way to [folder], on a thread of its own, so that a provider that
 * hangs holds up nothing but itself.
 *
 * [cancel] may come from another thread at any time. It interrupts the opening and the reading,
 * and the copy then throws; the caller removes [folder].
 */
internal class BookCopy(
    private val resolver: ContentResolver,
    private val uri: Uri,
    val folder: File,
    /** A folder that is there, on the disk the copy goes to. */
    private val disk: File,
) {
    private val signal = CancellationSignal()

    @Volatile var cancelled = false
        private set

    @Volatile private var source: InputStream? = null

    fun cancel() {
        cancelled = true
        signal.cancel()
        runCatching { source?.close() }
    }

    /** The path of the copy and the name of the document. */
    fun run(): Map<String, String> {
        // A provider may fail to name its own document: it can be read all the same.
        val name = runCatching { displayName() }.getOrNull()?.takeIf { it.isNotBlank() }
        // Never fills the disk: a stream may have no end.
        val reserve = minOf(RESERVE_BYTES, disk.usableSpace / 10)
        if (!folder.mkdirs()) {
            if (disk.usableSpace < BLOCK) throw NoSpaceException()
            throw IOException("No folder for the copy")
        }
        val file = File(folder, fileName(name))
        val input =
            resolver.openAssetFileDescriptor(uri, "r", signal)?.createInputStream()
                ?: throw IOException("No stream")
        source = input
        input.use {
            file.outputStream().use { target ->
                val block = ByteArray(BLOCK)
                while (true) {
                    // Also covers a cancel that came before there was a stream to close.
                    signal.throwIfCanceled()
                    val read = input.read(block)
                    if (read < 0) break
                    if (disk.usableSpace - read < reserve) throw NoSpaceException()
                    target.write(block, 0, read)
                }
            }
        }
        signal.throwIfCanceled()
        return mapOf("path" to file.path, "name" to (name ?: file.name))
    }

    private fun displayName(): String? =
        resolver
            .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null, signal)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }

    /** [name] without what a path reads as its own, cut to what a file system takes. */
    private fun fileName(name: String?): String {
        val clean =
            name.orEmpty()
                .filterNot { it == '/' || it == '\\' || it.isISOControl() }
                .trim()
        if (clean.isEmpty() || clean == "." || clean == "..") return "book"
        val ending = clean.substring(clean.lastIndexOf('.').takeIf { it > 0 } ?: clean.length)
        val keptEnding = if (ending.length <= 10) ending else ""
        var stem = clean.removeSuffix(keptEnding)
        while ((stem + keptEnding).toByteArray().size > MAX_NAME_BYTES) {
            stem = stem.dropLast(if (stem.last().isLowSurrogate()) 2 else 1)
        }
        return stem + keptEnding
    }

    /** The code the app is told of [error]; no name or URI goes with it. */
    fun codeOf(error: Throwable): String {
        var cause: Throwable? = error
        while (cause != null) {
            val full =
                cause is NoSpaceException ||
                    cause is ErrnoException && cause.errno == OsConstants.ENOSPC
            if (full) return "no_space"
            cause = cause.cause
        }
        return "read_failed"
    }

    private class NoSpaceException : IOException("No space")

    private companion object {
        const val BLOCK = 64 * 1024

        /** Left free on the disk; less where the disk was nearly full to begin with. */
        const val RESERVE_BYTES = 200L * 1024 * 1024

        /** File systems take 255 bytes; some room is left. */
        const val MAX_NAME_BYTES = 200
    }
}
