package com.nagerlabs.mutualaid

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat

/**
 * On-device scheduled notifications (listing expiry, event reminder).
 * No push backend: alarms are armed locally and re-armed after boot
 * from SharedPreferences. Inexact alarms are enough for day-scale
 * reminders and need no exact-alarm permission.
 */
object LocalAlarms {
    const val PREFS = "local_alarms"
    const val CHANNEL_ID = "paylas_reminders"

    fun schedule(context: Context, id: Int, title: String, body: String, atMillis: Long) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.edit().putString(id.toString(), "$atMillis\n$title\n$body").apply()
        arm(context, id, title, body, atMillis)
    }

    fun cancel(context: Context, id: Int) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.edit().remove(id.toString()).apply()
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarm.cancel(pendingIntent(context, id, "", ""))
    }

    fun rearmAll(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        for ((key, value) in prefs.all) {
            val parts = (value as? String)?.split("\n", limit = 3) ?: continue
            val at = parts.getOrNull(0)?.toLongOrNull() ?: continue
            val id = key.toIntOrNull() ?: continue
            if (at > now) {
                arm(context, id, parts.getOrNull(1) ?: "", parts.getOrNull(2) ?: "", at)
            } else {
                prefs.edit().remove(key).apply()
            }
        }
    }

    private fun arm(context: Context, id: Int, title: String, body: String, atMillis: Long) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarm.set(AlarmManager.RTC_WAKEUP, atMillis, pendingIntent(context, id, title, body))
    }

    private fun pendingIntent(context: Context, id: Int, title: String, body: String): PendingIntent {
        val intent = Intent(context, ExpiryAlarmReceiver::class.java).apply {
            putExtra("id", id)
            putExtra("title", title)
            putExtra("body", body)
        }
        return PendingIntent.getBroadcast(
            context, id, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }
}

class ExpiryAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("id", 0)
        val title = intent.getStringExtra("title") ?: return
        val body = intent.getStringExtra("body") ?: ""
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    LocalAlarms.CHANNEL_ID,
                    "Paylaş reminders",
                    NotificationManager.IMPORTANCE_DEFAULT
                )
            )
        }
        val open = PendingIntent.getActivity(
            context, id,
            Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val notification = NotificationCompat.Builder(context, LocalAlarms.CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        manager.notify(id, notification)
        context.getSharedPreferences(LocalAlarms.PREFS, Context.MODE_PRIVATE)
            .edit().remove(id.toString()).apply()
    }
}

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            LocalAlarms.rearmAll(context)
        }
    }
}
