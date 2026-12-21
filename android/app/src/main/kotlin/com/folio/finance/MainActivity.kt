package com.folio.finance

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val CHANNEL = "com.folio.finance/platform"
        private const val PREFS_NAME = "folio_security_prefs"
        private const val KEY_ALLOW_SCREENSHOTS = "allow_screenshots"
        private const val REQ_CREATE_BACKUP = 4101
        private const val REQ_OPEN_BACKUP = 4102
        private const val REQ_OPEN_PDF = 4103
        private const val MAX_BACKUP_BYTES = 10 * 1024 * 1024 // 10 MB safety cap
        private const val MAX_PDF_BYTES = 15 * 1024 * 1024 // 15 MB safety cap
    }

    private var methodChannel: MethodChannel? = null
    private var pendingFileResult: MethodChannel.Result? = null
    private var pendingBackupContent: String? = null

    // Single-slot in-memory buffer for incoming Share/View PDF intents.
    // Raw bank PDFs are NEVER persisted to unencrypted disk storage.
    private var pendingPdfBytes: ByteArray? = null
    private var pendingPdfName: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applySecureFlag(isAllowScreenshotsEnabled())
        capturePdfIntent(intent, notifyFlutter = false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        capturePdfIntent(intent, notifyFlutter = true)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getAllowScreenshots" -> {
                    result.success(isAllowScreenshotsEnabled())
                }
                "setAllowScreenshots" -> {
                    val allow = call.argument<Boolean>("allow") ?: false
                    setAllowScreenshotsEnabled(allow)
                    runOnUiThread { applySecureFlag(allow) }
                    result.success(allow)
                }
                "consumePendingPdf" -> {
                    val bytes = pendingPdfBytes
                    val name = pendingPdfName ?: "statement.pdf"
                    pendingPdfBytes = null
                    pendingPdfName = null
                    if (bytes == null) {
                        result.success(null)
                    } else {
                        val copy = bytes.copyOf()
                        bytes.fill(0)
                        result.success(
                            mapOf(
                                "bytes" to copy,
                                "fileName" to name
                            )
                        )
                    }
                }
                "openPdfFile" -> {
                    if (pendingFileResult != null) {
                        result.error("BUSY", "Another file operation is already in progress", null)
                        return@setMethodCallHandler
                    }
                    pendingFileResult = result
                    pendingBackupContent = null
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/pdf"
                    }
                    try {
                        @Suppress("DEPRECATION")
                        startActivityForResult(intent, REQ_OPEN_PDF)
                    } catch (e: Exception) {
                        pendingFileResult = null
                        result.error("UNAVAILABLE", "Unable to open PDF picker: ${e.message}", null)
                    }
                }
                "saveBackupFile" -> {
                    val name = call.argument<String>("suggestedName") ?: "folio_backup.folio"
                    val content = call.argument<String>("content")
                    if (content == null) {
                        result.error("INVALID_ARGS", "Missing backup content", null)
                        return@setMethodCallHandler
                    }
                    if (pendingFileResult != null) {
                        result.error("BUSY", "Another file operation is already in progress", null)
                        return@setMethodCallHandler
                    }
                    pendingFileResult = result
                    pendingBackupContent = content
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/octet-stream"
                        putExtra(Intent.EXTRA_TITLE, name)
                    }
                    try {
                        @Suppress("DEPRECATION")
                        startActivityForResult(intent, REQ_CREATE_BACKUP)
                    } catch (e: Exception) {
                        pendingFileResult = null
                        pendingBackupContent = null
                        result.error("UNAVAILABLE", "Unable to open document saver: ${e.message}", null)
                    }
                }
                "openBackupFile" -> {
                    if (pendingFileResult != null) {
                        result.error("BUSY", "Another file operation is already in progress", null)
                        return@setMethodCallHandler
                    }
                    pendingFileResult = result
                    pendingBackupContent = null
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                    }
                    try {
                        @Suppress("DEPRECATION")
                        startActivityForResult(intent, REQ_OPEN_BACKUP)
                    } catch (e: Exception) {
                        pendingFileResult = null
                        result.error("UNAVAILABLE", "Unable to open document picker: ${e.message}", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun capturePdfIntent(intent: Intent?, notifyFlutter: Boolean) {
        if (intent == null) return
        val action = intent.action ?: return
        val uri: Uri? = when (action) {
            Intent.ACTION_SEND -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra(Intent.EXTRA_STREAM)
                }
            }
            Intent.ACTION_VIEW -> intent.data
            else -> null
        }
        if (uri == null) return

        // Zero-permanent-storage rule: read PDF bytes directly into memory
        // while the temporary URI read grant is active.
        val bytes = readUriBytes(uri, MAX_PDF_BYTES) ?: return
        val fileName = resolveDisplayName(uri) ?: "statement.pdf"
        pendingPdfBytes?.fill(0)
        pendingPdfBytes = bytes
        pendingPdfName = fileName

        // Clear the intent action so configuration changes do not re-trigger it.
        intent.action = Intent.ACTION_MAIN
        if (notifyFlutter) {
            runOnUiThread {
                methodChannel?.invokeMethod("onPdfShared", null)
            }
        }
    }

    private fun readUriBytes(uri: Uri, maxBytes: Int): ByteArray? {
        return try {
            contentResolver.openInputStream(uri)?.use { stream ->
                val buffer = ByteArrayOutputStream()
                val chunk = ByteArray(8192)
                var total = 0
                while (true) {
                    val read = stream.read(chunk)
                    if (read == -1) break
                    total += read
                    if (total > maxBytes) {
                        return null
                    }
                    buffer.write(chunk, 0, read)
                }
                buffer.toByteArray()
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun resolveDisplayName(uri: Uri): String? {
        return try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                ?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                        if (idx >= 0) cursor.getString(idx) else null
                    } else {
                        null
                    }
                }
        } catch (_: Exception) {
            uri.lastPathSegment
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_CREATE_BACKUP &&
            requestCode != REQ_OPEN_BACKUP &&
            requestCode != REQ_OPEN_PDF
        ) {
            return
        }

        val callback = pendingFileResult ?: return
        val contentToWrite = pendingBackupContent
        pendingFileResult = null
        pendingBackupContent = null

        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(if (requestCode == REQ_CREATE_BACKUP) false else null)
            return
        }

        when (requestCode) {
            REQ_CREATE_BACKUP -> {
                try {
                    val bytes = (contentToWrite ?: "").toByteArray(Charsets.UTF_8)
                    contentResolver.openOutputStream(uri)?.use { stream ->
                        stream.write(bytes)
                        stream.flush()
                    } ?: run {
                        callback.error("IO_ERROR", "Could not open output stream", null)
                        return
                    }
                    callback.success(true)
                } catch (e: Exception) {
                    callback.error("IO_ERROR", "Failed to save backup: ${e.message}", null)
                }
            }
            REQ_OPEN_BACKUP -> {
                val bytes = readUriBytes(uri, MAX_BACKUP_BYTES)
                if (bytes == null) {
                    callback.error("IO_ERROR", "Failed to read backup or file exceeds 10 MB limit", null)
                } else {
                    callback.success(bytes.toString(Charsets.UTF_8))
                }
            }
            REQ_OPEN_PDF -> {
                val bytes = readUriBytes(uri, MAX_PDF_BYTES)
                if (bytes == null) {
                    callback.error("IO_ERROR", "Failed to read PDF or file exceeds 15 MB limit", null)
                } else {
                    callback.success(
                        mapOf(
                            "bytes" to bytes,
                            "fileName" to (resolveDisplayName(uri) ?: "statement.pdf")
                        )
                    )
                }
            }
        }
    }

    private fun isAllowScreenshotsEnabled(): Boolean {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getBoolean(KEY_ALLOW_SCREENSHOTS, false)
    }

    private fun setAllowScreenshotsEnabled(allow: Boolean) {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putBoolean(KEY_ALLOW_SCREENSHOTS, allow).apply()
    }

    private fun applySecureFlag(allowScreenshots: Boolean) {
        if (allowScreenshots) {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.setFlags(
                WindowManager.LayoutParams.FLAG_SECURE,
                WindowManager.LayoutParams.FLAG_SECURE
            )
        }
    }
}
