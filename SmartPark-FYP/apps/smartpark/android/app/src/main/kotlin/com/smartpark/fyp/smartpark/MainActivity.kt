package com.smartpark.fyp.smartpark

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

class MainActivity : FlutterActivity() {
    private data class PendingSave(val bytes: ByteArray, val result: MethodChannel.Result)

    private var pendingSave: PendingSave? = null
    private val savePdfRequest = 0x5350

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "smartpark/receipt_export")
            .setMethodCallHandler { call, result ->
                if (call.method != "savePdf") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val bytes = call.argument<ByteArray>("bytes")
                val filename = call.argument<String>("filename")
                if (bytes == null || bytes.isEmpty() || filename.isNullOrBlank()) {
                    result.error("INVALID_PDF", "Missing PDF data or filename.", null)
                } else if (pendingSave != null) {
                    result.error("SAVE_IN_PROGRESS", "A receipt save is already open.", null)
                } else {
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/pdf"
                        putExtra(Intent.EXTRA_TITLE, filename)
                    }
                    pendingSave = PendingSave(bytes, result)
                    try {
                        @Suppress("DEPRECATION")
                        startActivityForResult(intent, savePdfRequest)
                    } catch (_: Exception) {
                        pendingSave = null
                        result.error("SAVE_UNAVAILABLE", "Could not open the file picker.", null)
                    }
                }
            }
    }

    @Deprecated("Receives the system document-picker result")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != savePdfRequest) return
        val save = pendingSave ?: return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pendingSave = null
            save.result.success(false)
            return
        }
        Thread {
            val saved = try {
                val output = contentResolver.openOutputStream(uri)
                    ?: throw IOException("The document provider did not open a stream.")
                output.use { it.write(save.bytes) }
                true
            } catch (_: Exception) {
                false
            }
            runOnUiThread {
                pendingSave = null
                if (saved) {
                    save.result.success(true)
                } else {
                    save.result.error("SAVE_FAILED", "Could not write the PDF.", null)
                }
            }
        }.start()
    }
}
