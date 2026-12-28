package com.sheersh.zap

import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import android.util.Log
import android.webkit.MimeTypeMap
import androidx.core.content.IntentCompat
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.util.UUID

/** What became of one share: the copied files, and whether space ran out. */
class SharedCopies(val paths: List<String>, val outOfSpace: Boolean)

/**
 * Takes the files out of incoming share intents before the share plugin reads
 * them.
 *
 * Any app can send Zap a share intent. The plugin writes each shared stream to
 * a path built from the name the sending app reports, and takes `file:` paths
 * as they are, so a hostile app could overwrite or send Zap's own files. Each
 * stream is copied here instead, under a cleaned name in a new folder, and
 * reaches Dart through [SharedFilesInbox]. Anything else is dropped.
 */
object SharedIntentGuard {
    private const val TAG = "SharedIntentGuard"
    private const val SHARE_DIR = "shared_in"
    private const val MAX_NAME_BYTES = 200
    private const val MAX_EXTENSION_CHARS = 16
    private const val KEEP_MILLIS = 7L * 24 * 60 * 60 * 1000
    private const val COPY_BUFFER_BYTES = 256 * 1024

    /**
     * Copying stops when it would leave less than this free. Zap shares files
     * of any size, so there is no fixed limit, but a stream that never ends
     * must not fill the device.
     */
    private const val MIN_FREE_BYTES = 256L * 1024 * 1024

    private class OutOfSpaceException : IOException()

    /**
     * Removes the shared streams from [intent] and returns them. Quick enough
     * for the main thread. Call before `super` passes the intent to plugins.
     */
    fun takeStreams(intent: Intent?): List<Uri> {
        if (intent == null) return emptyList()
        val multiple = intent.action == Intent.ACTION_SEND_MULTIPLE
        if (!multiple && intent.action != Intent.ACTION_SEND) return emptyList()
        return try {
            val sources = streams(intent, multiple)
            intent.removeExtra(Intent.EXTRA_STREAM)
            // Reopened from Recents: these files were already handled.
            val reopened = (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
            if (reopened) emptyList() else sources
        } catch (error: RuntimeException) {
            // Malformed extras from another app must neither crash Zap nor
            // reach the plugin.
            Log.w(TAG, "Dropped an unreadable share: ${error.javaClass.simpleName}")
            intent.replaceExtras(Bundle())
            emptyList()
        }
    }

    /**
     * Copies [sources] into the cache. The sending app decides how much data
     * arrives and how slowly, so never call this on the main thread. Stops
     * when [cancelled] turns true.
     */
    fun copyToCache(
        context: Context, sources: List<Uri>, cancelled: () -> Boolean
    ): SharedCopies {
        val root = File(context.cacheDir, SHARE_DIR)
        deleteOldCopies(root)
        val paths = ArrayList<String>()
        var outOfSpace = false
        for (source in sources) {
            if (cancelled()) break
            val folder = File(root, UUID.randomUUID().toString())
            try {
                paths.add(copyOne(context, source, folder, cancelled).path)
            } catch (error: Exception) {
                Log.w(TAG, "Could not read a shared item: ${error.javaClass.simpleName}")
                folder.deleteRecursively()
                if (error is OutOfSpaceException) outOfSpace = true
            }
        }
        return SharedCopies(paths, outOfSpace)
    }

    private fun streams(intent: Intent, multiple: Boolean): List<Uri> {
        if (multiple) {
            return IntentCompat.getParcelableArrayListExtra(
                intent, Intent.EXTRA_STREAM, Uri::class.java
            )?.toList() ?: emptyList()
        }
        val single = IntentCompat.getParcelableExtra(
            intent, Intent.EXTRA_STREAM, Uri::class.java
        )
        return if (single == null) emptyList() else listOf(single)
    }

    private fun copyOne(
        context: Context, source: Uri, folder: File, cancelled: () -> Boolean
    ): File {
        if (!isFromAnotherApp(context, source)) {
            throw IOException("Not another app's content")
        }
        val resolver = context.contentResolver
        val target = File(folder, safeName(resolver, source))
        if (!folder.mkdirs()) throw IOException("Cannot create the share folder")
        val input = resolver.openInputStream(source)
            ?: throw IOException("Cannot open the shared item")
        input.use { from ->
            FileOutputStream(target).use { to ->
                val buffer = ByteArray(COPY_BUFFER_BYTES)
                while (true) {
                    val count = from.read(buffer)
                    if (count < 0) break
                    if (cancelled()) throw IOException("Zap was closed")
                    if (folder.usableSpace - count < MIN_FREE_BYTES) {
                        throw OutOfSpaceException()
                    }
                    to.write(buffer, 0, count)
                }
            }
        }
        return target
    }

    private fun isFromAnotherApp(context: Context, uri: Uri): Boolean {
        if (uri.scheme != ContentResolver.SCHEME_CONTENT) return false
        // Android accepts a "user@" prefix in front of the authority.
        val authority = uri.authority?.substringAfterLast('@')
        if (authority.isNullOrEmpty()) return false
        // Ask who owns the provider: another app may use Zap's package name as
        // a prefix, and Zap's own providers do not all have to. Android always
        // lets an app see its own providers, so an unknown one is not Zap's.
        val provider = context.packageManager.resolveContentProvider(authority, 0)
        return provider?.packageName != context.packageName
    }

    private fun safeName(resolver: ContentResolver, uri: Uri): String {
        val reported = displayName(resolver, uri).orEmpty()
            .substringAfterLast('/')
            .substringAfterLast('\\')
            .filterNot { it.isISOControl() }
            .trim()
        return if (reported.isEmpty() || reported == "." || reported == "..") {
            generatedName(resolver.getType(uri))
        } else {
            shorten(reported)
        }
    }

    private fun displayName(resolver: ContentResolver, uri: Uri): String? = try {
        resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
            val column = it.getColumnIndex(OpenableColumns.DISPLAY_NAME)
            if (column >= 0 && it.moveToFirst()) it.getString(column) else null
        }
    } catch (error: RuntimeException) {
        Log.w(TAG, "No name for a shared item: ${error.javaClass.simpleName}")
        null
    }

    private fun generatedName(mimeType: String?): String {
        val prefix = when {
            mimeType?.startsWith("image/") == true -> "IMG"
            mimeType?.startsWith("video/") == true -> "VID"
            else -> "FILE"
        }
        val extension = mimeType?.let {
            MimeTypeMap.getSingleton().getExtensionFromMimeType(it)
        }
        val base = "${prefix}_${System.currentTimeMillis()}"
        return if (extension.isNullOrEmpty()) base else "$base.$extension"
    }

    /** Fits [name] into a file name, keeping its extension. */
    private fun shorten(name: String): String {
        val dot = name.lastIndexOf('.')
        val extension = if (dot > 0 && name.length - dot <= MAX_EXTENSION_CHARS) {
            name.substring(dot)
        } else {
            ""
        }
        var stem = name.removeSuffix(extension).take(MAX_NAME_BYTES)
        while ((stem + extension).toByteArray().size > MAX_NAME_BYTES) {
            stem = stem.dropLast(1)
        }
        // Do not leave half of an emoji behind.
        if (stem.isNotEmpty() && stem.last().isHighSurrogate()) stem = stem.dropLast(1)
        return stem + extension
    }

    private fun deleteOldCopies(root: File) {
        val oldest = System.currentTimeMillis() - KEEP_MILLIS
        root.listFiles()?.forEach { folder ->
            if (folder.lastModified() < oldest) folder.deleteRecursively()
        }
    }
}
