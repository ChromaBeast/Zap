package com.sheersh.zap

import android.app.Activity
import android.content.Intent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Hands the files of share intents to Dart (`shared_files_channel.dart`).
 *
 * They are copied on a background thread, because the sending app controls how
 * long that takes. Finished shares wait here until Dart asks for them. Every
 * method runs on the main thread.
 */
class SharedFilesInbox(private val activity: Activity) {
    private val waiting = ArrayList<Map<String, Any>>()
    private var channel: MethodChannel? = null
    private var dartListens = false

    @Volatile
    private var closed = false

    /** Takes the files out of [intent]. Call before `super` gets the intent. */
    fun accept(intent: Intent?) {
        val sources = SharedIntentGuard.takeStreams(intent)
        if (sources.isEmpty()) return
        val context = activity.applicationContext
        // One thread for each share: a sender that never finishes must not
        // hold up the next share.
        Thread({
            val copies = SharedIntentGuard.copyToCache(context, sources) { closed }
            if (copies.paths.isNotEmpty() || copies.outOfSpace) {
                activity.runOnUiThread {
                    deliver(mapOf("paths" to copies.paths, "outOfSpace" to copies.outOfSpace))
                }
            }
        }, "zap-shared-files").start()
    }

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, "zap/shared_files").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "ready") {
                    dartListens = true
                    result.success(ArrayList(waiting))
                    waiting.clear()
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    fun close() {
        closed = true
        channel?.setMethodCallHandler(null)
        channel = null
        waiting.clear()
    }

    private fun deliver(share: Map<String, Any>) {
        if (closed) return
        val target = channel
        if (target == null || !dartListens) {
            waiting.add(share)
            return
        }
        target.invokeMethod("shared", share, object : MethodChannel.Result {
            override fun success(result: Any?) = Unit

            // Dart got the share, so sending it again would not help.
            override fun error(code: String, message: String?, details: Any?) = Unit

            // Nobody listens, for example after sign-out: keep it for later.
            override fun notImplemented() {
                dartListens = false
                if (!closed) waiting.add(share)
            }
        })
    }
}
