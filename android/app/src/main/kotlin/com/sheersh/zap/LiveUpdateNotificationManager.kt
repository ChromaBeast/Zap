package com.sheersh.zap

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.math.roundToInt

class LiveUpdateNotificationManager(
    private val context: Context,
) {
    companion object {
        private const val TAG = "LiveUpdateManager"
        // Created with a translated name by the Dart side; this is a fallback.
        private const val CHANNEL_ID = "zap_transfer_live"
        private const val CHANNEL_NAME = "Live transfer updates"
        private const val CHANNEL_DESCRIPTION = "Shows active transfers as a live update in the status bar"
        private const val NOTIFICATION_TAG_PREFIX = "live_transfer"
        private const val METHOD_UPSERT = "upsertLiveTransfer"
        private const val METHOD_COMPLETE = "completeLiveTransfer"
        private const val METHOD_FAIL = "failLiveTransfer"
        private const val METHOD_CANCEL = "cancelLiveTransfer"
        private const val METHOD_CAN_POST_PROMOTED = "canPostPromotedNotifications"
        private const val METHOD_OPEN_SETTINGS = "openPromotedNotificationSettings"
        private const val ACTION_MANAGE_APP_PROMOTED_NOTIFICATIONS =
            "android.settings.APP_PROMOTED_NOTIFICATION_SETTINGS"
    }

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_UPSERT -> {
                val payload = call.arguments as? Map<*, *>
                if (payload == null) {
                    result.error("invalid-argument", "payload must be a map", null)
                    return
                }
                upsertLiveTransfer(payload)
                result.success(true)
            }

            METHOD_COMPLETE -> {
                val payload = call.arguments as? Map<*, *>
                if (payload == null) {
                    result.error("invalid-argument", "payload must be a map", null)
                    return
                }
                completeLiveTransfer(payload)
                result.success(true)
            }

            METHOD_FAIL -> {
                val payload = call.arguments as? Map<*, *>
                if (payload == null) {
                    result.error("invalid-argument", "payload must be a map", null)
                    return
                }
                failLiveTransfer(payload)
                result.success(true)
            }

            METHOD_CANCEL -> {
                val transferId = call.arguments as? String
                if (transferId.isNullOrBlank()) {
                    result.error("invalid-argument", "transferId must be a non-empty string", null)
                    return
                }
                cancelLiveTransfer(transferId)
                result.success(true)
            }

            METHOD_CAN_POST_PROMOTED -> {
                result.success(canPostPromotedNotifications())
            }

            METHOD_OPEN_SETTINGS -> {
                openPromotedNotificationSettings()
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }

    fun canPostPromotedNotifications(): Boolean {
        return if (Build.VERSION.SDK_INT >= 36) {
            val manager = context.getSystemService(NotificationManager::class.java)
            manager?.canPostPromotedNotifications() == true
        } else {
            false
        }
    }

    private fun upsertLiveTransfer(payload: Map<*, *>) {
        val transferId = payload["transferId"]?.toString()?.trim().orEmpty()
        if (transferId.isEmpty()) {
            Log.w(TAG, "Skipping live update without transferId")
            return
        }
        postTransferNotification(
            transferId = transferId,
            title = payload["title"]?.toString()?.ifBlank { "Transfer" } ?: "Transfer",
            body = payload["body"]?.toString()?.ifBlank { "Transfer in progress" } ?: "Transfer in progress",
            progress = payload.asProgressPercent(),
            indeterminate = payload.asBoolean("indeterminate"),
            ongoing = payload.asBoolean("ongoing", defaultValue = true),
            shortCriticalText = payload["shortCriticalText"]?.toString(),
            whenEpochMs = payload.asLong("whenEpochMs"),
            requestPromoted = true,
        )
    }

    private fun completeLiveTransfer(payload: Map<*, *>) {
        val transferId = payload["transferId"]?.toString()?.trim().orEmpty()
        if (transferId.isEmpty()) {
            Log.w(TAG, "Skipping complete update without transferId")
            return
        }
        postTransferNotification(
            transferId = transferId,
            title = payload["title"]?.toString()?.ifBlank { "Transfer complete" } ?: "Transfer complete",
            body = payload["body"]?.toString()?.ifBlank { "Transfer complete" } ?: "Transfer complete",
            progress = 100,
            indeterminate = false,
            ongoing = false,
            shortCriticalText = null,
            whenEpochMs = payload.asLong("whenEpochMs"),
            requestPromoted = false,
        )
    }

    private fun failLiveTransfer(payload: Map<*, *>) {
        val transferId = payload["transferId"]?.toString()?.trim().orEmpty()
        if (transferId.isEmpty()) {
            Log.w(TAG, "Skipping failed update without transferId")
            return
        }
        postTransferNotification(
            transferId = transferId,
            title = payload["title"]?.toString()?.ifBlank { "Transfer failed" } ?: "Transfer failed",
            body = payload["body"]?.toString()?.ifBlank { "Transfer failed" } ?: "Transfer failed",
            // Pass null so the ProgressStyle shows no bar on failure — a 0% bar
            // would be confusing and doesn't accurately represent an error state.
            progress = null,
            indeterminate = false,
            ongoing = false,
            shortCriticalText = null,
            whenEpochMs = payload.asLong("whenEpochMs"),
            requestPromoted = false,
        )
    }

    private fun cancelLiveTransfer(transferId: String) {
        NotificationManagerCompat.from(context).cancel(notificationTag(transferId), notificationId(transferId))
    }

    private fun postTransferNotification(
        transferId: String,
        title: String,
        body: String,
        progress: Int?,
        indeterminate: Boolean,
        ongoing: Boolean,
        shortCriticalText: String?,
        whenEpochMs: Long?,
        requestPromoted: Boolean,
    ) {
        ensureChannel()

        val launchIntent = context.packageManager
            .getLaunchIntentForPackage(context.packageName)
            ?.apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            }

        val contentIntent = launchIntent?.let {
            PendingIntent.getActivity(
                context,
                notificationId(transferId),
                it,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
        }

        val style = NotificationCompat.ProgressStyle()
            .setStyledByProgress(true)
            .setProgressIndeterminate(indeterminate)
        if (!indeterminate) {
            style.setProgress(progress ?: 0)
        }

        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_zap_notification)
            .setColor(ZapNotificationStyle.ACCENT)
            .setContentTitle(title)
            .setContentText(body)
            .setOnlyAlertOnce(true)
            .setPriority(if (ongoing) NotificationCompat.PRIORITY_LOW else NotificationCompat.PRIORITY_DEFAULT)
            .setCategory(if (ongoing) NotificationCompat.CATEGORY_PROGRESS else NotificationCompat.CATEGORY_STATUS)
            .setOngoing(ongoing)
            .setAutoCancel(!ongoing)
            .setStyle(style)
            .setRequestPromotedOngoing(requestPromoted && ongoing)

        if (contentIntent != null) {
            builder.setContentIntent(contentIntent)
        }

        if (whenEpochMs != null && whenEpochMs > 0L) {
            builder.setWhen(whenEpochMs)
            builder.setShowWhen(true)
        } else {
            builder.setShowWhen(false)
        }

        if (!shortCriticalText.isNullOrBlank()) {
            builder.setShortCriticalText(shortCriticalText.take(7))
        }

        val notification = builder.build()
        if (Build.VERSION.SDK_INT >= 36) {
            try {
                val promotable = NotificationCompat.hasPromotableCharacteristics(notification)
                Log.d(TAG, "Live update promotable=$promotable transferId=$transferId")
            } catch (error: Throwable) {
                Log.w(TAG, "Unable to compute promotable characteristics: ${error.message}")
            }
        }

        NotificationManagerCompat.from(context).notify(
            notificationTag(transferId),
            notificationId(transferId),
            notification,
        )
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return
        }
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val existing = manager.getNotificationChannel(CHANNEL_ID)
        if (existing != null) {
            return
        }

        val channel = NotificationChannel(
            CHANNEL_ID,
            CHANNEL_NAME,
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = CHANNEL_DESCRIPTION
            setShowBadge(false)
            setSound(null, null)
            enableVibration(false)
            lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }

    private fun openPromotedNotificationSettings() {
        val intent = if (Build.VERSION.SDK_INT >= 36) {
            Intent(ACTION_MANAGE_APP_PROMOTED_NOTIFICATIONS)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
        }.apply {
            data = Uri.fromParts("package", context.packageName, null)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(intent)
    }

    private fun notificationId(transferId: String): Int {
        return transferId.hashCode() and 0x7fffffff
    }

    private fun notificationTag(transferId: String): String {
        return "$NOTIFICATION_TAG_PREFIX:$transferId"
    }
}

private fun Map<*, *>.asBoolean(key: String, defaultValue: Boolean = false): Boolean {
    val value = this[key] ?: return defaultValue
    return when (value) {
        is Boolean -> value
        is Number -> value.toInt() != 0
        else -> value.toString().equals("true", ignoreCase = true)
    }
}

private fun Map<*, *>.asLong(key: String): Long? {
    val value = this[key] ?: return null
    return when (value) {
        is Long -> value
        is Int -> value.toLong()
        is Number -> value.toLong()
        else -> value.toString().toLongOrNull()
    }
}

private fun Map<*, *>.asProgressPercent(): Int? {
    val value = this["progressPercent"] ?: this["progress"] ?: return null
    val numeric = when (value) {
        is Int -> value.toDouble()
        is Long -> value.toDouble()
        is Float -> value.toDouble()
        is Double -> value
        is Number -> value.toDouble()
        else -> value.toString().toDoubleOrNull() ?: return null
    }
    return numeric.roundToInt().coerceIn(0, 100)
}
