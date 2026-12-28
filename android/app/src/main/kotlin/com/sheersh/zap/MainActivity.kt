package com.sheersh.zap

import android.content.Context
import android.content.Intent
import android.net.wifi.WifiManager
import android.os.Bundle
import android.os.StatFs
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var multicastLock: WifiManager.MulticastLock? = null
    private val sharedFiles = SharedFilesInbox(this)
    private lateinit var liveUpdateNotificationManager: LiveUpdateNotificationManager

    override fun onCreate(savedInstanceState: Bundle?) {
        // Before super: that is where the share plugin reads the intent.
        sharedFiles.accept(intent)
        super.onCreate(savedInstanceState)
        // Draw edge-to-edge on every API level, matching Android 15+ defaults.
        // Runs after super so it replaces Flutter's translucent status bar scrim.
        WindowCompat.enableEdgeToEdge(window)
    }

    override fun onNewIntent(intent: Intent) {
        sharedFiles.accept(intent)
        super.onNewIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        sharedFiles.attach(flutterEngine.dartExecutor.binaryMessenger)
        liveUpdateNotificationManager = LiveUpdateNotificationManager(applicationContext)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "zap/file_actions"
        ).setMethodCallHandler { call, result ->
            FileActionsHandler(this).handle(call, result)
        }

        val nearbyCopyHandler = NearbyCopyHandler(this)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "zap/nearby_copy"
        ).setMethodCallHandler { call, result ->
            nearbyCopyHandler.handle(call, result)
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "zap/restart"
        ).setMethodCallHandler { call, result ->
            if (call.method == "restartApp") {
                restartApp()
                result.success(null)
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "zap/storage"
        ).setMethodCallHandler { call, result ->
            if (call.method == "availableBytes") {
                val path = call.argument<String>("path")
                if (path.isNullOrBlank()) {
                    result.error("invalid-argument", "Missing path", null)
                    return@setMethodCallHandler
                }
                try {
                    val stat = StatFs(path)
                    result.success(stat.availableBytes)
                } catch (error: Exception) {
                    result.error("storage-error", error.message, null)
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "zap/local_network"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "acquireMulticastLock" -> {
                    Thread {
                        try {
                            acquireMulticastLock()
                            runOnUiThread { result.success(true) }
                        } catch (error: Exception) {
                            runOnUiThread { result.error("multicast-lock", error.message, null) }
                        }
                    }.start()
                }
                "releaseMulticastLock" -> {
                    Thread {
                        try {
                            releaseMulticastLock()
                            runOnUiThread { result.success(true) }
                        } catch (error: Exception) {
                            runOnUiThread { result.error("multicast-lock-release", error.message, null) }
                        }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "zap/live_updates"
        ).setMethodCallHandler { call, result ->
            liveUpdateNotificationManager.handle(call, result)
        }

        val foregroundChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "zap/foreground_service"
        )
        ZapForegroundService.onTimeout = { foregroundChannel.invokeMethod("onTimeout", null) }
        foregroundChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> {
                    try {
                        ZapForegroundService.title = call.argument<String>("title") ?: ZapForegroundService.title
                        ZapForegroundService.body = call.argument<String>("body") ?: ZapForegroundService.body
                        ZapForegroundService.start(applicationContext)
                        result.success(true)
                    } catch (error: RuntimeException) {
                        result.error("foreground_service_start_failed", error.message, null)
                    }
                }
                "stop" -> {
                    ZapForegroundService.stop(applicationContext)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        ZapForegroundService.onTimeout = null
        sharedFiles.close()
        releaseMulticastLock()
        super.onDestroy()
    }

    private fun restartApp() {
        val launchIntent = packageManager
            .getLaunchIntentForPackage(packageName)
            ?.apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
            }

        if (launchIntent != null) {
            startActivity(launchIntent)
        }

        finishAffinity()
        Runtime.getRuntime().exit(0)
    }

    private fun acquireMulticastLock() {
        if (multicastLock?.isHeld == true) {
            return
        }
        val wifiManager = applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
            ?: error("WifiManager unavailable")
        multicastLock = wifiManager.createMulticastLock("zap-local-nearby").apply {
            setReferenceCounted(false)
            acquire()
        }
    }

    private fun releaseMulticastLock() {
        multicastLock?.let { lock ->
            if (lock.isHeld) {
                lock.release()
            }
        }
        multicastLock = null
    }
}
