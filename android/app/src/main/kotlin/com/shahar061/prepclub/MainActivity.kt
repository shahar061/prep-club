package com.shahar061.prepclub

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.core.content.IntentCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

/**
 * Receives links and videos from other apps' share sheets. The Dart side
 * (lib/data/share_inbox.dart) asks for them with "take", at start and whenever
 * we call "shared".
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var shared: Map<String, String>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "prep_club/share").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(shared)
                    shared = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // A restored activity still has the old intent; don't import it twice.
        if (savedInstanceState == null) receive(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        receive(intent)
    }

    private fun receive(intent: Intent) {
        val fromRecents = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (intent.action != Intent.ACTION_SEND || fromRecents) return
        if (intent.type?.startsWith("video/") == true) {
            val uri = IntentCompat.getParcelableExtra(intent, Intent.EXTRA_STREAM, Uri::class.java)
            if (uri?.scheme == "content") copyVideo(uri)
        } else {
            intent.getStringExtra(Intent.EXTRA_TEXT)?.let { offer(mapOf("text" to it)) }
        }
    }

    /** Our permission to read the video ends with this activity, so keep a copy. */
    private fun copyVideo(uri: Uri) {
        thread {
            val folder = File(cacheDir, "shared").apply {
                deleteRecursively()
                mkdirs()
            }
            val copy = File(folder, "${System.currentTimeMillis()}.mp4")
            try {
                contentResolver.openInputStream(uri)?.use { input -> copy.outputStream().use { input.copyTo(it) } }
            } catch (_: IOException) {
                return@thread
            } catch (_: SecurityException) {
                return@thread
            }
            if (copy.length() > 0) runOnUiThread { offer(mapOf("video" to copy.path)) }
        }
    }

    private fun offer(item: Map<String, String>) {
        shared = item
        channel?.invokeMethod("shared", null)
    }
}
