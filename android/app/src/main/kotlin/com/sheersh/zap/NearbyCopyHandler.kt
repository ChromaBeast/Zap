package com.sheersh.zap

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.security.MessageDigest
import java.util.concurrent.Executors

/**
 * Saves a received Nearby Connections file payload: copies the content URI to
 * the destination while computing its SHA-256 in the same pass, then deletes
 * the source URI as the nearby_connections plugin does. Returns the lowercase
 * hex digest; any failure is reported as an error, never as a quiet `false`.
 * The source URI is deleted whether or not the copy succeeds.
 */
class NearbyCopyHandler(context: Context) {
    private val appContext = context.applicationContext
    private val mainHandler = Handler(Looper.getMainLooper())

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "copyAndHash" -> copyAndHash(call, result)
            "discard" -> discard(call, result)
            else -> result.notImplemented()
        }
    }

    /** Deletes a received payload that will not be saved. */
    private fun discard(call: MethodCall, result: MethodChannel.Result) {
        val source = call.argument<String>("sourceUri")
        if (source.isNullOrBlank()) {
            result.error("invalid-argument", "Missing sourceUri", null)
            return
        }
        executor.execute {
            deleteSource(Uri.parse(source))
            mainHandler.post { result.success(null) }
        }
    }

    private fun copyAndHash(call: MethodCall, result: MethodChannel.Result) {
        val source = call.argument<String>("sourceUri")
        val destination = call.argument<String>("destinationPath")
        if (source.isNullOrBlank() || destination.isNullOrBlank()) {
            result.error("invalid-argument", "Missing sourceUri or destinationPath", null)
            return
        }
        executor.execute {
            try {
                val digest = copyAndHash(Uri.parse(source), File(destination))
                mainHandler.post { result.success(digest) }
            } catch (error: Exception) {
                mainHandler.post { result.error("copy-failed", error.message, null) }
            }
        }
    }

    private fun copyAndHash(uri: Uri, destination: File): String {
        val digest = MessageDigest.getInstance("SHA-256")
        // The payload is consumed either way: Dart cannot delete a content URI,
        // so a failed copy must not leave it behind in the provider.
        try {
            val input = appContext.contentResolver.openInputStream(uri)
                ?: throw IOException("Cannot open received payload")
            input.use { source ->
                FileOutputStream(destination).use { sink ->
                    val buffer = ByteArray(BUFFER_BYTES)
                    while (true) {
                        val read = source.read(buffer)
                        if (read < 0) break
                        digest.update(buffer, 0, read)
                        sink.write(buffer, 0, read)
                    }
                }
            }
        } catch (error: Exception) {
            // Never leave a partial file behind (a full disk, a closed stream);
            // the failure goes back to the sender, who can send the file again.
            if (destination.exists() && !destination.delete()) {
                Log.w(TAG, "Could not delete partial file: ${destination.path}")
            }
            throw error
        } finally {
            deleteSource(uri)
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }

    private fun deleteSource(uri: Uri) {
        try {
            appContext.contentResolver.delete(uri, null, null)
        } catch (error: Exception) {
            Log.w(TAG, "Could not delete received payload: ${error.message}")
        }
    }

    companion object {
        private const val TAG = "NearbyCopyHandler"
        private const val BUFFER_BYTES = 1 shl 20
        private val executor = Executors.newSingleThreadExecutor()
    }
}
