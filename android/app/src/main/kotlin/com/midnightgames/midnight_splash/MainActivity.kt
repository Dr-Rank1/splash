package com.midnightgames.midnight_splash

import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val shortcutChannel = "com.midnightgames.midnight_splash/shortcuts"
    private val shareChannel = "com.midnightgames.midnight_splash/share"
    private var pendingShortcut: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingShortcut = intent?.getStringExtra("splash_shortcut")

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shortcutChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "getInitialShortcut") {
                    val value = pendingShortcut
                    pendingShortcut = null
                    result.success(value)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shareChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "shareText" -> {
                        val text = call.argument<String>("text") ?: ""
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, text)
                        }
                        startActivity(Intent.createChooser(send, "Share Splash!"))
                        result.success(true)
                    }
                    "sharePng" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val text = call.argument<String>("text") ?: "Check out my Splash! run!"
                        if (bytes == null) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val outFile = File(cacheDir, "splash_postcard.png")
                        outFile.writeBytes(bytes)
                        val uri = FileProvider.getUriForFile(
                            this,
                            "${packageName}.fileprovider",
                            outFile
                        )
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "image/png"
                            putExtra(Intent.EXTRA_STREAM, uri)
                            putExtra(Intent.EXTRA_TEXT, text)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        startActivity(Intent.createChooser(send, "Share Trick-Shot Postcard"))
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        pendingShortcut = intent.getStringExtra("splash_shortcut")
    }
}
