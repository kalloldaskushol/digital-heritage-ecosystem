package com.digitalheritage.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.app.Activity
import android.content.Intent

class MainActivity : FlutterActivity() {
    private var pendingSave: MethodChannel.Result? = null
    private var pendingBytes: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "digitalheritage/certificates")
            .setMethodCallHandler { call, result ->
                if (call.method != "savePdf") { result.notImplemented(); return@setMethodCallHandler }
                val bytes = call.argument<ByteArray>("bytes")
                val name = call.argument<String>("name")
                if (bytes == null || bytes.isEmpty() || bytes.size > 2097152 ||
                    name == null || !Regex("approval-certificate-[a-f0-9-]{36}\\.pdf").matches(name)) {
                    result.error("INVALID_PDF", "Invalid certificate.", null)
                    return@setMethodCallHandler
                }
                if (pendingSave != null) { result.error("BUSY", "A save is already open.", null); return@setMethodCallHandler }
                pendingSave = result; pendingBytes = bytes
                try {
                    // System document picker: no broad storage permission, no
                    // automatic public-file export and no file URI exposure.
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/pdf"
                        putExtra(Intent.EXTRA_TITLE, name)
                    }
                    startActivityForResult(intent, 8041)
                } catch (_: Exception) { finishSave(false, true) }
            }
    }
    @Deprecated("Android activity-result compatibility callback")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 8041 || pendingSave == null) return
        if (resultCode != Activity.RESULT_OK || data?.data == null) { finishSave(false); return }
        try {
            val bytes = pendingBytes ?: throw IllegalStateException()
            contentResolver.openOutputStream(data.data!!)?.use { it.write(bytes) }
                ?: throw IllegalStateException()
            finishSave(true)
        } catch (_: Exception) { finishSave(false, true) }
    }
    private fun finishSave(saved: Boolean, failed: Boolean = false) {
        val result = pendingSave; pendingSave = null; pendingBytes = null
        if (failed) result?.error("SAVE_FAILED", "Certificate could not be saved.", null)
        else result?.success(saved)
    }
    override fun onDestroy() {
        if (pendingSave != null) finishSave(false, true)
        super.onDestroy()
    }
}
