package com.ibrahimzengin.zikirmatik

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.database.sqlite.SQLiteDatabase
import android.os.Build

object CounterNotification {
    private const val channelId = "lock_screen_counter"
    private const val notificationId = 4107
    private const val preferences = "lock_counter_preferences"
    private const val activeKey = "active"
    const val incrementAction = "com.ibrahimzengin.zikirmatik.INCREMENT"

    fun isActive(context: Context): Boolean =
        context.getSharedPreferences(preferences, Context.MODE_PRIVATE)
            .getBoolean(activeKey, false)

    fun activate(context: Context) {
        context.getSharedPreferences(preferences, Context.MODE_PRIVATE)
            .edit().putBoolean(activeKey, true).apply()
        refresh(context)
    }

    fun deactivate(context: Context) {
        context.getSharedPreferences(preferences, Context.MODE_PRIVATE)
            .edit().putBoolean(activeKey, false).apply()
        notificationManager(context).cancel(notificationId)
    }

    fun refresh(context: Context) {
        if (!isActive(context)) return
        val state = readState(context) ?: return
        createChannel(context)
        notificationManager(context).notify(notificationId, build(context, state))
    }

    fun increment(context: Context) {
        val database = writableDatabase(context) ?: return
        database.beginTransaction()
        try {
            val id = activeDhikrId(database) ?: return
            database.execSQL(
                "UPDATE dhikrs SET current_count = current_count + 1 WHERE id = ?",
                arrayOf(id),
            )
            database.execSQL(
                "INSERT INTO count_events(dhikr_id, amount, occurred_at) VALUES(?, 1, ?)",
                arrayOf(id, System.currentTimeMillis()),
            )
            database.setTransactionSuccessful()
        } finally {
            database.endTransaction()
            database.close()
        }
        refresh(context)
    }

    private fun build(context: Context, state: CounterState): Notification {
        val launchIntent = context.packageManager
            .getLaunchIntentForPackage(context.packageName)
            ?: Intent(context, MainActivity::class.java)
        val contentIntent = PendingIntent.getActivity(
            context,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val incrementIntent = PendingIntent.getBroadcast(
            context,
            1,
            Intent(context, CounterActionReceiver::class.java).setAction(incrementAction),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, channelId)
        } else {
            Notification.Builder(context)
        }
        return builder
            .setSmallIcon(android.R.drawable.ic_input_add)
            .setContentTitle(state.name)
            .setContentText("Bugün ${state.count} / Hedef ${state.target}")
            .setContentIntent(contentIntent)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .addAction(android.R.drawable.ic_input_add, "+1 Zikir", incrementIntent)
            .build()
    }

    private fun createChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            channelId,
            "Kilit ekranı sayacı",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Kilit ekranından aktif zikri saymayı sağlar"
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            setSound(null, null)
            enableVibration(false)
        }
        notificationManager(context).createNotificationChannel(channel)
    }

    fun readState(context: Context): CounterState? {
        val database = writableDatabase(context) ?: return null
        return try {
            val id = activeDhikrId(database) ?: return null
            val start = java.util.Calendar.getInstance().apply {
                set(java.util.Calendar.HOUR_OF_DAY, 0)
                set(java.util.Calendar.MINUTE, 0)
                set(java.util.Calendar.SECOND, 0)
                set(java.util.Calendar.MILLISECOND, 0)
            }.timeInMillis
            database.rawQuery(
                """
                SELECT d.name, d.target_count, d.arabic_text,
                       COALESCE(SUM(e.amount), 0) AS daily_count
                FROM dhikrs d
                LEFT JOIN count_events e ON e.dhikr_id = d.id AND e.occurred_at >= ?
                WHERE d.id = ?
                GROUP BY d.id
                """.trimIndent(),
                arrayOf(start.toString(), id.toString()),
            ).use { cursor ->
                if (!cursor.moveToFirst()) null else CounterState(
                    cursor.getString(0),
                    cursor.getInt(1),
                    cursor.getString(2),
                    cursor.getInt(3),
                )
            }
        } finally {
            database.close()
        }
    }

    private fun activeDhikrId(database: SQLiteDatabase): Long? {
        database.rawQuery(
            """
            SELECT COALESCE(
              (SELECT active_dhikr_id FROM settings WHERE id = 1),
              (SELECT id FROM dhikrs ORDER BY id LIMIT 1)
            )
            """.trimIndent(),
            null,
        ).use { cursor ->
            return if (cursor.moveToFirst() && !cursor.isNull(0)) cursor.getLong(0) else null
        }
    }

    private fun writableDatabase(context: Context): SQLiteDatabase? {
        val path = context.getDatabasePath("zikirmatik.db")
        if (!path.exists()) return null
        return SQLiteDatabase.openDatabase(path.path, null, SQLiteDatabase.OPEN_READWRITE)
    }

    private fun notificationManager(context: Context) =
        context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    data class CounterState(
        val name: String,
        val target: Int,
        val arabicText: String,
        val count: Int,
    )
}

class CounterActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == CounterNotification.incrementAction) {
            CounterNotification.increment(context)
        }
    }
}
