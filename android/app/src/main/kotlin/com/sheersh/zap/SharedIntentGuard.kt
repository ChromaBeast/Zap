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

/**
 * Makes incoming share intents safe before the share plugin reads them.
 *
 * Any app can send Zap a share intent. The plugin writes each shared stream to
 * a path built from the name the sending app reports, and takes `file:` paths
 * as they are, so a hostile app could overwrite or send Zap's own files. Each
 * stream is copied here instead, under a cleaned name in a new folder, and the
 * intent is rewritten to point at that copy. Anything else is dropped.
 */
object SharedIntentGuard {
    private const val TAG = "SharedIntentGuard"
    private const val SHARE_DIR = "shared_in"
    private const val MAX_NAME_BYTES = 200
    private const val MAX_EXTENSION_CHARS = 16
    private const val KEEP_MILLIS = 7L * 24 * 60 * 60 * 1000

    /**
     * The plugin renames files without an extension. They carry this ending
     * until Dart removes it (`shared_file_name.dart`, keep both the same).
     */
    private const val NO_EXTENSION_MARKER = ".zapnoext"

    /** Rewrites [intent] in place. Call before `super` passes it to plugins. */
    fun secure(context: Context, intent: Intent?) {
        if (intent == null) return
        val multiple = intent.action == Intent.ACTION_SEND_MULTIPLE
        if (!multiple && intent.action != Intent.ACTION_SEND) return
        try {
            val sources = streams(intent, multiple)
            intent.removeExtra(Intent.EXTRA_STREAM)
            // Reopened from Recents: these files were already handled.
            if ((intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) return
            if (sources.isEmpty()) return

            val root = File(context.cacheDir, SHARE_DIR)
            deleteOldCopies(root)
            val copies = ArrayList<Uri>()
            for (source in sources) {
                copyToCache(context, source, root)?.let { copies.add(Uri.fromFile(it)) }
            }
            if (copies.isEmpty()) return
            if (multiple) {
                intent.putParcelableArrayListExtra(Intent.EXTRA_STREAM, copies)
            } else {
                intent.putExtra(Intent.EXTRA_STREAM, copies.first())
            }
        } catch (error: RuntimeException) {
            // Malformed extras from another app must neither crash Zap nor
            // reach the plugin.
            Log.w(TAG, "Dropped an unreadable share: ${error.javaClass.simpleName}")
            intent.replaceExtras(Bundle())
        }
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

    private fun copyToCache(context: Context, source: Uri, root: File): File? {
        if (!isFromAnotherApp(context, source)) {
            Log.w(TAG, "Dropped a shared item that is not another app's content")
            return null
        }
        val folder = File(root, UUID.randomUUID().toString())
        return try {
            val resolver = context.contentResolver
            val target = File(folder, safeName(resolver, source))
            if (!folder.mkdirs()) throw IOException("Cannot create the share folder")
            val input = resolver.openInputStream(source)
                ?: throw IOException("Cannot open the shared item")
            input.use { stream ->
                FileOutputStream(target).use { stream.copyTo(it) }
            }
            target
        } catch (error: Exception) {
            Log.w(TAG, "Could not read a shared item: ${error.javaClass.simpleName}")
            folder.deleteRecursively()
            null
        }
    }

    private fun isFromAnotherApp(context: Context, uri: Uri): Boolean {
        if (uri.scheme != ContentResolver.SCHEME_CONTENT) return false
        // Android accepts a "user@" prefix in front of the authority.
        val authority = uri.authority?.substringAfterLast('@')
        if (authority.isNullOrEmpty()) return false
        val own = context.packageName
        if (authority == own || authority.startsWith("$own.")) return false
        val provider = context.packageManager.resolveContentProvider(authority, 0)
        return provider?.packageName != own
    }

    private fun safeName(resolver: ContentResolver, uri: Uri): String {
        val reported = displayName(resolver, uri).orEmpty()
            .substringAfterLast('/')
            .substringAfterLast('\\')
            .filterNot { it.isISOControl() }
            .trim()
        val name = if (reported.isEmpty() || reported == "." || reported == "..") {
            generatedName(resolver.getType(uri))
        } else {
            shorten(reported)
        }
        return if (File(name).extension.isEmpty()) name + NO_EXTENSION_MARKER else name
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
