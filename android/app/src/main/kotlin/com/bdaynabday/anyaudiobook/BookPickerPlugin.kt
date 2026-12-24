package com.bdaynabday.anyaudiobook

import android.app.Activity
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import android.system.ErrnoException
import android.system.OsConstants
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors

/**
 * The app's picker of book files (`lib/book_adding/data/book_file_picker.dart`).
 *
 * The system's document picker gives a stream, not a file: it is copied in blocks, on a thread of
 * its own, to `<cacheDir>/picked/<uuid>/<name>`, where the app removes it after reading. Errors
 * carry a code and no name or URI.
 */
class BookPickerPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener {

    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var activity: ActivityPluginBinding? = null

    /** The answer to the pick that is open: one at a time. */
    private var pending: MethodChannel.Result? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "anyaudiobook/book_picker")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding
        binding.addActivityResultListener(this)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() {
        activity?.removeActivityResultListener(this)
        activity = null
    }

    /** A pick whose activity is gone ends as closed. */
    override fun onDetachedFromActivity() {
        onDetachedFromActivityForConfigChanges()
        pending?.success(null)
        pending = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "pick") return result.notImplemented()
        val current = activity?.activity ?: return result.error("no_activity", null, null)
        if (pending != null) return result.error("busy", null, null)

        val mimeTypes = call.argument<List<String>>("mimeTypes").orEmpty()
        val intent =
            Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("*/*")
        if (mimeTypes.isNotEmpty()) {
            intent.putExtra(Intent.EXTRA_MIME_TYPES, mimeTypes.toTypedArray())
        }
        // What a killed app left behind. On the worker, so it is gone before the next copy.
        val copies = File(context.cacheDir, "picked")
        worker.execute { copies.deleteRecursively() }
        pending = result
        try {
            current.startActivityForResult(intent, REQUEST)
        } catch (error: Exception) {
            pending = null
            result.error("no_picker", null, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        // Nobody waits: the activity that asked was made anew.
        val result = pending ?: return true
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending = null
            result.success(null)
            return true
        }
        val resolver = context.contentResolver
        val folder = File(context.cacheDir, "picked/${UUID.randomUUID()}")
        worker.execute {
            val outcome = runCatching { copy(resolver, uri, folder) }
            if (outcome.isFailure) folder.deleteRecursively()
            main.post {
                // Answered already when the activity went away: nobody will remove the copy.
                if (pending !== result) {
                    folder.deleteRecursively()
                } else {
                    pending = null
                    outcome.fold(
                        onSuccess = { result.success(it) },
                        onFailure = { result.error(codeOf(it), null, null) },
                    )
                }
            }
        }
        return true
    }

    private fun copy(resolver: ContentResolver, uri: Uri, folder: File): Map<String, String> {
        val name = displayName(resolver, uri)
        if (!folder.mkdirs()) throw IOException("No folder for the copy")
        val file = File(folder, fileName(name))
        val input = resolver.openInputStream(uri) ?: throw IOException("No stream")
        input.use { source ->
            file.outputStream().use { target -> source.copyTo(target, BLOCK) }
        }
        return mapOf("path" to file.path, "name" to (name ?: file.name))
    }

    private fun displayName(resolver: ContentResolver, uri: Uri): String? =
        resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        }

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

    private fun codeOf(error: Throwable): String {
        var cause: Throwable? = error
        while (cause != null) {
            if (cause is ErrnoException && cause.errno == OsConstants.ENOSPC) return "no_space"
            cause = cause.cause
        }
        return "read_failed"
    }

    private companion object {
        const val REQUEST = 0x626B
        const val BLOCK = 64 * 1024

        /** File systems take 255 bytes; some room is left. */
        const val MAX_NAME_BYTES = 200
    }
}
