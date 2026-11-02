package com.example.horus

import android.app.Activity
import android.content.Intent
import android.os.Handler
import android.os.Looper
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID
import java.util.concurrent.atomic.AtomicBoolean

/** Only explicit user exports reach this bridge; it never fetches private URLs. */
class ChatMediaExportBridge(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "horus.chat.media.export")
    private val main = Handler(Looper.getMainLooper())
    private data class Export(val operation: String, val bytes: ByteArray, val result: MethodChannel.Result,
                              val cancelled: AtomicBoolean = AtomicBoolean(false))
    private var pending: Export? = null
    private val requestCode = 4871

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "cancel") {
                val operation = call.argument<String>("operation")
                pending?.takeIf { it.operation == operation }?.let {
                    it.cancelled.set(true)
                    it.bytes.fill(0)
                    pending = null
                    it.result.success(false)
                }
                result.success(null)
                return@setMethodCallHandler
            }
            if (call.method != "save" && call.method != "share") {
                result.notImplemented(); return@setMethodCallHandler
            }
            val bytes = call.argument<ByteArray>("bytes")
            val name = call.argument<String>("filename")
            val mime = call.argument<String>("mime")
            val operation = call.argument<String>("operation")
            if (bytes == null || bytes.isEmpty() || bytes.size > 26214400 || name.isNullOrEmpty() ||
                name.length > 200 || name.contains('/') || name.contains('\\') || name.any { it.code < 32 } ||
                mime.isNullOrEmpty() || operation == null || !operation.matches(Regex("[0-9a-f-]{36}"))) {
                result.error("invalid_export", "Invalid export request", null); return@setMethodCallHandler
            }
            if (pending != null) { result.error("export_busy", "Export already active", null); return@setMethodCallHandler }
            if (call.method == "share") {
                val export = Export(operation, bytes, result)
                pending = export
                val root = File(activity.cacheDir, "horus-chat-export")
                root.mkdirs()
                root.listFiles()?.filter { it.isDirectory && it.name.matches(Regex("[0-9a-f-]{36}")) &&
                    it.lastModified() < System.currentTimeMillis() - 86400000 }?.forEach { it.deleteRecursively() }
                val directory = File(root, UUID.randomUUID().toString())
                directory.mkdirs()
                val file = File(directory, name)
                Thread {
                    try {
                        if (!export.cancelled.get()) file.outputStream().use { it.write(bytes) }
                        bytes.fill(0)
                        main.post {
                            if (pending !== export || export.cancelled.get()) return@post
                            pending = null
                            try {
                                val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.chatmedia", file)
                                val intent = Intent(Intent.ACTION_SEND).apply {
                                    type = mime
                                    putExtra(Intent.EXTRA_STREAM, uri)
                                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                }
                                activity.startActivity(Intent.createChooser(intent, null))
                                result.success(true)
                            } catch (_: Exception) { result.error("export_failed", "Share unavailable", null) }
                        }
                    } catch (_: Exception) { bytes.fill(0); main.post {
                        if (pending === export) { pending = null; result.error("export_failed", "Share unavailable", null) }
                    } }
                }.start()
            } else {
                pending = Export(operation, bytes, result)
                try {
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        type = mime
                        addCategory(Intent.CATEGORY_OPENABLE)
                        putExtra(Intent.EXTRA_TITLE, name)
                    }
                    activity.startActivityForResult(intent, requestCode)
                } catch (_: Exception) { pending = null; bytes.fill(0); result.error("export_failed", "Save unavailable", null) }
            }
        }
    }
    fun onActivityResult(code: Int, resultCode: Int, data: Intent?): Boolean {
        if (code != requestCode) return false
        val export = pending ?: return true
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending = null; export.bytes.fill(0); export.result.success(false); return true
        }
        Thread {
            var success = false
            try {
                if (!export.cancelled.get()) activity.contentResolver.openOutputStream(uri)?.use { output ->
                    var offset = 0
                    while (offset < export.bytes.size && !export.cancelled.get()) {
                        val size = minOf(65536, export.bytes.size - offset)
                        output.write(export.bytes, offset, size); offset += size
                    }
                    success = offset == export.bytes.size && !export.cancelled.get()
                }
            } catch (_: Exception) { success = false }
            export.bytes.fill(0)
            main.post { if (pending === export) { pending = null; export.result.success(success) } }
        }.start()
        return true
    }
    fun dispose() {
        pending?.let { it.cancelled.set(true); it.bytes.fill(0); it.result.success(false) }
        pending = null; channel.setMethodCallHandler(null)
    }
}
