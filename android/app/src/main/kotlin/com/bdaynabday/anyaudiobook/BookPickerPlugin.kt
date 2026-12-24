package com.bdaynabday.anyaudiobook

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.util.UUID
import kotlin.concurrent.thread

/**
 * The app's picker of book files (`lib/book_adding/data/book_file_picker.dart`).
 *
 * The system's document picker gives a stream, not a file: it is copied in blocks ([BookCopy]) to
 * `<cacheDir>/picked/<uuid>/<name>`, where the app removes it after reading. Errors carry a code
 * and no name or URI.
 *
 * Methods: `pick` answers with the path and name, or null when closed or cancelled; before it
 * copies, the plugin calls `copying` back with the pick's id. `cancel` ends the open pick.
 */
class BookPickerPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener {

    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private val main = Handler(Looper.getMainLooper())
    private var activity: ActivityPluginBinding? = null

    /** The answer to the pick that is open: one at a time. */
    private var pending: MethodChannel.Result? = null

    /** The id the app gave that pick. */
    private var pickId: Int? = null

    /** Its copy, once the system's picker has given a document. */
    private var copy: BookCopy? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "anyaudiobook/book_picker")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        stopCopy()
        pending = null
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
        endPick()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pick" -> pick(call, result)
            "cancel" -> {
                endPick()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** Answers the open pick as closed, and stops its copy. */
    private fun endPick() {
        stopCopy()
        pending?.success(null)
        pending = null
    }

    private fun stopCopy() {
        val stopped = copy ?: return
        copy = null
        stopped.cancel()
        // Its thread removes the folder too, when it gets out of what holds it.
        thread { stopped.folder.deleteRecursively() }
    }

    private fun pick(call: MethodCall, result: MethodChannel.Result) {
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
        // What a killed app left behind. Listed now, so that the copy to come is not among it.
        val leftOver = File(context.cacheDir, "picked").listFiles().orEmpty()
        thread { leftOver.forEach { it.deleteRecursively() } }
        pickId = call.argument<Int>("id")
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
        // Nobody waits: the pick was cancelled, or the activity that asked was made anew.
        val result = pending ?: return true
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending = null
            result.success(null)
            return true
        }
        val folder = File(context.cacheDir, "picked/${UUID.randomUUID()}")
        val started = BookCopy(context.contentResolver, uri, folder, context.cacheDir)
        copy = started
        // Before the first byte: a slow provider can take minutes.
        channel.invokeMethod("copying", pickId)
        thread(name = "book-copy") {
            val outcome = runCatching { started.run() }
            if (outcome.isFailure) folder.deleteRecursively()
            main.post {
                // Cancelled meanwhile: nobody will remove the copy.
                if (copy !== started) {
                    folder.deleteRecursively()
                    return@post
                }
                copy = null
                pending = null
                outcome.fold(
                    onSuccess = { result.success(it) },
                    onFailure = { result.error(started.codeOf(it), null, null) },
                )
            }
        }
        return true
    }

    private companion object {
        const val REQUEST = 0x626B
    }
}
