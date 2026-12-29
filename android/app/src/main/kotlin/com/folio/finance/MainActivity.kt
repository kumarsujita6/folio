package com.folio.finance

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.tech.IsoDep
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val CHANNEL = "com.folio.finance/platform"
        private const val UPDATER_CHANNEL = "com.folio.finance/app_updater"
        private const val PREFS_NAME = "folio_security_prefs"
        private const val KEY_ALLOW_SCREENSHOTS = "allow_screenshots"
        private const val REQ_CREATE_BACKUP = 4101
        private const val REQ_OPEN_BACKUP = 4102
        private const val REQ_OPEN_PDF = 4103
        private const val REQ_READ_SMS = 4104
        private const val MAX_BACKUP_BYTES = 10 * 1024 * 1024 // 10 MB safety cap
        private const val MAX_PDF_BYTES = 15 * 1024 * 1024 // 15 MB safety cap
        private const val MAX_SMS_BATCH = 250
    }

    private var methodChannel: MethodChannel? = null
    private var pendingFileResult: MethodChannel.Result? = null
    private var pendingBackupContent: String? = null
    private var pendingSmsPermResult: MethodChannel.Result? = null

    // Single-slot in-memory buffer for incoming Share/View PDF intents.
    // Raw bank PDFs are NEVER persisted to unencrypted disk storage.
    private var pendingPdfBytes: ByteArray? = null
    private var pendingPdfName: String? = null

    private var nfcAdapter: NfcAdapter? = null
    private var nfcScanning = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applySecureFlag(isAllowScreenshotsEnabled())
        nfcAdapter = NfcAdapter.getDefaultAdapter(this)
        capturePdfIntent(intent, notifyFlutter = false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        capturePdfIntent(intent, notifyFlutter = true)
    }

    override fun onPause() {
        super.onPause()
        if (nfcScanning) {
            stopNfcReader()
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel = channel

        val updaterChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            UPDATER_CHANNEL
        )
        updaterChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getAppVersion" -> {
                    try {
                        val pkgInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            packageManager.getPackageInfo(
                                packageName,
                                PackageManager.PackageInfoFlags.of(0)
                            )
                        } else {
                            @Suppress("DEPRECATION")
                            packageManager.getPackageInfo(packageName, 0)
                        }
                        val versionCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                            pkgInfo.longVersionCode
                        } else {
                            @Suppress("DEPRECATION")
                            pkgInfo.versionCode.toLong()
                        }
                        result.success(
                            mapOf(
                                "versionName" to (pkgInfo.versionName ?: "0.0.0"),
                                "versionCode" to versionCode
                            )
                        )
                    } catch (e: Exception) {
                        result.error("VERSION_ERROR", e.message, null)
                    }
                }
                "getSupportedAbis" -> {
                    result.success(Build.SUPPORTED_ABIS.toList())
                }
                "getUpdatesCacheDir" -> {
                    val dir = File(cacheDir, "updates")
                    if (!dir.exists()) {
                        dir.mkdirs()
                    }
                    result.success(dir.canonicalPath)
                }
                "canRequestPackageInstalls" -> {
                    val canInstall = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        packageManager.canRequestPackageInstalls()
                    } else {
                        true
                    }
                    result.success(canInstall)
                }
                "openUnknownSourcesSettings" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:$packageName")
                            ).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                        }
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
                "verifyApk" -> result.success(verifyPackage(call.argument<String>("filePath"), call.argument<String>("version")))
                "installApk" -> {
                    val filePath = call.argument<String>("filePath")
                    if (filePath.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    result.success(verifyPackage(filePath, null) && launchApkInstaller(filePath))
                }
                else -> result.notImplemented()
            }
        }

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
                        result.success(mapOf("bytes" to copy, "fileName" to name))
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
                        type = if (name.endsWith(".csv")) "text/csv" else "application/octet-stream"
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

                // --- Offline NFC EMV Tap-to-Add (IsoDep) ---
                "getNfcStatus" -> {
                    val adapter = nfcAdapter ?: NfcAdapter.getDefaultAdapter(this)
                    nfcAdapter = adapter
                    val status = when {
                        adapter == null -> "unavailable"
                        !adapter.isEnabled -> "disabled"
                        else -> "ready"
                    }
                    result.success(status)
                }
                "openNfcSettings" -> {
                    try {
                        startActivity(Intent(Settings.ACTION_NFC_SETTINGS))
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
                "startNfcScan" -> {
                    val started = startNfcReader()
                    result.success(started)
                }
                "stopNfcScan" -> {
                    stopNfcReader()
                    result.success(true)
                }

                // --- Offline UPI Quick-Pay (scoped via <queries>) ---
                "getInstalledUpiApps" -> {
                    result.success(queryInstalledUpiApps())
                }
                "launchUpiIntent" -> {
                    val uriStr = call.argument<String>("uri")
                    val pkg = call.argument<String>("packageName")
                    if (uriStr.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    result.success(launchUpiUri(uriStr, pkg))
                }
                "launchUpiAppOnly" -> {
                    val pkg = call.argument<String>("packageName")
                    result.success(launchUpiApp(pkg))
                }

                // --- Optional On-Device SMS Sync ---
                "hasSmsPermission" -> {
                    val granted = ContextCompat.checkSelfPermission(
                        this,
                        Manifest.permission.READ_SMS
                    ) == PackageManager.PERMISSION_GRANTED
                    result.success(granted)
                }
                "isLive" -> result.success(Inbox.enabled(this))
                "live" -> {
                    Inbox.toggle(this,call.arguments == true)
                    result.success(Inbox.enabled(this))
                }
                "notifications" -> {
                    startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
                    result.success(null)
                }
                "requestSmsPermission", "requestLive" -> {
                    val live = call.method == "requestLive"
                    val granted = ContextCompat.checkSelfPermission(
                        this,
                        Manifest.permission.READ_SMS
                    ) == PackageManager.PERMISSION_GRANTED
                    if (granted && (!live || checkSelfPermission(Manifest.permission.RECEIVE_SMS)==PackageManager.PERMISSION_GRANTED)) {
                        result.success(true)
                    } else if (pendingSmsPermResult != null) {
                        result.error("BUSY", "Permission dialog already open", null)
                    } else {
                        pendingSmsPermResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            if (live) arrayOf(Manifest.permission.READ_SMS,Manifest.permission.RECEIVE_SMS) else arrayOf(Manifest.permission.READ_SMS),
                            REQ_READ_SMS
                        )
                    }
                }
                "readInboxSmsSince" -> {
                    val lastDate = call.argument<Number>("lastDateMs")?.toLong() ?: 0L
                    val lastId = call.argument<Number>("lastId")?.toLong() ?: 0L
                    Inbox.page(this,lastDate,lastId,result)
                }
                "readRecentInboxSms" -> {
                    val limit = (call.argument<Number>("limit")?.toInt() ?: 40).coerceIn(1, 100)
                    result.success(readRecentInboxSms(limit))
                }

                else -> result.notImplemented()
            }
        }
    }

    // --- NFC EMV IsoDep Reader (strictly last-4 + network + optional BIN) ---

    private fun startNfcReader(): Boolean {
        val adapter = nfcAdapter ?: NfcAdapter.getDefaultAdapter(this) ?: return false
        nfcAdapter = adapter
        if (!adapter.isEnabled) return false

        val flags = NfcAdapter.FLAG_READER_NFC_A or
            NfcAdapter.FLAG_READER_NFC_B or
            NfcAdapter.FLAG_READER_SKIP_NDEF_CHECK

        return try {
            adapter.enableReaderMode(this, { tag -> handleNfcTag(tag) }, flags, null)
            nfcScanning = true
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun stopNfcReader() {
        try {
            nfcAdapter?.disableReaderMode(this)
        } catch (_: Exception) {
        } finally {
            nfcScanning = false
        }
    }

    private fun handleNfcTag(tag: Tag) {
        val isoDep = IsoDep.get(tag) ?: run {
            postNfcError("Card does not support contactless EMV (IsoDep).")
            return
        }
        val apduBuffers = mutableListOf<ByteArray>()
        try {
            isoDep.timeout = 2500
            isoDep.connect()

            // 1. SELECT PPSE (2PAY.SYS.DDF01)
            val selectPpse = byteArrayOf(
                0x00, 0xA4.toByte(), 0x04, 0x00, 0x0E,
                0x32, 0x50, 0x41, 0x59, 0x2E, 0x53, 0x59, 0x53,
                0x2E, 0x44, 0x44, 0x46, 0x30, 0x31, 0x00
            )
            val ppseResp = isoDep.transceive(selectPpse)
            apduBuffers.add(ppseResp)
            val aids = extractAidHexList(ppseResp)
            if (aids.isEmpty()) {
                postNfcError("No contactless payment app found on this card.")
                return
            }

            var detectedLast4: String? = null
            var detectedNetwork = "Other"
            var detectedBin: String? = null

            for (aidHex in aids) {
                val aidBytes = hexToBytes(aidHex)
                val network = detectNetworkFromAid(aidHex)
                val selectAid = ByteArray(5 + aidBytes.size + 1)
                selectAid[0] = 0x00
                selectAid[1] = 0xA4.toByte()
                selectAid[2] = 0x04
                selectAid[3] = 0x00
                selectAid[4] = aidBytes.size.toByte()
                System.arraycopy(aidBytes, 0, selectAid, 5, aidBytes.size)
                selectAid[selectAid.size - 1] = 0x00

                val fciResp = isoDep.transceive(selectAid)
                apduBuffers.add(fciResp)
                if (!isStatusOk(fciResp)) continue

                // 2. Build GET PROCESSING OPTIONS (PDOL filled with zeros/minimal valid defaults)
                val pdolData = buildPdolData(fciResp)
                val gpoCmd = buildGpoCommand(pdolData)
                val gpoResp = isoDep.transceive(gpoCmd)
                apduBuffers.add(gpoResp)

                // Check Track 2 / PAN directly inside GPO response first
                var panInfo = extractLast4AndBin(gpoResp)
                if (panInfo == null && isStatusOk(gpoResp)) {
                    // 3. Parse AFL and READ RECORD entries
                    val aflBytes = findTlvValue(gpoResp, 0x94)
                    if (aflBytes != null) {
                        var offset = 0
                        while (offset + 3 < aflBytes.size && panInfo == null) {
                            val sfi = (aflBytes[offset].toInt() and 0xFF) shr 3
                            val firstRec = aflBytes[offset + 1].toInt() and 0xFF
                            val lastRec = aflBytes[offset + 2].toInt() and 0xFF
                            offset += 4
                            val p2 = ((sfi shl 3) or 0x04).toByte()
                            for (rec in firstRec..lastRec) {
                                val readCmd = byteArrayOf(
                                    0x00, 0xB2.toByte(), rec.toByte(), p2, 0x00
                                )
                                val recResp = isoDep.transceive(readCmd)
                                apduBuffers.add(recResp)
                                panInfo = extractLast4AndBin(recResp)
                                if (panInfo != null) break
                            }
                        }
                    }
                }

                // Fallback: try SFI 1-2 records 1-4 if AFL was omitted
                if (panInfo == null) {
                    for (sfi in 1..2) {
                        val p2 = ((sfi shl 3) or 0x04).toByte()
                        for (rec in 1..4) {
                            val readCmd = byteArrayOf(
                                0x00, 0xB2.toByte(), rec.toByte(), p2, 0x00
                            )
                            val recResp = isoDep.transceive(readCmd)
                            apduBuffers.add(recResp)
                            panInfo = extractLast4AndBin(recResp)
                            if (panInfo != null) break
                        }
                        if (panInfo != null) break
                    }
                }

                if (panInfo != null) {
                    detectedLast4 = panInfo.first
                    detectedBin = panInfo.second
                    detectedNetwork = network
                    break
                }
            }

            if (detectedLast4 != null) {
                val payload = hashMapOf<String, Any?>(
                    "last4" to detectedLast4,
                    "network" to detectedNetwork,
                    "bin" to detectedBin
                )
                runOnUiThread {
                    methodChannel?.invokeMethod("onNfcCardRead", payload)
                }
            } else {
                postNfcError("Could not read contactless card details. Some issuers restrict tap-to-read.")
            }
        } catch (_: Exception) {
            postNfcError("Keep the card still against the back of your phone and try again.")
        } finally {
            // Strict privacy guardrail: zero out every raw APDU response buffer
            // containing Track 2 / PAN / expiry bytes immediately in RAM.
            for (buf in apduBuffers) {
                buf.fill(0)
            }
            apduBuffers.clear()
            try {
                isoDep.close()
            } catch (_: Exception) {
            }
        }
    }

    private fun postNfcError(message: String) {
        runOnUiThread {
            methodChannel?.invokeMethod("onNfcError", message)
        }
    }

    private fun isStatusOk(resp: ByteArray): Boolean {
        if (resp.size < 2) return false
        return (resp[resp.size - 2].toInt() and 0xFF) == 0x90 &&
            (resp[resp.size - 1].toInt() and 0xFF) == 0x00
    }

    private fun bytesToHex(bytes: ByteArray, start: Int = 0, end: Int = bytes.size): String {
        val sb = StringBuilder((end - start) * 2)
        for (i in start until end) {
            val v = bytes[i].toInt() and 0xFF
            sb.append("0123456789ABCDEF"[v ushr 4])
            sb.append("0123456789ABCDEF"[v and 0x0F])
        }
        return sb.toString()
    }

    private fun hexToBytes(hex: String): ByteArray {
        val len = hex.length / 2
        val out = ByteArray(len)
        for (i in 0 until len) {
            out[i] = hex.substring(i * 2, i * 2 + 2).toInt(16).toByte()
        }
        return out
    }

    private fun detectNetworkFromAid(aidHex: String): String {
        val upper = aidHex.uppercase()
        return when {
            upper.startsWith("A000000003") -> "Visa"
            upper.startsWith("A000000004") -> "Mastercard"
            upper.startsWith("A000000524") -> "RuPay"
            upper.startsWith("A000000152") -> "Diners Club"
            upper.startsWith("A000000025") -> "Amex"
            else -> "Other"
        }
    }

    private fun extractAidHexList(data: ByteArray): List<String> {
        val out = mutableListOf<String>()
        scanTlv(data, 0, (data.size - 2).coerceAtLeast(0)) { tag, value ->
            if (tag == 0x4F) {
                out.add(bytesToHex(value))
            }
        }
        return out
    }

    private fun findTlvValue(data: ByteArray, targetTag: Int): ByteArray? {
        var found: ByteArray? = null
        scanTlv(data, 0, (data.size - 2).coerceAtLeast(0)) { tag, value ->
            if (found == null && tag == targetTag) {
                found = value.copyOf()
            }
        }
        return found
    }

    private fun buildPdolData(fciResp: ByteArray): ByteArray {
        val pdol = findTlvValue(fciResp, 0x9F38) ?: return ByteArray(0)
        val out = ByteArrayOutputStream()
        var i = 0
        while (i < pdol.size) {
            var tag = pdol[i++].toInt() and 0xFF
            if ((tag and 0x1F) == 0x1F && i < pdol.size) {
                tag = (tag shl 8) or (pdol[i++].toInt() and 0xFF)
            }
            if (i >= pdol.size) break
            val len = pdol[i++].toInt() and 0xFF
            when {
                tag == 0x9F66 && len == 4 -> out.write(byteArrayOf(0x36, 0x00, 0x40, 0x00))
                tag == 0x9F1A && len == 2 -> out.write(byteArrayOf(0x03, 0x56)) // India INR country code
                tag == 0x5F2A && len == 2 -> out.write(byteArrayOf(0x03, 0x56)) // INR currency code
                tag == 0x9F37 && len == 4 -> out.write(byteArrayOf(0x12, 0x34, 0x56, 0x78))
                else -> out.write(ByteArray(len))
            }
        }
        return out.toByteArray()
    }

    private fun buildGpoCommand(pdolData: ByteArray): ByteArray {
        val body = ByteArrayOutputStream()
        body.write(0x83)
        body.write(pdolData.size)
        body.write(pdolData)
        val payload = body.toByteArray()

        val cmd = ByteArrayOutputStream()
        cmd.write(0x80)
        cmd.write(0xA8)
        cmd.write(0x00)
        cmd.write(0x00)
        cmd.write(payload.size)
        cmd.write(payload)
        cmd.write(0x00)
        return cmd.toByteArray()
    }

    private fun extractLast4AndBin(resp: ByteArray): Pair<String, String?>? {
        var result: Pair<String, String?>? = null
        scanTlv(resp, 0, (resp.size - 2).coerceAtLeast(0)) { tag, value ->
            if (result != null) return@scanTlv
            if (tag == 0x5A) {
                val digits = bytesToHex(value).trimEnd('F', 'f')
                if (digits.length >= 12 && digits.all { it.isDigit() }) {
                    result = Pair(digits.takeLast(4), digits.take(6))
                }
                value.fill(0)
            } else if (tag == 0x57) {
                val hex = bytesToHex(value)
                val sep = hex.indexOfFirst { it == 'D' || it == 'd' || it == '=' }
                val digits = if (sep > 0) hex.substring(0, sep) else hex
                if (digits.length >= 12 && digits.all { it.isDigit() }) {
                    result = Pair(digits.takeLast(4), digits.take(6))
                }
                value.fill(0)
            }
        }
        return result
    }

    private fun scanTlv(
        data: ByteArray,
        start: Int,
        end: Int,
        visitor: (tag: Int, value: ByteArray) -> Unit
    ) {
        var i = start
        while (i < end) {
            val b = data[i].toInt() and 0xFF
            if (b == 0x00 || b == 0xFF) {
                i++
                continue
            }
            var tag = b
            val isConstructed = (b and 0x20) != 0
            i++
            if ((b and 0x1F) == 0x1F && i < end) {
                tag = (tag shl 8) or (data[i].toInt() and 0xFF)
                i++
                if ((tag and 0x80) != 0 && i < end) {
                    tag = (tag shl 8) or (data[i].toInt() and 0xFF)
                    i++
                }
            }
            if (i >= end) break
            var len = data[i++].toInt() and 0xFF
            if ((len and 0x80) != 0) {
                val numLenBytes = len and 0x7F
                if (numLenBytes == 0 || numLenBytes > 3 || i + numLenBytes > end) break
                len = 0
                for (k in 0 until numLenBytes) {
                    len = (len shl 8) or (data[i++].toInt() and 0xFF)
                }
            }
            if (len < 0 || i + len > end) break
            val valEnd = i + len
            if (isConstructed) {
                scanTlv(data, i, valEnd, visitor)
            } else {
                val slice = data.copyOfRange(i, valEnd)
                visitor(tag, slice)
                slice.fill(0)
            }
            i = valEnd
        }
    }

    // --- Offline UPI Quick-Pay ---

    private fun queryInstalledUpiApps(): List<Map<String, String>> {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("upi://pay"))
        val pm = packageManager
        val resolves = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(intent, 0)
        }
        val seen = mutableSetOf<String>()
        val list = mutableListOf<Map<String, String>>()
        for (ri in resolves) {
            val pkg = ri.activityInfo?.packageName ?: continue
            if (!seen.add(pkg)) continue
            val label = ri.loadLabel(pm)?.toString() ?: pkg
            list.add(mapOf("packageName" to pkg, "appName" to label))
        }
        list.sortBy { it["appName"]?.lowercase() ?: "" }
        return list
    }

    private fun launchUpiUri(uriStr: String, packageName: String?): Boolean {
        return try {
            val uri = Uri.parse(uriStr)
            if (uri.scheme != "upi" || uri.host != "pay" || uri.getQueryParameter("pa").isNullOrBlank()) return false
            val intent = Intent(Intent.ACTION_VIEW, uri)
            if (packageName.isNullOrBlank()) {
                if (queryInstalledUpiApps().isEmpty()) return false
                startActivity(Intent.createChooser(intent, "Open UPI App"))
            } else {
                startActivity(intent.setPackage(packageName))
            }
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun launchUpiApp(packageName: String?): Boolean {
        return try {
            if (!packageName.isNullOrBlank()) {
                val launch = packageManager.getLaunchIntentForPackage(packageName)
                if (launch != null) {
                    launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(launch)
                    return true
                }
            }
            val launchers = queryInstalledUpiApps().mapNotNull {
                it["packageName"]?.let { name -> packageManager.getLaunchIntentForPackage(name) }
            }
            if (launchers.isEmpty()) return false
            val chooser = Intent.createChooser(launchers.first(), "Open UPI App").apply {
                putExtra(Intent.EXTRA_INITIAL_INTENTS, launchers.drop(1).toTypedArray())
            }
            startActivity(chooser)
            true
        } catch (_: Exception) {
            false
        }
    }

    // --- Optional On-Device SMS Sync (Zero Raw SMS Storage) ---

    private fun readRecentInboxSms(limit: Int): List<Map<String, Any>> {
        val granted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.READ_SMS
        ) == PackageManager.PERMISSION_GRANTED
        if (!granted) return emptyList()

        val uri = Uri.parse("content://sms/inbox")
        val projection = arrayOf("_id", "address", "body", "date")
        val out = mutableListOf<Map<String, Any>>()

        return try {
            contentResolver.query(uri, projection, null, null, "date DESC, _id DESC")
                ?.use { cursor ->
                    val idIdx = cursor.getColumnIndexOrThrow("_id")
                    val addrIdx = cursor.getColumnIndexOrThrow("address")
                    val bodyIdx = cursor.getColumnIndexOrThrow("body")
                    val dateIdx = cursor.getColumnIndexOrThrow("date")
                    var count = 0
                    while (cursor.moveToNext() && count < limit) {
                        out.add(
                            mapOf(
                                "id" to cursor.getLong(idIdx),
                                "sender" to (cursor.getString(addrIdx) ?: ""),
                                "body" to (cursor.getString(bodyIdx) ?: ""),
                                "dateMs" to cursor.getLong(dateIdx)
                            )
                        )
                        count++
                    }
                }
            out
        } catch (_: Exception) {
            emptyList()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_READ_SMS) {
            val callback = pendingSmsPermResult ?: return
            pendingSmsPermResult = null
            val granted = grantResults.isNotEmpty() &&
                grantResults.all { it == PackageManager.PERMISSION_GRANTED }
            callback.success(granted)
        }
    }

    // --- Incoming PDF Share/View Intent Capture ---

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

        val bytes = readUriBytes(uri, MAX_PDF_BYTES) ?: return
        val fileName = resolveDisplayName(uri) ?: "statement.pdf"
        pendingPdfBytes?.fill(0)
        pendingPdfBytes = bytes
        pendingPdfName = fileName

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

    @Suppress("DEPRECATION")
    private fun verifyPackage(path: String?, version: String?): Boolean {
        if (path == null) return false
        return try {
            val file = File(path).canonicalFile
            if (file.parentFile != File(cacheDir, "updates").canonicalFile || !file.isFile) return false
            val flags = if (Build.VERSION.SDK_INT >= 28) PackageManager.GET_SIGNING_CERTIFICATES else PackageManager.GET_SIGNATURES
            val incoming = packageManager.getPackageArchiveInfo(file.path, flags) ?: return false
            val installed = packageManager.getPackageInfo(packageName, flags)
            fun signer(info: android.content.pm.PackageInfo): String? {
                val signatures = if (Build.VERSION.SDK_INT >= 28) info.signingInfo?.apkContentsSigners else info.signatures
                val bytes = signatures?.singleOrNull()?.toByteArray() ?: return null
                return java.security.MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }
            }
            StandardIdentity.accept(incoming.packageName, incoming.versionName, version, incoming.versionCode, installed.versionCode,
                signer(incoming), signer(installed))
        } catch (_: Exception) { false }
    }

    private fun launchApkInstaller(filePath: String): Boolean {
        return try {
            val updatesDir = File(cacheDir, "updates").canonicalFile
            val apkFile = File(filePath).canonicalFile
            val prefix = updatesDir.path + File.separator
            if (!apkFile.path.startsWith(prefix) || !apkFile.exists() || !apkFile.isFile) {
                return false
            }
            val uri = FileProvider.getUriForFile(
                this,
                "$packageName.folio_updater_provider",
                apkFile
            )
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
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
