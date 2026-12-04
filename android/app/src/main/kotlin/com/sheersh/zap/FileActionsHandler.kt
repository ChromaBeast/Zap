package com.sheersh.zap

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

class FileActionsHandler(private val activity: Activity) {
    fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "openFile") {
            result.notImplemented()
            return
        }
        val path = call.argument<String>("path")
        if (path.isNullOrBlank() || !File(path).isFile || !isShareable(File(path))) {
            result.success(false)
            return
        }
        try {
            val uri = FileProvider.getUriForFile(
                activity,
                "${activity.packageName}.file_actions",
                File(path)
            )
            val mimeType = activity.contentResolver.getType(uri) ?: "application/octet-stream"
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, mimeType)
                clipData = ClipData.newRawUri("File", uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            activity.startActivity(intent)
            result.success(true)
        } catch (_: ActivityNotFoundException) {
            result.success(false)
        } catch (error: Exception) {
            result.error("open-file", error.message, null)
        }
    }

    /// Inside the app's private storage, only files saved straight into the
    /// fallback receive folder can be opened, never the app's own data.
    private fun isShareable(file: File): Boolean {
        val target = file.canonicalFile
        val dataDir = activity.filesDir.parentFile?.canonicalFile ?: return true
        if (!target.path.startsWith(dataDir.path + File.separator)) return true
        val receiveDir = File(dataDir, "app_flutter").canonicalFile
        if (target.parentFile != receiveDir) return false
        val name = target.name
        return !name.startsWith("db.sqlite") &&
            !name.startsWith("GetStorage") &&
            !name.startsWith(".")
    }
}
