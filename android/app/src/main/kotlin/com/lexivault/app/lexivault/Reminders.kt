package com.lexivault.app.lexivault

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

/** Daily review reminder, and a weekly recap on Sunday at 18:00. */
class Reminders : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        intent.getStringExtra("kind")?.let { show(context, it) }
        schedule(context) // the next one, also after a restart or update
    }

    private fun show(context: Context, kind: String) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val daily = kind == "daily"
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(NotificationChannel(
                kind, if (daily) "Review reminder" else "Weekly recap", NotificationManager.IMPORTANCE_DEFAULT))
            Notification.Builder(context, kind)
        } else {
            @Suppress("DEPRECATION") Notification.Builder(context)
        }
        val open = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
        builder.setSmallIcon(context.applicationInfo.icon)
            .setContentTitle(if (daily) "A moment to remember" else "Your week in words")
            .setContentText(if (daily) "A little revision goes a long way." else "Your weekly recap is ready.")
            .setContentIntent(open)
            .setAutoCancel(true)
        manager.notify(if (daily) 1 else 2, builder.build())
    }

    companion object {
        private fun prefs(context: Context) = context.getSharedPreferences("reminders", Context.MODE_PRIVATE)

        fun setDaily(context: Context, time: String?) {
            prefs(context).edit().putString("daily", time).apply()
            schedule(context)
        }

        fun toggleRecap(context: Context): Boolean {
            val on = !prefs(context).getBoolean("recap", false)
            prefs(context).edit().putBoolean("recap", on).apply()
            schedule(context)
            return on
        }

        private fun schedule(context: Context) {
            val time = prefs(context).getString("daily", null)?.split(":")
            set(context, "daily", 1, time?.let { next(it[0].toInt(), it[1].toInt(), null) })
            val recap = prefs(context).getBoolean("recap", false)
            set(context, "recap", 2, if (recap) next(18, 0, Calendar.SUNDAY) else null)
        }

        private fun next(hour: Int, minute: Int, weekday: Int?): Long {
            val at = Calendar.getInstance()
            at.set(Calendar.HOUR_OF_DAY, hour)
            at.set(Calendar.MINUTE, minute)
            at.set(Calendar.SECOND, 0)
            while (at.timeInMillis <= System.currentTimeMillis() ||
                (weekday != null && at.get(Calendar.DAY_OF_WEEK) != weekday)) {
                at.add(Calendar.DAY_OF_MONTH, 1)
            }
            return at.timeInMillis
        }

        private fun set(context: Context, kind: String, code: Int, at: Long?) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = PendingIntent.getBroadcast(
                context, code, Intent(context, Reminders::class.java).putExtra("kind", kind),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
            if (at == null) alarms.cancel(intent)
            else alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
        }
    }
}
