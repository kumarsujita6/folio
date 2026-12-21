package com.folio.finance

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Bundle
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
        private const val MAX_BACKUP_BYTES = 10 * 1024 * 1024 // 10 MB safety cap
    }

    private var pendingBackupResult: MethodChannel.Result? = null
    private var pendingBackupContent: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applySecureFlag(isAllowScreenshotsEnabled())
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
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
                    "saveBackupFile" -> {
                        val name = call.argument<String>("suggestedName") ?: "folio_backup.folio"
                        val content = call.argument<String>("content")
                        if (content == null) {
                            result.error("INVALID_ARGS", "Missing backup content", null)
                            return@setMethodCallHandler
                        }
                        if (pendingBackupResult != null) {
                            result.error("BUSY", "Another file operation is already in progress", null)
                            return@setMethodCallHandler
                        }
                        pendingBackupResult = result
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
                            pendingBackupResult = null
                            pendingBackupContent = null
                            result.error("UNAVAILABLE", "Unable to open document saver: ${e.message}", null)
                        }
                    }
                    "openBackupFile" -> {
                        if (pendingBackupResult != null) {
                            result.error("BUSY", "Another file operation is already in progress", null)
                            return@setMethodCallHandler
                        }
                        pendingBackupResult = result
                        pendingBackupContent = null
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                        }
                        try {
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, REQ_OPEN_BACKUP)
                        } catch (e: Exception) {
                            pendingBackupResult = null
                            result.error("UNAVAILABLE", "Unable to open document picker: ${e.message}", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_CREATE_BACKUP && requestCode != REQ_OPEN_BACKUP) return

        val callback = pendingBackupResult ?: return
        val contentToWrite = pendingBackupContent
        pendingBackupResult = null
        pendingBackupContent = null

        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(if (requestCode == REQ_CREATE_BACKUP) false else null)
            return
        }

        if (requestCode == REQ_CREATE_BACKUP) {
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
        } else {
            try {
                contentResolver.openInputStream(uri)?.use { stream ->
                    val buffer = ByteArrayOutputStream()
                    val chunk = ByteArray(8192)
                    var total = 0
                    while (true) {
                        val read = stream.read(chunk)
                        if (read == -1) break
                        total += read
                        if (total > MAX_BACKUP_BYTES) {
                            callback.error("FILE_TOO_LARGE", "Backup file exceeds 10 MB limit", null)
                            return
                        }
                        buffer.write(chunk, 0, read)
                    }
                    callback.success(buffer.toString(Charsets.UTF_8.name()))
                } ?: run {
                    callback.error("IO_ERROR", "Could not open input stream", null)
                }
            } catch (e: Exception) {
                callback.error("IO_ERROR", "Failed to read backup: ${e.message}", null)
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
