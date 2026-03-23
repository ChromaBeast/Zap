package com.sheersh.unishare

import android.content.Intent
import android.os.StatFs
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "unishare/restart"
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
            "unishare/storage"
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
}
