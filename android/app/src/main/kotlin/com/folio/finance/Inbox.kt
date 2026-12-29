package com.folio.finance

import android.Manifest
import android.app.KeyguardManager
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.*
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

object Inbox {
    private val reader = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private const val JOB = 830
    private fun prefs(c: Context) = c.getSharedPreferences("local_tracking", Context.MODE_PRIVATE)
    fun enabled(c: Context) = prefs(c).getBoolean("live", false) &&
        c.checkSelfPermission(Manifest.permission.READ_SMS) == PackageManager.PERMISSION_GRANTED &&
        c.checkSelfPermission(Manifest.permission.RECEIVE_SMS) == PackageManager.PERMISSION_GRANTED
    fun toggle(c: Context, value: Boolean) {
        prefs(c).edit().putBoolean("live", value).apply()
        if (value) enqueue(c) else c.getSystemService(JobScheduler::class.java)!!.cancel(JOB)
    }
    fun enqueue(c: Context, attempt: Int = 0) {
        if (!enabled(c) || attempt > 3) return
        val extras = android.os.PersistableBundle().apply { putInt("attempt", attempt) }
        c.getSystemService(JobScheduler::class.java)!!.schedule(
            JobInfo.Builder(JOB, ComponentName(c, CatchUpService::class.java))
                .setMinimumLatency(5000L shl attempt).setPersisted(true).setExtras(extras).build())
    }
    fun page(c: Context, date: Long, id: Long, result: MethodChannel.Result) {
        reader.execute {
            try {
                val rows = mutableListOf<Map<String, Any>>()
                val uri = Uri.parse("content://sms/inbox")
                val cursor = c.contentResolver.query(uri, arrayOf("_id","address","body","date"),
                    "(date > ?) OR (date = ? AND _id > ?)", arrayOf("$date","$date","$id"), "date ASC, _id ASC")
                    ?: error("Inbox unavailable")
                cursor.use {
                    while (rows.size < 250 && it.moveToNext()) {
                        rows.add(mapOf("id" to it.getLong(0), "sender" to (it.getString(1) ?: ""),
                            "body" to (it.getString(2) ?: ""), "dateMs" to it.getLong(3)))
                    }
                }
                main.post { result.success(rows) }
            } catch (_: Exception) {
                main.post { result.error("UNAVAILABLE","Cannot access inbox",null) }
            }
        }
    }
}

class SmsSignalReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Telephony.Sms.Intents.SMS_RECEIVED_ACTION || intent.action == Intent.ACTION_BOOT_COMPLETED)
            Inbox.enqueue(context)
    }
}

class CatchUpService : JobService() {
    private var engine: FlutterEngine? = null
    private val handler = Handler(Looper.getMainLooper())
    override fun onStartJob(params: JobParameters): Boolean {
        if (!Inbox.enabled(this)) return false
        val attempt = params.extras.getInt("attempt")
        if (getSystemService(KeyguardManager::class.java)!!.isDeviceLocked) {
            handler.post { Inbox.enqueue(this, attempt + 1) }
            return false
        }
        val runtime = FlutterEngine(applicationContext)
        engine = runtime
        fun finish(retry: Boolean) {
            if (engine !== runtime) return
            close()
            jobFinished(params, false)
            // One delayed overlapping pass also covers receivers called
            // before the provider writes the SMS, even with older inbox rows.
            if (retry || attempt == 0) Inbox.enqueue(this, attempt + 1)
        }
        handler.postDelayed({ finish(true) }, 100000L)
        MethodChannel(runtime.dartExecutor.binaryMessenger, "com.folio.finance/platform")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isLive" -> result.success(Inbox.enabled(this) && !getSystemService(KeyguardManager::class.java)!!.isDeviceLocked)
                    "readInboxSmsSince" -> if (!Inbox.enabled(this)) result.error("DISABLED",null,null)
                        else Inbox.page(this,call.argument<Number>("lastDateMs")!!.toLong(),
                            call.argument<Number>("lastId")!!.toLong(),result)
                    "complete" -> {
                        result.success(null)
                        handler.post { finish(call.arguments != true) }
                    }
                    else -> result.notImplemented()
                }
            }
        val path = FlutterInjector.instance().flutterLoader().findAppBundlePath()
        runtime.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint(path,"backgroundScan"))
        return true
    }
    private fun close() {
        handler.removeCallbacksAndMessages(null)
        engine?.destroy()
        engine = null
    }
    override fun onStopJob(params: JobParameters): Boolean {
        close()
        return false
    }
}
